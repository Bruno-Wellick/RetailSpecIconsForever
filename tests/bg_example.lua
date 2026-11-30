-- Run from the repository root: lua5.1 tests/bg_example.lua
-- Real core + real optional consumer; only native WoW UI/API boundaries are mocked.
local assertions = 0
local function Check(condition, message)
    assertions = assertions + 1
    assert(condition, message)
end
local function Count(values)
    local count = 0
    for _ in pairs(values) do count = count + 1 end
    return count
end

local function Scenario(coreFirst)
    local frames, methods = {}, {}
    local function Object(kind, parent)
        local value = setmetatable({kind = kind, parent = parent, shown = true,
            scripts = {}, events = {}, fontStrings = {}, textureWrites = {}}, {__index = methods})
        frames[#frames + 1] = value
        return value
    end
    function methods:CreateTexture() return Object("Texture", self) end
    function methods:CreateFontString()
        local value = Object("FontString", self)
        self.fontStrings[#self.fontStrings + 1] = value
        return value
    end
    function methods:SetScript(event, callback) self.scripts[event] = callback end
    function methods:RegisterEvent(event) self.events[event] = true end
    function methods:SetText(value) self.text = value end
    function methods:Show() self.shown = true end
    function methods:Hide() self.shown = false end
    function methods:SetShown(value) self.shown = value end
    function methods:IsShown() return self.shown end
    function methods:GetParent() return self.parent end
    function methods:IsForbidden() return false end
    function methods:IsProtected() return false end
    function methods:HasSecretValues() return false end
    function methods:SetTexture(value)
        self.texture, self.atlas = value, nil
        self.textureWrites[#self.textureWrites + 1] = value
        return true
    end
    function methods:GetTexture() return self.texture end
    function methods:GetTextureFileID() return type(self.texture) == "number" and self.texture or nil end
    function methods:SetAtlas(value) self.atlas = value end
    function methods:GetAtlas() return self.atlas end
    function methods:SetTexCoord(...)
        local values = {...}
        if #values == 4 then
            self.uv = {values[1], values[3], values[1], values[4], values[2], values[3], values[2], values[4]}
        else self.uv = values end
    end
    function methods:GetTexCoord() return unpack(self.uv or {0, 0, 0, 1, 1, 0, 1, 1}) end
    for _, name in ipairs({"SetSize", "SetPoint", "SetFrameStrata", "SetBackdrop", "SetBackdropColor",
        "SetBackdropBorderColor", "EnableMouse", "SetMovable", "RegisterForDrag", "StartMoving", "StopMovingOrSizing"}) do
        methods[name] = function() end
    end
    CreateFrame = function(kind, name, parent)
        local frame = Object(kind, parent)
        if name then _G[name] = frame end
        return frame
    end
    UIParent = Object("Frame")
    SlashCmdList = {}
    RetailSpecIconsForeverAPI, RetailSpecIconsForeverDB, RSIF_BGExample = nil, nil, nil
    GetBuildInfo = function() return "1.60.1", "70938", "fixture", 16001 end
    issecretvalue = function() return false end
    InCombatLockdown = function() return false end
    C_Traits = {GetGroupDisplayInfoByTreeID = function() return {} end}
    C_Texture = {GetAtlasExists = function() return false end}
    C_AddOns = nil
    CreateTextureMarkup = function(asset, tw, th, width, height, left, right, top, bottom, ox, oy)
        return string.format("|T%s:%d:%d:%d:%d:%d:%d:%g:%g:%g:%g|t",
            tostring(asset), height, width, ox, oy, tw, th, left * tw, right * tw, top * th, bottom * th)
    end
    CreateAtlasMarkup = nil
    local function Pack(...) return {n = select("#", ...), ...} end
    hooksecurefunc = function(target, method, callback)
        local original = target[method]
        target[method] = function(...)
            local results = Pack(original(...))
            callback(...)
            return unpack(results, 1, results.n)
        end
    end
    local NS = {}
    WOW_PROJECT_ID, WOW_PROJECT_CAMELOT = 18, 18
    GetFileIDFromPath = function(path)
        for id, record in pairs(NS.Data.resourceManifest) do
            if record.nativePath == path then return id end
        end
    end
    local function LoadCore()
        for _, filename in ipairs({"Core/Init.lua", "Data/Equivalences.lua", "Core/Client.lua",
            "Core/Config.lua", "Core/Resolver.lua", "Core/Presentation.lua", "Core/Integrations.lua", "Core/API.lua"}) do
            assert(loadfile(filename))("RetailSpecIconsForever", NS)
        end
        NS.LoadConfig()
        Check(NS.Client.supported, "real core did not accept the audited Forever fixture")
    end
    if coreFirst then LoadCore() end
    assert(loadfile("examples/RSIF_BGExample/RSIF_BGExample.lua"))("RSIF_BGExample", {})
    local consumer = RSIF_BGExample
    local fixture = "Interface\\AddOns\\RSIF_BGExample\\Media\\neutral-fixture.tga"
    local prefix, suffix = "BG || |cffffd100", "|r |Hitem:6948|h[Host link]|h"
    local richText = RSIFBGExampleFrame.fontStrings[3]
    local function CheckMarkup(retail)
        local value = richText.text
        Check(value:sub(1, #prefix) == prefix, "host prefix, escapes or color changed")
        Check(value:sub(-#suffix) == suffix, "host suffix or hyperlink changed")
        if retail then
            Check(value:find("|T132355:18:18:1:-1:", 1, true) ~= nil,
                "retail icon markup lost its dimensions or offsets")
        else
            Check(value == prefix .. "|T" .. fixture .. ":18:18:1:-1|t" .. suffix,
                "fallback did not preserve the host's exact icon segment")
        end
    end
    if not coreFirst then
        local icon, _, binding, _, integration = consumer.GetState()
        Check(icon.texture == fixture and not binding and not integration, "absent API changed the host icon")
        CheckMarkup(false)
        consumer.Next(); consumer.Next(); consumer.Next()
        Check(icon.texture == fixture, "missing API failed after row recycling")
        LoadCore()
        for _, frame in ipairs(frames) do
            if frame.events.ADDON_LOADED and frame.scripts.OnEvent then
                frame.scripts.OnEvent(frame, "ADDON_LOADED", "RetailSpecIconsForever")
            end
        end
    end
    local api = RetailSpecIconsForeverAPI
    Check(api.version == 1 and api.GetCapabilities().supported, "real public API v1 is unavailable")
    local icon, token, binding, row, integration = consumer.GetState()
    Check(row == 1 and icon.texture == 132355 and binding and integration,
        "known Arms branch did not replace the consumer's own texture")
    Check(type(token) == "number", "ownership token is not a public counter")
    local writes = icon.textureWrites
    Check(writes[#writes - 1] == fixture and writes[#writes] == 132355,
        "consumer did not render its own current texture before applying the core")
    CheckMarkup(true)
    local savedBinding, savedToken = binding, token
    local wrong, why = api.Release(binding, token + 100)
    Check(not wrong and why == "stale-context" and icon.texture == 132355,
        "wrong-token release altered the current row")
    consumer.Next()
    local _, nextToken, combatBinding, combatIndex = consumer.GetState()
    Check(combatIndex == 2 and nextToken > token and not combatBinding and icon.texture == fixture,
        "Combat became Outlaw or inherited Arms")
    CheckMarkup(false)
    consumer.Next()
    local _, unknownToken, unknownBinding, unknownIndex = consumer.GetState()
    Check(unknownIndex == 3 and unknownToken > nextToken and not unknownBinding and icon.texture == fixture,
        "unknown branch did not retain the consumer fixture")
    CheckMarkup(false)
    consumer.Next()
    local _, currentToken, currentBinding = consumer.GetState()
    Check(currentToken > unknownToken and currentBinding and icon.texture == 132355,
        "recycled row did not return to Arms")
    local stale = api.Release(savedBinding, savedToken)
    Check(not stale and icon.texture == 132355, "stale release overwrote a later owner's icon")
    CheckMarkup(true)

    for _ = 1, 6 do consumer.Attach() end
    local _, _, _, _, stableHandle = consumer.GetState()
    Check(stableHandle == integration and Count(NS.Integrations) == 1, "repeated Attach registered duplicate integrations")
    local before = #icon.textureWrites
    NS.NotifyChanged("mapping-test")
    Check(#icon.textureWrites - before == 2, "repeated Attach accumulated subscriptions or repaint recursion")
    Check(NS.HookCount == 0, "provider consumer unexpectedly installed a global texture hook")

    for _ = 1, 3 do
        Check(NS.SetOption("enabled", nil, false), "global disable failed")
        Check(icon.texture == fixture, "global disable failed to redraw the current host icon")
        CheckMarkup(false)
        Check(NS.SetOption("enabled", nil, true), "global enable failed")
        Check(icon.texture == 132355, "global re-enable failed")
        CheckMarkup(true)
    end
    NS.SetOption("integration", "bg_example", false)
    Check(icon.texture == fixture, "integration disable failed")
    CheckMarkup(false)
    NS.SetOption("integration", "bg_example", true)
    Check(icon.texture == 132355, "integration re-enable failed")
    NS.SetOption("preserve", "WARRIOR:arms", true)
    Check(icon.texture == fixture, "per-branch preservation failed")
    CheckMarkup(false)
    NS.SetOption("preserve", "WARRIOR:arms", false)
    Check(icon.texture == 132355, "per-branch re-enable failed")

    for _ = 1, 4 do
        consumer.Detach()
        local _, _, detachedBinding, _, detachedHandle = consumer.GetState()
        Check(not detachedBinding and not detachedHandle and Count(NS.Integrations) == 0,
            "Detach retained an integration or texture association")
        Check(icon.texture == fixture, "Detach restored a stale row instead of current host state")
        CheckMarkup(false)
        before = #icon.textureWrites
        NS.NotifyChanged("after-detach")
        Check(#icon.textureWrites == before, "Detach left a live subscription")
        consumer.Attach()
        Check(icon.texture == 132355 and Count(NS.Integrations) == 1, "Attach after Detach failed")
        CheckMarkup(true)
    end
    Check(next(NS.Incidents) == nil, "real core reported a callback or presentation error")
    consumer.Detach()
    for _, frame in ipairs(frames) do
        if frame.events.ADDON_LOADED and frame.scripts.OnEvent then
            frame.scripts.OnEvent(frame, "ADDON_LOADED", "UnrelatedAddon")
        end
    end
    local _, _, _, _, detachedHandle = consumer.GetState()
    Check(not detachedHandle and Count(NS.Integrations) == 0, "unrelated late load must not undo explicit Detach")
    Check(icon.texture == fixture, "explicit detached host fallback must survive late loads")
end

Scenario(true)
Scenario(false)
print("BG consumer fixture: " .. assertions .. " assertions passed (real core; no in-game claim)")
