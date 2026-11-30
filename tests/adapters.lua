-- Targeted adapter fixtures. This exercises the audited host contracts, not
-- native WoW rendering, protected-frame behavior or compatibility in game.
local NS = { definitions = {}, applications = {}, hooks = {} }
WOW_PROJECT_CAMELOT, WOW_PROJECT_ID = 18, 18
function NS.IsPublic(value, kind)
    return value ~= "<secret>" and (kind == nil or type(value) == kind)
end
function NS.RegisterAdapter(id, definition) NS.definitions[id] = definition end
function NS.ForgetTextures() end
function NS.CanTouch() return true end
function NS.FindByGroup(treeID, groupID)
    for _, entry in ipairs(NS.Data.entries) do
        if entry.treeID == treeID and entry.groupID == groupID then return entry end
    end
end
function NS.Apply(handle, texture, identity, context)
    NS.applications[#NS.applications + 1] = { texture = texture, identity = identity, context = context }
    return {}
end
function NS.PostHook(handle, object, method, callback)
    local original = object[method]
    assert(type(original) == "function", "hook target must exist")
    NS.hooks[#NS.hooks + 1] = { object = object, method = method }
    object[method] = function(...)
        original(...)
        if handle.active then callback(...) end
    end
    return true
end
assert(loadfile("Data/Equivalences.lua"))("RSIF", NS)
function GetFileIDFromPath(path)
    for id, resource in pairs(NS.Data.resourceManifest) do
        if resource.nativePath == path then return id end
    end
    return 0
end
assert(loadfile("Integrations/Blizzard.lua"))("RSIF", NS)
assert(loadfile("Integrations/TalentsForeverBook.lua"))("RSIF", NS)
local checks = 0
local function Check(condition, message)
    checks = checks + 1
    assert(condition, message)
end
local function Clear() NS.applications = {} end
local function Entries(classToken)
    local entries = {}
    for _, entry in ipairs(NS.Data.entries) do
        if entry.classToken == classToken then entries[entry.orderIndex + 1] = entry end
    end
    return entries
end

-- Absent hosts and changed versions are distinct from enabled integrations.
local talents = NS.definitions["blizzard-talents"]
local book = NS.definitions["blizzard-spellbook"]
local planner = NS.definitions.talentsforeverbook
Check(not talents.probe(), "missing PlayerSpells must preserve the UI")
Check(not planner.probe(), "missing planner must preserve the UI")

local warrior = Entries("WARRIOR")
local talentFrame = { treeID = 1117, configID = 1, treeHeaders = {}, ability = {} }
function talentFrame:GetTalentTreeID() return self.treeID end
function talentFrame:GetConfigID() return self.configID end
function talentFrame:RefreshTreeHeaders()
    for i, entry in ipairs(warrior) do
        self.treeHeaders[i] = {
            Icon = {}, displayInfo = { groupID = entry.groupID, treeID = entry.treeID,
                skillLineID = entry.skillLineID },
        }
    end
end
PlayerSpellsFrame = { TalentsFrame = talentFrame }
local handle = { active = true }
Check(talents.probe(), "audited branch renderer must probe")
talents.install(handle)
talents.refresh()
Check(#NS.applications == 3, "exactly the three branch headers must be registered")
Check(NS.applications[1].texture ~= talentFrame.ability, "an ability sharing art is not a branch")
Check(NS.applications[1].identity.id == 11650, "native group ID must not become retail spec ID 71")
Clear()
talentFrame.configID = "<secret>"
talents.refresh()
Check(#NS.applications == 0, "restricted config identity must be ignored")
talentFrame.configID = 2
talents.refresh()
Check(#NS.applications == 3, "new talent group must render current headers")
handle.active = false
Clear()
talents.refresh()
Check(#NS.applications == 0, "disabled callback must be inert during host redraw")
handle.active = true
talents.refresh()
Check(#NS.applications == 3, "reenabling must reuse the installed callback")

-- Deliberately nonstandard order: a native skill line is not a category index.
local skillIndices = { [26] = 4, [256] = 2, [257] = 3 }
C_SpellBook = { GetSkillLineIndexByID = function(id) return skillIndices[id] end }
local spellFrame = { tabs = {}, categoryMixins = {} }
spellFrame.CategoryTabSystem = { GetTabButton = function(_, id) return spellFrame.tabs[id] end }
function spellFrame:CreateCategoryMixins()
    for i = 1, 6 do
        local tabID = i + 20
        self.tabs[tabID] = { Icon = {} }
        self.categoryMixins[i] = { skillLineIndex = i <= 4 and i or nil,
            GetTabID = function() return tabID end }
    end
end
function spellFrame:MarkSpellDataDirty() self:CreateCategoryMixins() end
PlayerSpellsFrame.SpellBookFrame = spellFrame
local spellHandle = { active = true }
Check(book.probe(), "native spellbook categories must probe")
book.install(spellHandle)
Clear()
book.refresh()
Check(#NS.applications == 3, "General, pet and transmog tabs must stay untouched")
Check(NS.applications[1].texture == spellFrame.tabs[24].Icon, "skill ID lookup must determine the tab")
Check(NS.applications[1].identity.id == 26, "skill line 26 must not be treated as spec index")
local oldIcon = NS.applications[1].texture
Clear()
book.refresh()
Check(NS.applications[1].texture ~= oldIcon, "recreated categories must receive fresh associations")

-- Planner source identity survives localization and changing planned class.
local panels, classData = {}, {}
for _, cls in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
    local entries = Entries(cls)
    classData[cls] = { tree = entries[1].treeID, trees = {} }
    for i, entry in ipairs(entries) do
        classData[cls].trees[i] = { en = entry.labelEn, name = "localized " .. i }
    end
end
TalentsForeverBook = { VERSION = "wrong", D = { classes = classData }, plan = { cls = "WARRIOR" }, UI = {} }
local ui = TalentsForeverBook.UI
function ui.TreeHot(i)
    return panels[i] and { GetParent = function() return panels[i] end } or nil
end
function ui.Refresh() end
function ui.Show() ui.RebuildTrees() end
function ui.RebuildTrees()
    for i = 1, 3 do panels[i] = { icon = {}, ability = {} } end
    ui.Refresh()
end
Check(planner.probe(), "version text alone must not reject an unchanged public contract")
TalentsForeverBook.VERSION = "0.38.25.20261112"
Check(planner.probe(), "audited planner must probe before it opens")
TalentsForeverBook.VERSION = "0.38.31.20261122"
Check(planner.probe(), "newly audited planner version must probe without a version range")
TalentsForeverBook.VERSION = "0.38.32.20261123"
Check(planner.probe(), "an unaudited version with the same contract must remain compatible")
TalentsForeverBook.VERSION = "0.38.34.20261129"
Check(planner.probe(), "the currently installed planner must remain compatible")
local rebuild = ui.RebuildTrees
ui.RebuildTrees = nil
Check(not planner.probe(), "known version with a missing renderer method must fail its contract")
ui.RebuildTrees = rebuild
local arms = classData.WARRIOR.trees[1]
local originalEnglish = arms.en
arms.en = "Different identity"
Check(not planner.probe(), "known version with a changed branch identity must fail its contract")
arms.en = "<secret>"
Check(not planner.probe(), "a restricted branch identity must not be processed")
arms.en = originalEnglish
local mage = classData.MAGE
classData.MAGE = nil
Check(not planner.probe(), "an incomplete class model must not masquerade as compatible")
classData.MAGE = mage
local warriorTreeID = classData.WARRIOR.tree
classData.WARRIOR.tree = warriorTreeID + 1
Check(not planner.probe(), "native tree ID changes must stop the adapter")
classData.WARRIOR.tree = warriorTreeID
classData.WARRIOR.trees[4] = { en = "New branch", name = "New branch" }
Check(not planner.probe(), "new branch cardinality requires a new identity mapping")
classData.WARRIOR.trees[4] = nil
Check(planner.probe(), "restoring valid data must restore compatibility without a version edit")
local plannerHandle = { active = true }
planner.install(plannerHandle)
for _, cls in ipairs({ "WARRIOR", "ROGUE", "HUNTER", "DRUID" }) do
    TalentsForeverBook.plan.cls = cls
    Clear()
    planner.refresh()
    Check(#NS.applications >= 3, "planner branch headers must survive class switch " .. cls)
    Check(NS.applications[1].identity.classToken == cls, "must use current planned class")
    for _, applied in ipairs(NS.applications) do
        Check(applied.texture ~= panels[1].ability, "planner talent nodes must stay untouched")
        Check(applied.context.crop[1] == 0.07, "planner's intentional crop must be preserved")
    end
    Clear()
    panels[1].icon.changedByOtherAddon = true
    ui.Refresh()
    Check(#NS.applications == 0, "planner's talent-only refresh must not fight another header writer")
end
TalentsForeverBook.plan.cls = "UNKNOWN"
Clear()
planner.refresh()
Check(#NS.applications == 0, "an unknown planned class must not acquire a fabricated branch identity")
Check(#NS.hooks == 5, "adapters must hook only the two Blizzard renderers and three planner functions")
print("adapter fixtures: " .. checks .. " assertions passed")
