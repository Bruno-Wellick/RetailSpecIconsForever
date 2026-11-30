-- Run from the repository root: luajit tests/ui.lua
-- This is an isolated UI contract fixture, not evidence of WoW rendering or taint safety.
local assertions = 0
local function Check(condition, message)
    assertions = assertions + 1
    assert(condition, message)
end

local function Scenario(locale)
    local spanish = locale == "esES" or locale == "esMX"
    local frames, messages, regionReads = {}, {}, 0
    local methods = {}
    local function Object(kind)
        local frame = setmetatable({kind = kind, shown = true}, {__index = methods})
        frames[#frames + 1] = frame
        return frame
    end
    function methods:CreateFontString() return Object("FontString") end
    function methods:CreateTexture()
        local texture = Object("Texture")
        texture.parent = self
        return texture
    end
    function methods:SetScript(event, callback) self[event] = callback end
    function methods:SetShown(value) self.shown = value end
    function methods:Show() self.shown = true end
    function methods:Hide() self.shown = false end
    function methods:IsShown() return self.shown end
    function methods:Enable() self.disabled = false end
    function methods:Disable() self.disabled = true end
    function methods:SetText(value) self.text = value end
    function methods:SetSize(width, height) self.width, self.height = width, height end
    function methods:SetChecked(value) self.checked = value end
    function methods:GetChecked() return self.checked end
    function methods:SetTexture(value) self.texture = value end
    function methods:GetTexture()
        Check(not self.forbidden, "diagnosis read a forbidden texture")
        return self.texture
    end
    function methods:GetAtlas() return self.atlas end
    function methods:SetAtlas(value) self.atlas = value end
    function methods:SetTexCoord(...) self.coords = {...} end
    function methods:GetTexCoord() return unpack(self.coords or {0, 0, 0, 1, 1, 0, 1, 1}) end
    function methods:GetWidth() return 1920 end
    function methods:GetHeight() return 1080 end
    function methods:GetParent() return self.parent end
    function methods:IsProtected() return false end
    function methods:IsForbidden() return self.forbidden or false end
    function methods:HasSecretValues() return false end
    function methods:GetObjectType()
        if self.isDiagnosticRegion then regionReads = regionReads + 1 end
        Check(not self.forbidden, "diagnosis read a forbidden object's type")
        return self.kind
    end
    function methods:GetName() return self.name end
    function methods:GetRegions() return unpack(self.regions or {}) end
    for _, name in ipairs({"SetPoint", "ClearAllPoints", "SetWidth", "SetHeight",
        "SetFrameStrata", "SetClampedToScreen", "SetMovable", "EnableMouse", "RegisterForDrag",
        "StartMoving", "StopMovingOrSizing", "SetAllPoints", "SetJustifyH", "SetWordWrap",
        "SetScrollChild", "SetColorTexture", "SetScale"}) do
        methods[name] = function() end
    end
    CreateFrame = function(kind, name)
        local frame = Object(kind)
        frame.name = name
        return frame
    end
    UIParent = Object("Frame")
    UISpecialFrames = {}
    LOCALIZED_CLASS_NAMES_MALE = spanish and {
        WARRIOR = "Guerrero", PALADIN = "Paladín", HUNTER = "Cazador", ROGUE = "Pícaro",
        PRIEST = "Sacerdote", SHAMAN = "Chamán", MAGE = "Mago", WARLOCK = "Brujo", DRUID = "Druida",
    } or {
        WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue",
        PRIEST = "Priest", SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid",
    }
    GetLocale = function() return locale end
    GetBuildInfo = function() return "1.60.1", "70938", "fixture", 16001 end
    local secret = setmetatable({}, {
        __tostring = function() error("secret converted to text") end,
        __index = function() error("secret indexed") end,
        __len = function() error("secret measured") end,
    })
    issecretvalue = function(value) return rawequal(value, secret) end
    hooksecurefunc = function() error("UI should not install hooks") end
    InCombatLockdown = function() return false end
    C_Traits = {GetGroupDisplayInfoByTreeID = function() end}
    C_Texture = {GetAtlasExists = function() end}
    DEFAULT_CHAT_FRAME = {AddMessage = function(_, text) messages[#messages + 1] = text end}
    RetailSpecIconsForeverDB = nil
    local NS = {}
    WOW_PROJECT_ID, WOW_PROJECT_CAMELOT = 18, 18
    GetFileIDFromPath = function(path)
        for id, record in pairs(NS.Data.resourceManifest) do
            if record.nativePath == path then return id end
        end
    end
    for _, filename in ipairs({"Core/Init.lua", "UI/Locale.lua", "Data/Equivalences.lua",
        "Core/Client.lua", "Core/Config.lua", "Core/Resolver.lua"}) do
        assert(loadfile(filename))("RetailSpecIconsForever", NS)
    end
    NS.LoadConfig()
    local identitySnapshot = {}
    for _, row in ipairs(NS.Data.entries) do
        local identity = NS.MakeIdentity(row)
        local resolution = NS.Resolve(identity)
        identitySnapshot[#identitySnapshot + 1] = table.concat({ identity.sourceClient, identity.classToken,
            identity.kind, identity.treeID, identity.id, resolution.decision, resolution.reason,
            resolution.icon and resolution.icon.fileDataID or 0 }, "|")
    end
    local fakeIntegrations = {
        {id = "blizzard-talents", label = "Blizzard: ramas de talentos e inspección",
            state = "active", reason = "pending-in-game-test"},
        {id = "uncovered-fixture", state = "not-covered", reason = "branch-provenance-unavailable"},
        {id = "absent-fixture", state = "absent", reason = "not-audited"},
    }
    -- UI contract fixture: the production implementation is covered by core.lua.
    local applyAllCalls = 0
    NS.ApplyAllRetail = function()
        applyAllCalls = applyAllCalls + 1
        if NS.ConfigReadOnly then return nil, "newer-schema-read-only" end
        NS.Config.enabled = true
        NS.Config.integrations["blizzard-talents"] = nil
        for _, row in ipairs(NS.Data.entries) do
            if row.decision == "replace" then NS.Config.preserve[row.classToken .. ":" .. row.nativeKey] = nil end
        end
        NS.NotifyChanged("configuration")
        return true
    end
    NS.GetStatus = function()
        return {client = NS.Client, mappingVersion = NS.Data.version, integrations = fakeIntegrations,
            debug = NS.Config.debug, incidents = {fixture = "overwritten-by-host-or-addon"}}
    end
    assert(loadfile("UI/Options.lua"))("RetailSpecIconsForever", NS)
    NS.ShowOptions()
    local checks, labels, applyAll = {}, {}, nil
    for _, frame in ipairs(frames) do
        if frame.kind == "CheckButton" then checks[#checks + 1] = frame end
        if frame.kind == "FontString" then labels[#labels + 1] = frame end
        if frame.kind == "Button" and frame.text == NS.L("applyAll") then applyAll = frame end
    end
    Check(#checks == 32, "expected master/debug, 27 branch controls, three status rows")
    local lockedBranches = 0
    for index = 3, 29 do
        if checks[index].disabled then
            lockedBranches = lockedBranches + 1
            Check(not checks[index].checked, "hard exception must remain unchecked")
        end
    end
    Check(lockedBranches == 2, "only Combat and merged Feral should remain locked")
    local survivalIndex
    for index, row in ipairs(NS.Data.entries) do
        if row.classToken == "HUNTER" and row.nativeKey == "survival" then survivalIndex = index; break end
    end
    Check(survivalIndex ~= nil, "Survival branch must exist")
    local survival = NS.Data.entries[survivalIndex]
    Check(not checks[2 + survivalIndex].disabled and checks[2 + survivalIndex].checked,
        "requested Survival artwork should be enabled automatically")
    Check(survival.reason == "user-requested-retail-survival-art", "Survival override must not claim identity continuity")
    local previewImages = {}
    for _, frame in ipairs(frames) do
        if frame.kind == "Texture" and frame.width == 64 and frame.height == 64 then previewImages[#previewImages + 1] = frame end
    end
    local survivalRetail = previewImages[(survivalIndex - 1) * 3 + 2]
    local survivalResult = previewImages[survivalIndex * 3]
    Check(survivalRetail.shown and survivalRetail.texture == 461113, "Survival retail preview must show verified original retail artwork")
    Check(survivalResult.shown and survivalResult.texture == 461113, "Survival result should use retail artwork by default")
    Check(checks[31].disabled and not checks[31].checked, "unsupported addon must not appear enabled")
    Check(checks[32].disabled and not checks[32].checked, "absent unaudited addon must not appear enabled")
    local frameCount = #frames
    NS.ShowPreview(); NS.ShowOptions(); NS.RefreshUI()
    Check(#frames == frameCount, "refresh created duplicate widgets")
    Check(#UISpecialFrames == 1, "escape registration duplicated")
    checks[1].checked = false; checks[1].OnClick(checks[1])
    Check(not NS.Config.enabled, "master disable failed")
    checks[1].checked = true; checks[1].OnClick(checks[1])
    Check(NS.Config.enabled, "master enable failed")
    checks[2].checked = true; checks[2].OnClick(checks[2])
    Check(NS.Config.debug, "debug setting failed")
    local entryIndex
    for index, row in ipairs(NS.Data.entries) do
        if row.decision == "replace" then entryIndex = index; break end
    end
    local entry = NS.Data.entries[entryIndex]
    checks[2 + entryIndex].checked = false; checks[2 + entryIndex].OnClick(checks[2 + entryIndex])
    Check(NS.Config.preserve[entry.classToken .. ":" .. entry.nativeKey], "unchecking retail must preserve the selected branch")
    checks[2 + entryIndex].checked = true; checks[2 + entryIndex].OnClick(checks[2 + entryIndex])
    Check(NS.Config.preserve[entry.classToken .. ":" .. entry.nativeKey] == false, "checking retail must clear preservation")
    checks[30].checked = false; checks[30].OnClick(checks[30])
    Check(NS.Config.integrations["blizzard-talents"] == false, "integration checkbox used the wrong ID")
    Check(applyAll ~= nil, "Apply all control must be available")
    NS.Config.enabled = false
    NS.Config.preserve["unknown:fixture"] = true
    for _, row in ipairs(NS.Data.entries) do
        if row.decision == "replace" then NS.Config.preserve[row.classToken .. ":" .. row.nativeKey] = true end
    end
    NS.RefreshUI()
    applyAll.OnClick(applyAll)
    Check(applyAllCalls == 1 and NS.Config.enabled, "Apply all must reactivate the addon")
    Check(NS.Config.integrations["blizzard-talents"] ~= false, "Apply all must reactivate supported integrations")
    Check(NS.Config.preserve["unknown:fixture"], "Apply all must not discard unrelated preferences")
    for index, row in ipairs(NS.Data.entries) do
        Check(checks[index + 2].checked == (row.decision == "replace"), "Apply all must check precisely the 25 supported branches")
        local resolution = NS.Resolve(NS.MakeIdentity(row))
        Check(resolution.decision == (row.decision == "replace" and "replace" or "keep"), "Apply all result must match the explicit branch policy")
    end
    NS.PrintStatus()
    Check(#messages > 0, "status did not print")
    Check(NS.L("untranslated-fixture") == "untranslated-fixture", "unknown translation lost its fallback")
    Check(NS.L("original") == "Original", "shared label unexpected")
    Check(NS.L("preview") == (spanish and "Comparación" or "Comparison"), "locale selection failed")
    if not spanish then
        local visibleText = {}
        for _, frame in ipairs(frames) do
            if type(frame.text) == "string" then visibleText[frame.text] = true end
        end
        for _, expected in ipairs({ "Options", "Comparison", "Compatibility", "Apply all",
            "Enable RetailSpecIconsForever", "Use retail specialization icons",
            "Original", "Retail", "Result", "Blizzard: talent and inspect branch headers",
            "Paladin · Holy", "Priest · Holy", "Warrior · Protection", "Paladin · Protection" }) do
            Check(visibleText[expected], "English client is missing localized text: " .. expected)
        end
        Check(NS.L("integration-blizzard-spellbook") == "Blizzard: spellbook branch tabs",
            "spellbook integration must not expose its internal Spanish label")
        Check(NS.L("integration-talentsforeverbook") == "TalentsForeverBook: branch headers",
            "planner integration must not expose its internal Spanish label")
        for _, unexpected in ipairs({ "Opciones", "Comparación", "Compatibilidad", "Aplicar todas",
            "Blizzard: ramas de talentos e inspección", "Paladín · Sagrado", "Sacerdote · Sagrado" }) do
            Check(not visibleText[unexpected], "English UI leaked a Spanish product label: " .. unexpected)
        end
        local printedEnglish = false
        for _, message in ipairs(messages) do
            if message:find("Blizzard: talent and inspect branch headers", 1, true) then printedEnglish = true end
            Check(not message:find("ramas de talentos e inspección", 1, true), "English status leaked an internal Spanish label")
        end
        Check(printedEnglish, "English status must use the localized integration name")
    end
    local noEquivalent = 0
    for _, frame in ipairs(labels) do
        if frame.text == NS.L("noEquivalent") then noEquivalent = noEquivalent + 1 end
    end
    Check(noEquivalent == 2, "only the two preserved exceptions should display no retail equivalent")
    NS.ConfigReadOnly = true
    checks[1].checked = false; checks[1].OnClick(checks[1])
    Check(checks[1].checked, "read-only configuration did not reset its checkbox")
    Check(applyAll.disabled, "Apply all must be disabled for a newer read-only schema")
    NS.Config.enabled = false
    applyAll.OnClick(applyAll)
    Check(applyAllCalls == 2 and not NS.Config.enabled, "Apply all must respect read-only settings even when invoked directly")
    GetMouseFoci = nil; NS.DiagnoseMouseFocus()
    GetMouseFoci = function() return {} end; NS.DiagnoseMouseFocus()
    GetMouseFoci = function() return {secret} end; NS.DiagnoseMouseFocus()
    local texture = Object("Texture")
    texture.texture = secret
    texture.coords = {secret}
    GetMouseFoci = function() return {texture} end; NS.DiagnoseMouseFocus()
    local focus = Object("Frame")
    focus.regions = {}
    for index = 1, 20 do
        local region = Object("Texture")
        region.isDiagnosticRegion = true
        region.texture = 132355
        focus.regions[index] = region
    end
    focus.regions[2].forbidden = true
    GetMouseFoci = function() return {focus} end
    NS.DiagnoseMouseFocus()
    Check(regionReads == 5, "diagnosis exceeded six direct regions or accessed a forbidden region")
    -- A maintenance build number alone no longer disables valid resources.
    NS.Client.build, NS.Client.audited = 71140, false
    NS.RefreshUI()
    Check(survivalRetail.shown and survivalResult.shown, "compatible future patch must retain valid retail previews")
    NS.PrintStatus()
    local contractStatus = false
    for _, message in ipairs(messages) do
        if message:find(NS.L("contractClient"), 1, true) then contractStatus = true end
    end
    Check(contractStatus, "status must distinguish runtime compatibility from a content audit")
    -- Failure to confirm native asset identity hides the affected previews.
    GetFileIDFromPath = function() return nil end
    NS.RefreshUI()
    local previewTextures = 0
    for _, frame in ipairs(frames) do
        if frame.kind == "Texture" and frame.width == 64 and frame.height == 64 then
            previewTextures = previewTextures + 1
            Check(not frame.shown, "unconfirmed native preview texture remained visible")
        end
    end
    Check(previewTextures == 81, "fixture did not inspect all three image columns")
    return #checks, identitySnapshot
end

local baseline
for _, locale in ipairs({"esES", "esMX", "enUS", "enGB"}) do
    local _, identities = Scenario(locale)
    if baseline then
        for index, identity in ipairs(identities) do
            Check(identity == baseline[index], "locale changed a native branch identity, exception or resource: " .. locale)
        end
    else
        baseline = identities
    end
end
print("UI fixture: " .. assertions .. " assertions passed (esES/esMX/enUS/enGB; no in-game claim)")
