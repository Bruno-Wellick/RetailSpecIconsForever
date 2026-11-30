-- Run from the repository root: luajit tests/lifecycle.lua
-- Loads the actual TOC and runtime modules. Host widgets/APIs are fixtures:
-- this proves lifecycle contracts, not native rendering or absence of taint.
local assertions, messages, frames, hooks = 0, {}, {}, {}
local combat, textureWrites = false, 0
local secret = setmetatable({}, {
    __tostring = function() error("secret converted") end,
    __index = function() error("secret indexed") end,
    __len = function() error("secret measured") end,
})
local function Check(condition, message)
    assertions = assertions + 1
    assert(condition, message)
end
function issecretvalue(value) return rawequal(value, secret) end
local fixtureBuild = arg and arg[1] or "70938"
WOW_PROJECT_CAMELOT, WOW_PROJECT_ID = 18, 18
function GetBuildInfo() return "1.60.1", fixtureBuild, "fixture", 16001 end
function GetLocale() return "esES" end
function InCombatLockdown() return combat end
DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) messages[#messages + 1] = text end }
SlashCmdList, UISpecialFrames = {}, {}
C_Traits = { GetGroupDisplayInfoByTreeID = function() end }
C_Texture = { GetAtlasExists = function() return false end }
local versions = {}
C_AddOns = { GetAddOnMetadata = function(addon) return versions[addon] end }
EventRegistry = { callbacks = {} }
function EventRegistry:RegisterCallback(event, callback, owner)
    self.callbacks[event] = self.callbacks[event] or {}
    self.callbacks[event][owner] = callback
end
function EventRegistry:TriggerEvent(event, ...)
    for owner, callback in pairs(self.callbacks[event] or {}) do callback(owner, ...) end
end

local methods = {}
local function Object(kind, parent)
    return setmetatable({ kind = kind, parent = parent, events = {}, scripts = {} }, { __index = methods })
end
function methods:RegisterEvent(event) self.events[event] = true end
function methods:SetScript(event, callback) self.scripts[event] = callback end
function methods:GetParent() return self.parent end
function methods:IsForbidden() return self.forbidden or false end
function methods:IsProtected() return self.protected or false end
function methods:HasSecretValues() return false end
function methods:GetObjectType() return self.kind end
function CreateFrame(kind, name, parent)
    local frame = Object(kind, parent)
    frames[#frames + 1] = frame
    return frame
end
UIParent = Object("Frame")

function hooksecurefunc(target, method, callback)
    local original = target[method]
    assert(type(original) == "function", "secure hook target must exist")
    hooks[#hooks + 1] = { target = target, method = method }
    target[method] = function(...)
        original(...)
        callback(...)
    end
end

local function Texture(original, parent)
    local texture = Object("Texture", parent)
    texture.value, texture.width, texture.height = original, 36, 35
    texture.alpha, texture.mask, texture.color = 0.7, "host-mask", { 0.8, 0.6, 1 }
    function texture:SetTexture(value) textureWrites = textureWrites + 1; self.value = value; return true end
    function texture:SetTexCoord(...) self.uv = { ... } end
    function texture:GetTextureFileID() return self.value end
    function texture:GetTexture() return self.value end
    function texture:GetTexCoord() return unpack(self.uv or { 0, 0, 0, 1, 1, 0, 1, 1 }) end
    return texture
end

-- Read every runtime file in the actual package order, including UI and Main.
local NS = {}
function GetFileIDFromPath(path)
    for id, resource in pairs(NS.Data and NS.Data.resourceManifest or {}) do
        if resource.nativePath == path then return id end
    end
    return 0
end
for line in io.lines("RetailSpecIconsForever.toc") do
    local filename = line:gsub("\r", ""):match("^%s*(.-)%s*$")
    if filename ~= "" and filename:sub(1, 1) ~= "#" then
        filename = filename:gsub("\\", "/")
        assert(loadfile(filename))("RetailSpecIconsForever", NS)
    end
end
Check(#frames == 1, "loading must create only the event frame, not open UI")
Check(RetailSpecIconsForeverDB == nil and NS.Config == nil, "SavedVariables must wait for the addon's own event")
Check(RetailSpecIconsForeverAPI.GetCapabilities().ready == false, "API readiness must be explicit before initialization")

-- Reproduce the real upgrade failure: 24 older user-preserve flags prevented
-- every eligible replacement except the newly added Survival override.
-- SavedVariables arrive after runtime files and before our ADDON_LOADED.
local legacySaved = { schemaVersion = 1, enabled = false, debug = false,
    integrations = { ["foreign-integration"] = false }, preserve = { ["FOREIGN:branch"] = true },
    fixtureMetadata = "preserve unrelated settings" }
local legacyBlocked = 0
for _, entry in ipairs(NS.Data.entries) do
    local key = entry.classToken .. ":" .. entry.nativeKey
    if entry.decision ~= "replace" or key ~= "HUNTER:survival" then
        legacySaved.preserve[key] = true
        if entry.decision == "replace" then legacyBlocked = legacyBlocked + 1 end
    end
end
for id in pairs(NS.AdapterDefinitions) do legacySaved.integrations[id] = false end
RetailSpecIconsForeverDB = legacySaved
Check(legacyBlocked == 24, "fixture must reproduce exactly the 24 stale eligible preserve flags")
local eventFrame = frames[1]
local function Fire(event, addon)
    Check(eventFrame.events[event], "event must be registered by Main")
    eventFrame.scripts.OnEvent(eventFrame, event, addon)
end
Fire("ADDON_LOADED", "UnrelatedAddon")
Check(RetailSpecIconsForeverDB == legacySaved and legacySaved.retailDefaultsRevision == nil
    and legacySaved.preserve["HUNTER:beast_mastery"] and legacySaved.preserve["HUNTER:marksmanship"],
    "another addon's event must not migrate or discard loaded SavedVariables")
Fire("ADDON_LOADED", "RetailSpecIconsForever")
Check(NS.Config and NS.Config.enabled and not NS.Config.debug, "automatic defaults must initialize without debug spam")
Check(RetailSpecIconsForeverDB.schemaVersion == 1, "actual SavedVariables migration must run")
Check(NS.Config.retailDefaultsRevision == 1, "the one-time all-retail defaults upgrade must be recorded")
local migratedReplacements = 0
for _, entry in ipairs(NS.Data.entries) do
    local key = entry.classToken .. ":" .. entry.nativeKey
    local resolution = NS.Resolve(NS.MakeIdentity(entry))
    if entry.decision == "replace" then
        migratedReplacements = migratedReplacements + 1
        Check(NS.Config.preserve[key] == nil, "upgrade must clear the stale preserve flag for " .. key)
        Check(resolution.decision == "replace" and resolution.icon.fileDataID == entry.retailFileDataID,
            "upgrade must enable the actual verified retail resource for " .. key)
    else
        Check(NS.Config.preserve[key] == true and resolution.decision == "keep",
            "upgrade must preserve the explicit identity exception for " .. key)
    end
end
Check(migratedReplacements == 25, "all 25 eligible branches, including all three hunter branches, must resolve to retail")
for id in pairs(NS.AdapterDefinitions) do
    Check(NS.IsEnabled(id) and NS.Config.integrations[id] == nil,
        "upgrade must automatically enable the real installed adapter " .. id)
end
Check(NS.Config.preserve["FOREIGN:branch"] == true and NS.Config.integrations["foreign-integration"] == false
    and NS.Config.fixtureMetadata == "preserve unrelated settings", "upgrade must retain unrelated settings and consumer preferences")
Check(RetailSpecIconsForeverAPI.GetCapabilities().ready, "API must become ready after initialization")
Check(NS.HookCount == 0, "absent hosts must not install speculative hooks")
Check(NS.AdapterStates["blizzard-talents"].state == "unavailable", "absent Blizzard UI must be reported")
Fire("PLAYER_LOGIN")
Check(NS.HookCount == 0, "login must not fabricate a host")
Fire("PLAYER_ENTERING_WORLD")
Check(NS.HookCount == 0, "world entry must retry without force-loading absent UI")

local function Entries(classToken)
    local entries = {}
    for _, entry in ipairs(NS.Data.entries) do
        if entry.classToken == classToken then entries[entry.orderIndex + 1] = entry end
    end
    return entries
end
local function Expected(entry)
    return entry.decision == "replace" and entry.retailFileDataID or entry.originalFileDataID
end
local function BindingCount(handle)
    local count = 0
    for binding in pairs(handle.bindings) do if binding.active then count = count + 1 end end
    return count
end

-- Three pooled headers are reused for the inspected class, not just the player.
local talents = Object("Frame", UIParent)
talents.sources, talents.treeID, talents.configID, talents.refreshCalls = Entries("WARRIOR"), 1117, 101, 0
talents.pool, talents.treeHeaders = {}, {}
for i = 1, 3 do talents.pool[i] = { Icon = Texture(0, talents) } end
talents.ability = Texture(talents.sources[1].originalFileDataID, talents)
function talents:GetTalentTreeID() return self.treeID end
function talents:GetConfigID() return self.configID end
function talents:RefreshTreeHeaders()
    self.refreshCalls = self.refreshCalls + 1
    self.treeHeaders = {}
    for i, entry in ipairs(self.sources) do
        local header = self.pool[i]
        header.Icon:SetTexture(entry.originalFileDataID)
        header.displayInfo = { treeID = self.treeID, groupID = entry.groupID, skillLineID = entry.skillLineID }
        self.treeHeaders[i] = header
    end
end

-- The spellbook retains the player's lines even while talents inspect another
-- class. Reordered fixture indices catch accidental ordinal/spec-ID reuse.
local warrior = Entries("WARRIOR")
local nativeIndices = { [26] = 4, [256] = 2, [257] = 3 }
C_SpellBook = { GetSkillLineIndexByID = function(id) return nativeIndices[id] end }
local book = Object("Frame", UIParent)
book.visible, book.pool, book.categoryMixins = true, {}, {}
for i = 1, 6 do book.pool[i] = { Icon = Texture(90000 + i, book) } end
book.CategoryTabSystem = { GetTabButton = function(_, id) return book.pool[id - 20] end }
function book:CreateCategoryMixins()
    self.categoryMixins = {}
    for i = 1, 6 do
        local tabID, original = i + 20, 90000 + i
        for _, entry in ipairs(warrior) do if nativeIndices[entry.skillLineID] == i then original = entry.originalFileDataID end end
        self.pool[i].Icon:SetTexture(original)
        self.categoryMixins[i] = { skillLineIndex = i <= 4 and i or nil,
            GetTabID = function() return tabID end }
    end
end
function book:MarkSpellDataDirty()
    self.dirty = true
    if self.visible then self:CreateCategoryMixins() end
end
Fire("ADDON_LOADED", "Blizzard_PlayerSpells")
Check(NS.HookCount == 0, "a module event before frame creation must not install speculative hooks")
PlayerSpellsFrame = { TalentsFrame = talents, SpellBookFrame = book }
EventRegistry:TriggerEvent("PlayerSpellsFrame.TalentTab.Show")
Check(NS.HookCount == 2, "native Show must discover late-created frames without another module event or command")
Check(NS.AdapterStates["blizzard-talents"].state == "active", "talent adapter must activate on module load")
Check(NS.AdapterStates["blizzard-spellbook"].state == "active", "book adapter must activate on module load")
Check(talents.pool[2].Icon.value == Expected(warrior[2]), "native branch header must resolve through actual core")
Check(book.pool[4].Icon.value == Expected(warrior[1]), "book must use native skill-line lookup, not a fixed ordinal")
Check(book.pool[1].Icon.value == 90001 and book.pool[5].Icon.value == 90005 and book.pool[6].Icon.value == 90006,
    "General, pet and transmog icons must remain native")
Check(talents.ability.value == warrior[1].originalFileDataID, "an ability sharing the branch image must remain native")
local icon = talents.pool[2].Icon
Check(icon.width == 36 and icon.height == 35 and icon.alpha == 0.7 and icon.mask == "host-mask" and icon.color[2] == 0.6,
    "presentation must preserve host geometry, mask, alpha and intentional color")
local originalHookCount = NS.HookCount
local writesBeforeShow = textureWrites
EventRegistry:TriggerEvent("PlayerSpellsFrame.SpellBookFrame.Show")
EventRegistry:TriggerEvent("PlayerSpellsFrame.TalentTab.Show")
Check(NS.HookCount == originalHookCount and textureWrites == writesBeforeShow,
    "repeated Show signals must neither duplicate hooks nor force redundant redraws")
Fire("ADDON_LOADED", "AnotherLateModule")
Check(NS.HookCount == originalHookCount, "unrelated late modules must not duplicate hooks")

local talentHandle = NS.Integrations["blizzard-talents"]
local oldBinding = next(talentHandle.bindings)
Check(oldBinding and oldBinding.active, "current branch must own an active binding")
talents.sources, talents.treeID, talents.configID = Entries("ROGUE"), 1111, -1
talents:RefreshTreeHeaders()
Check(not oldBinding.active, "recycled headers must invalidate their former owner's binding")
Check(talents.pool[2].Icon.value == talents.sources[2].originalFileDataID, "Combat must never become Outlaw on an inspected player")
Check(BindingCount(talentHandle) == 2, "explicit exception must not retain a replacement binding")
local inspected = talents.sources[1]
Check(talents.pool[1].Icon.value == Expected(inspected), "native negative inspect config must still replace an eligible branch")
talents.configID = -3
talents:RefreshTreeHeaders()
Check(talents.pool[1].Icon.value == Expected(inspected), "native negative linked-build config must still replace an eligible branch")
local rogueBinding = next(talentHandle.bindings)
talents.sources = { { groupID = 999999, skillLineID = 999999, originalFileDataID = 888888 } }
talents:RefreshTreeHeaders()
Check(not rogueBinding.active and BindingCount(talentHandle) == 0, "unknown inspected branch must abandon all former associations")
Check(talents.pool[1].Icon.value == 888888, "unknown branch must preserve the current host image")
talents.sources, talents.treeID = Entries("PRIEST"), 1114
talents:RefreshTreeHeaders()
Check(talents.pool[2].Icon.value == Expected(talents.sources[2]), "same Holy label must resolve with the priest native group")
talents.configID = secret
talents:RefreshTreeHeaders()
Check(BindingCount(talentHandle) == 0, "secret configuration must invalidate context without inspecting or converting it")
talents.configID = 9002
talents:RefreshTreeHeaders()
talents.configID = nil
NS.RefreshAll()
Check(BindingCount(talentHandle) == 0, "an early uninitialized config must safely preserve native art")
talents.configID = 9002
Fire("PLAYER_ENTERING_WORLD")
Check(BindingCount(talentHandle) > 0, "world entry must automatically refresh a config that became ready after login")

-- Main owns combat deferral, including changing the viewed unit before exit.
combat = true
local refreshCalls = talents.refreshCalls
SlashCmdList.RETAILSPECICONSFOREVER("off")
Check(not NS.Config.enabled and talents.refreshCalls == refreshCalls, "disable in combat must not redraw protected host state")
Check(talentHandle.refreshPending, "combat redraw must remain pending")
talents.sources, talents.treeID, talents.configID = Entries("PALADIN"), 1100, 9003
combat = false
Fire("PLAYER_REGEN_ENABLED")
Check(talents.pool[2].Icon.value == talents.sources[2].originalFileDataID, "deferred disable must redraw the newly inspected unit, not a snapshot")
Check(BindingCount(talentHandle) == 0, "disabled integration must release associations")
SlashCmdList.RETAILSPECICONSFOREVER("on")
Check(talents.pool[2].Icon.value == Expected(talents.sources[2]), "reenable must render the current branch")
Check(NS.HookCount == originalHookCount, "repeated enable must reuse irreversible hooks")

-- Late planner load is separate from first opening its lazily created window.
local panels, data = {}, {}
local plannerClasses = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
for _, cls in ipairs(plannerClasses) do
    local entries = Entries(cls)
    data[cls] = { tree = entries[1].treeID, trees = {} }
    for i, entry in ipairs(entries) do data[cls].trees[i] = { en = entry.labelEn, name = "Etiqueta traducida " .. i } end
end
TalentsForeverBook = { VERSION = "0.38.31.20261122", plan = { cls = "WARRIOR" }, D = { classes = data }, UI = {} }
local ui = TalentsForeverBook.UI
ui.exists, ui.rebuilds = false, 0
function ui.TreeHot(i) return panels[i] and { GetParent = function() return panels[i] end } end
function ui.Refresh() end
function ui.RebuildTrees()
    if not ui.exists then return end
    ui.rebuilds = ui.rebuilds + 1
    for i, entry in ipairs(Entries(TalentsForeverBook.plan.cls)) do
        panels[i] = { icon = Texture(entry.originalFileDataID, UIParent), ability = Texture(entry.originalFileDataID, UIParent) }
    end
    ui.Refresh()
end
function ui.Show() ui.exists = true; ui.RebuildTrees() end
local nativeRebuild = ui.RebuildTrees
ui.RebuildTrees = nil
versions.TalentsForeverBook = "0.38.31.20261122"
Fire("ADDON_LOADED", "TalentsForeverBook")
Check(NS.HookCount == originalHookCount and NS.AdapterStates.talentsforeverbook.reason == "planner_headers_unavailable",
    "a missing planner method must leave other integrations active even on a previously audited version")
ui.RebuildTrees = nativeRebuild
local savedHunterName = data.HUNTER.trees[1].en
data.HUNTER.trees[1].en = "Changed branch identity"
Fire("ADDON_LOADED", "TalentsForeverBook")
Check(NS.HookCount == originalHookCount and NS.AdapterStates.talentsforeverbook.reason == "planner_model_changed",
    "a changed planner model must be rejected independently of its version text")
Check(NS.AdapterStates["blizzard-talents"].state == "active"
    and talents.pool[2].Icon.value == Expected(talents.sources[2]),
    "a failed planner contract must preserve the functioning Blizzard integration")
data.HUNTER.trees[1].en = savedHunterName
TalentsForeverBook.VERSION, versions.TalentsForeverBook = "999.42.future", "999.42.future"
Fire("ADDON_LOADED", "TalentsForeverBook")
Check(NS.HookCount == originalHookCount + 3, "a future planner with a valid contract must install exactly three hooks")
Check(not panels[1], "loading the adapter must not open or fabricate the planner window")
ui.Show()
Check(panels[2].icon.value == Expected(warrior[2]), "first lazy planner Show must apply original retail art regardless of version text")
Check(panels[2].ability.value == warrior[2].originalFileDataID, "planner talent nodes must stay untouched")
local plannerReplacements = 0
for _, cls in ipairs(plannerClasses) do
    TalentsForeverBook.plan.cls = cls
    ui.RebuildTrees()
    for i, entry in ipairs(Entries(cls)) do
        Check(panels[i].icon.value == Expected(entry), "new planner version must resolve branch " .. cls .. ":" .. entry.nativeKey)
        if entry.decision == "replace" then plannerReplacements = plannerReplacements + 1 end
    end
end
Check(plannerReplacements == 25, "new planner version must replace all 25 eligible branches and preserve two exceptions")
TalentsForeverBook.plan.cls = "WARRIOR"
ui.RebuildTrees()
local plannerHandle = NS.Integrations.talentsforeverbook
local plannerBinding = next(plannerHandle.bindings)
local oldPlannerIcon = panels[2].icon
TalentsForeverBook.plan.cls = "ROGUE"
ui.RebuildTrees()
Check(not plannerBinding.active and panels[2].icon ~= oldPlannerIcon, "new planned class must abandon previous panels")
Check(panels[2].icon.value == Entries("ROGUE")[2].originalFileDataID, "planner Combat must preserve its own original header")
TalentsForeverBook.plan.cls = "HUNTER"
ui.RebuildTrees()
local survival = Entries("HUNTER")[3]
Check(survival.decision == "replace" and panels[3].icon.value == survival.retailFileDataID,
    "user-requested Survival art must automatically apply in the planner")
NS.SetOption("preserve", "HUNTER:survival", true)
Check(panels[3].icon.value == survival.originalFileDataID, "explicit per-branch preserve preference must still win")
NS.SetOption("preserve", "HUNTER:survival", false)
Check(panels[3].icon.value == survival.retailFileDataID, "clearing the preference must redraw Survival automatically")
TalentsForeverBook.plan.cls = "DRUID"
ui.RebuildTrees()
Check(panels[2].icon.value == Entries("DRUID")[2].originalFileDataID, "merged Feral must never split by current form")
TalentsForeverBook.plan.cls = "WARRIOR"
ui.RebuildTrees()
local stillOwned = next(plannerHandle.bindings)
panels[2].icon:SetTexture(999)
local beforeRefreshWrites = textureWrites
ui.Refresh()
Check(textureWrites == beforeRefreshWrites and panels[2].icon.value == 999, "talent-only refresh must let a later header writer win")
Check(stillOwned.active, "talent-only refresh must retain ownership records until a real redraw")
local status = NS.GetStatus()
Check(status.incidents.talentsforeverbook == "overwritten-by-host-or-addon", "conflict must be visible without starting a rewrite loop")
local hookCount = NS.HookCount
NS.SetOption("integration", "talentsforeverbook", false)
Check(panels[2].icon.value == warrior[2].originalFileDataID and BindingCount(plannerHandle) == 0,
    "disabling planner integration must redraw current originals and release associations")
NS.SetOption("integration", "talentsforeverbook", true)
Check(panels[2].icon.value == Expected(warrior[2]), "planner reenable must redraw from current plan")
Check(NS.HookCount == hookCount, "planner reenable must never reinstall hooks")
Fire("PLAYER_LOGIN")
Check(NS.HookCount == hookCount and #frames == 1, "repeated lifecycle events must neither duplicate hooks nor open UI")

-- After migration, new preferences are intentional. Login, reload and the
-- ordinary enable switch must never silently repeat the one-time reset.
TalentsForeverBook.plan.cls = "HUNTER"
ui.RebuildTrees()
local hunter = Entries("HUNTER")
for _, entry in ipairs(hunter) do NS.SetOption("preserve", "HUNTER:" .. entry.nativeKey, true) end
NS.SetOption("integration", "talentsforeverbook", false)
NS.SetOption("enabled", nil, false)
NS.LoadConfig()
Check(NS.Config.retailDefaultsRevision == 1 and not NS.Config.enabled
    and NS.Config.integrations.talentsforeverbook == false, "loading revised settings must preserve a later explicit disable")
for _, entry in ipairs(hunter) do
    Check(NS.Config.preserve["HUNTER:" .. entry.nativeKey] == true,
        "loading revised settings must preserve the user's new hunter preference " .. entry.nativeKey)
end
SlashCmdList.RETAILSPECICONSFOREVER("on")
SlashCmdList.RETAILSPECICONSFOREVER("on")
Check(NS.Config.integrations.talentsforeverbook == false,
    "ordinary global reactivation must retain a later per-integration disable")
NS.SetOption("integration", "talentsforeverbook", true)
Fire("ADDON_LOADED", "RetailSpecIconsForever")
Fire("PLAYER_LOGIN")
for i, entry in ipairs(hunter) do
    Check(NS.Config.preserve["HUNTER:" .. entry.nativeKey] == true
        and panels[i].icon.value == entry.originalFileDataID,
        "reactivation and reload must retain the user's later original-art preference " .. entry.nativeKey)
end
Check(NS.HookCount == hookCount, "configuration reload and repeated activation must preserve the installed hook count")

-- A separate explicit all-retail action is allowed to reset those preferences
-- again. Exercise the real function, not a fixture implementation of it.
Check(NS.ApplyAllRetail(), "the explicit all-retail action must succeed")
Check(NS.Config.enabled and NS.Config.retailDefaultsRevision == 1,
    "explicit all-retail action must enable the addon and retain the migration marker")
for id in pairs(NS.AdapterDefinitions) do
    Check(NS.IsEnabled(id), "explicit all-retail action must enable adapter " .. id)
end
for i, entry in ipairs(hunter) do
    Check(NS.Config.preserve["HUNTER:" .. entry.nativeKey] == nil and panels[i].icon.value == entry.retailFileDataID,
        "explicit all-retail action must immediately redraw hunter branch " .. entry.nativeKey)
end
for _, entry in ipairs(NS.Data.entries) do
    local resolution = NS.Resolve(NS.MakeIdentity(entry))
    if entry.decision == "replace" then
        Check(resolution.decision == "replace", "explicit all-retail action must restore " .. entry.classToken .. ":" .. entry.nativeKey)
    else
        Check(resolution.decision == "keep", "explicit all-retail action must retain Combat/Feral exceptions")
    end
end
Check(NS.Config.preserve["FOREIGN:branch"] == true and NS.Config.integrations["foreign-integration"] == false,
    "explicit all-retail action must not reset unrelated consumers")
Check(NS.HookCount == hookCount and #frames == 1, "all-retail action must reuse hooks and avoid opening configuration UI")
print("TOC lifecycle fixtures (" .. fixtureBuild .. "): " .. assertions .. " assertions passed")
