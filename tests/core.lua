-- Standalone Lua 5.1 fixtures: no WoW client, rendering or taint claims.
local checks = 0
local function check(value, message)
    checks = checks + 1
    assert(value, message)
end
local function equal(actual, expected, message)
    check(actual == expected, (message or "values differ") .. ": " .. tostring(actual) .. " / " .. tostring(expected))
end
local secret = setmetatable({}, {
    __tostring = function() error("secret string conversion") end,
    __index = function() error("secret field access") end,
    __eq = function() error("secret comparison") end,
})
local inCombat, hookCount = false, 0
local function secretCheck(value) return rawequal(value, secret) end
issecretvalue = secretCheck
GetBuildInfo = function() return "1.60.1", "70938", "Nov 13 2026", 16001 end
InCombatLockdown = function() return inCombat end
C_Texture = {
    GetAtlasExists = function(name) return name == "fixture-sheet" end,
    GetAtlasInfo = function(name)
        if name == "fixture-sheet" then
            return {leftTexCoord = .25, rightTexCoord = .5, topTexCoord = .5, bottomTexCoord = .75}
        end
    end,
}
CreateTextureMarkup = function(file, fw, fh, w, h, l, r, t, b, x, y)
    return string.format("|T%s:%d:%d:%d:%d:%d:%d:%d:%d:%d:%d|t", file, h, w, x, y, fw, fh, l*fw, r*fw, t*fh, b*fh)
end
CreateAtlasMarkup = function(atlas, w, h, x, y)
    return string.format("|A:%s:%d:%d:%d:%d|a", atlas, h, w, x, y)
end
hooksecurefunc = function(target, method, callback)
    hookCount = hookCount + 1
    local original = target[method]
    target[method] = function(...)
        local result = original(...)
        callback(...)
        return result
    end
end
local function texture()
    local t = {resource = "host-own-file", atlas = nil, uv = {0, 0, 0, 1, 1, 0, 1, 1},
        size = 37, alpha = .45, color = {.3, .4, .5}, mask = "host-mask", writes = 0}
    function t:IsForbidden() return self.forbidden or false end
    function t:IsProtected() return self.protected or false end
    function t:HasSecretValues() return self.restricted or false end
    function t:GetParent() return self.parent end
    function t:SetTexture(value)
        self.resource, self.atlas, self.writes = value, nil, self.writes + 1
        if self.fail then return false end
        return true
    end
    function t:SetAtlas(value, useSize)
        self.atlas, self.atlasSize = value, useSize
        self.resource = "atlas-sheet"
    end
    function t:SetTexCoord(...) self.uv = {...} end
    function t:GetTexture() return self.resource end
    function t:GetTextureFileID() return self.resource end
    function t:GetAtlas() return self.atlas end
    function t:GetTexCoord() return unpack(self.uv) end
    return t
end
local NS = {}
WOW_PROJECT_ID, WOW_PROJECT_CAMELOT = 18, 18
GetFileIDFromPath = function(path)
    for id, record in pairs(NS.Data.resourceManifest) do
        if record.nativePath == path then return id end
    end
end
assert(loadfile("Core/Init.lua"))("RetailSpecIconsForever", NS)
assert(loadfile("Data/Equivalences.lua"))("RetailSpecIconsForever", NS)
for _, file in ipairs({"Client", "Config"}) do assert(loadfile("Core/" .. file .. ".lua"))("RetailSpecIconsForever", NS) end
for _, file in ipairs({"Resolver", "Presentation", "Integrations", "API"}) do assert(loadfile("Core/" .. file .. ".lua"))("RetailSpecIconsForever", NS) end
NS.LoadConfig()
local function identity(class, key)
    return {sourceClient = "forever", classToken = class, kind = "nativeKey", id = key}
end
local arms = identity("WARRIOR", "arms")
local combat = identity("ROGUE", "combat")
local expected = {
    WARRIOR = {arms=132355, fury=132347, protection=132341},
    PALADIN = {holy=135920, protection=236264, retribution=135873},
    HUNTER = {beast_mastery=461112, marksmanship=236179, survival=461113},
    ROGUE = {assassination=236270, combat=false, subtlety=132320},
    PRIEST = {discipline=135940, holy=237542, shadow=136207},
    SHAMAN = {elemental=136048, enhancement=237581, restoration=136052},
    MAGE = {arcane=135932, fire=135810, frost=135846},
    WARLOCK = {affliction=136145, demonology=136172, destruction=136186},
    DRUID = {balance=136096, feral_combat=false, restoration=136041},
}
local count = 0
for class, specs in pairs(expected) do
    for key, target in pairs(specs) do
        count = count + 1
        local result = NS.Resolve(identity(class, key))
        equal(result.decision, target and "replace" or "keep", class .. key)
        if target then equal(result.icon.fileDataID, target) else check(result.icon == nil, "exception cannot have retail target") end
    end
end
equal(count, 27)
local survival = NS.Resolve(identity("HUNTER", "survival"))
equal(survival.reason, "user-requested-retail-survival-art", "Survival is an explicit visual request, not an inferred equivalence")
equal(survival.icon and survival.icon.fileDataID, 461113, "retail Survival artwork must apply automatically")
equal(NS.Resolve({sourceClient="forever",classToken="ROGUE",kind="skillLine",id=253}).icon.fileDataID, 236270)
equal(NS.Resolve({sourceClient="retail",classToken="HUNTER",kind="specID",id=253}).reason, "unsupported-source-client")
equal(NS.Resolve({sourceClient="forever",classToken="WARRIOR",kind="traitGroup",treeID=1117,id=71}).decision, "keep")
equal(NS.Resolve({sourceClient="forever",classToken="WARRIOR",kind="specIndex",id=1}).decision, "keep")
equal(NS.Resolve({sourceClient="forever",classToken="ROGUE",kind="traitGroup",treeID=1117,id=11650}).decision, "keep")
equal(NS.Resolve(identity("PALADIN", "Sagrado")).decision, "keep", "localized label is not a key")
equal(NS.Resolve(identity("PET", "arms")).decision, "keep")
equal(NS.Resolve(identity("DEATHKNIGHT", "blood")).decision, "keep")
equal(NS.Resolve(nil).decision, "keep")
equal(NS.Resolve(secret).decision, "keep")
for _, field in ipairs({"sourceClient", "classToken", "kind", "id", "treeID"}) do
    local input = identity("WARRIOR", "arms"); input[field] = secret
    equal(NS.Resolve(input).reason, "restricted-identity", "secret " .. field)
end
for _, form in ipairs({"cat", "bear", "moonkin"}) do
    local input = identity("DRUID", "feral_combat"); input.form = form
    equal(NS.Resolve(input).decision, "keep", "forms never identify separate specs")
end
local record = NS.Data.resourceManifest[132355]
NS.Data.resourceManifest[132355] = nil
equal(NS.Resolve(arms).reason, "unverified-resource")
NS.Data.resourceManifest[132355] = record
record.available = false
equal(NS.Resolve(arms).reason, "unverified-resource", "unavailable manifest entry preserves")
record.available = true
local cloned = NS.Resolve(arms); cloned.icon.uv[1] = .9; cloned.icon.provenance.sha256 = "wrong"
equal(NS.Resolve(arms).icon.uv[1], 0, "descriptors are copies")

local widget, skill = texture(), texture()
local currentIdentity, token, binding = arms, 1
local redraws = 0
local handle
local function redraw()
    redraws = redraws + 1
    widget:SetTexture("host-own-file"); widget:SetTexCoord(.25,.5,.25,.5)
    binding = NS.Apply(handle, widget, currentIdentity, {token=token, crop={.07,.93,.07,.93}})
end
handle = assert(NS.RegisterIntegration("fixture", {refresh=redraw}))
check(not NS.RegisterIntegration("fixture", {refresh=redraw}), "duplicate integration rejected")
check(not NS.RegisterIntegration("invalid id", {refresh=redraw}), "invalid id rejected")
check(not NS.RegisterIntegration("no-refresh", {}), "refresh contract mandatory")
redraw()
check(binding and binding.active, "registered texture with native identity applies")
equal(widget.resource, 132355)
equal(widget.uv[1], .07, "sheet UV must not carry into standalone icon")
equal(widget.uv[8], .93)
equal(widget.size, 37); equal(widget.alpha, .45); equal(widget.color[1], .3); equal(widget.mask, "host-mask")
equal(skill.resource, "host-own-file", "same art outside registered context unchanged")
local oldBinding = binding
token, currentIdentity = 2, identity("PRIEST", "holy")
redraw()
check(not NS.Release(oldBinding, 1), "old owner cannot release recycled row")
equal(widget.resource, 237542)
check(not NS.Release(binding, 1), "wrong token cannot release current owner")
check(NS.Release(binding, 2), "matching release redraws current state")
equal(widget.resource, "host-own-file")
redraw()
NS.SetOption("enabled", nil, false)
equal(widget.resource, "host-own-file", "global disable redraws host")
NS.SetOption("enabled", nil, true)
equal(widget.resource, 237542)
NS.SetOption("preserve", "PRIEST:holy", true)
equal(widget.resource, "host-own-file")
NS.SetOption("preserve", "PRIEST:holy", false)
NS.SetOption("integration", "fixture", false)
equal(widget.resource, "host-own-file")
NS.SetOption("integration", "fixture", true)
equal(widget.resource, 237542)
widget:SetTexture("another-addon")
NS.AuditBindings()
equal(NS.Incidents.fixture, "overwritten-by-host-or-addon")
equal(widget.resource, "another-addon", "diagnosis does not compete")

local originalCalls = 0
local host = {Render = function() originalCalls = originalCalls + 1; redraw(); return 123 end}
assert(NS.PostHook(handle, host, "Render", function() end))
assert(NS.PostHook(handle, host, "Render", function() end))
equal(hookCount, 1, "same hook target installed once")
equal(host.Render(), 123, "posthook preserves return")
for _ = 1, 4 do NS.SetOption("enabled", nil, false); NS.SetOption("enabled", nil, true) end
equal(hookCount, 1, "enable does not reinstall hook")
check(NS.UnregisterIntegration(handle))
equal(widget.resource, "host-own-file")
check(host.Render() == 123 and originalCalls == 2, "unregister preserves original function")
local replacement = assert(NS.RegisterIntegration("fixture", {refresh=function() end}))
assert(NS.PostHook(replacement, host, "Render", function() end))
equal(hookCount, 1, "re-register reuses inert hook")

local uvTexture = texture()
local applied = assert(NS.ApplyDescriptor(uvTexture, {kind="atlas",atlas="fixture-sheet"}, {.1,.9,.2,.8}))
equal(uvTexture.atlasSize, false, "SetAtlas must retain dimensions")
equal(uvTexture.size, 37)
check(math.abs(uvTexture.uv[1] - .275) < 1e-9, "crop composed within atlas cell")
check(math.abs(uvTexture.uv[2] - .55) < 1e-9)
assert(NS.ApplyDescriptor(uvTexture, {kind="texture",fileDataID=132355,uv={0,1,0,1}}))
equal(uvTexture.uv[1], 0); equal(uvTexture.uv[8], 1)
assert(NS.ApplyDescriptor(uvTexture, {kind="texture",path="fixture-rotated",uv={0,1,1,1,0,0,1,0}}))
equal(uvTexture.uv[2], 1, "eight-coordinate transforms preserved")
check(not NS.ApplyDescriptor(uvTexture, {kind="atlas",atlas="missing"}))
check(not NS.ApplyDescriptor(uvTexture, {kind="texture",fileDataID=132355}, secret))
local markup = assert(NS.GetMarkup(arms, {width=18,height=21,offsetX=2,offsetY=-1}))
equal(markup, "|T132355:21:18:2:-1:64:64:0:64:0:64|t")
local prefix, suffix = "|| |cffeeaa00", "|r |Hitem:6948|h[Host]|h"
equal(prefix .. markup .. suffix, "|| |cffeeaa00" .. markup .. "|r |Hitem:6948|h[Host]|h")
check(not NS.GetMarkup(combat, {width=18,height=18}), "exceptions yield host text fallback")
check(not NS.GetMarkup(arms, {height=18}), "dimensions explicit")
check(not NS.GetMarkup(arms, {width=18,height=18,offsetX=secret}), "secret offsets rejected")
equal(assert(NS.MarkupDescriptor({kind="atlas",atlas="fixture-sheet"}, {width=12,height=13})), "|A:fixture-sheet:13:12:0:0|a")

local protected = texture(); protected.protected = true
inCombat = true
check(not NS.CanTouch(protected), "protected textures deferred")
local parent = texture(); parent.protected = true
local child = texture(); child.parent = parent
check(not NS.CanTouch(child), "protected ancestor deferred")
local deferrals = 0
local deferred = assert(NS.RegisterIntegration("deferred", {refresh=function() deferrals=deferrals+1 end}))
NS.RefreshIntegration(deferred)
equal(deferrals, 0, "host redraw never requested during combat")
NS.UnregisterIntegration(deferred)
inCombat = false
NS.RefreshAll()
equal(deferrals, 1, "unregistered consumer native redraw deferred until combat ends")
protected.protected, protected.forbidden = false, true
check(not NS.CanTouch(protected))
protected.forbidden, protected.restricted = false, true
check(not NS.CanTouch(protected))
check(not NS.Apply(replacement, secret, arms, {token=1}), "secret widget not compared")
check(not NS.Apply(secret, widget, arms, {token=1}), "secret integration rejected")
check(not NS.Apply(replacement, widget, arms, {token=secret}), "secret token not indexed")
check(not NS.Release(secret, 1))

local failedWidget = texture(); failedWidget.fail = true
local failedHandle
local failedRedraws = 0
failedHandle = assert(NS.RegisterIntegration("failure", {refresh=function()
    failedRedraws = failedRedraws + 1
    failedWidget.resource = "valid-host-fallback"
    NS.Apply(failedHandle, failedWidget, arms, {token=1})
end}))
NS.RefreshIntegration(failedHandle)
equal(failedWidget.resource, "valid-host-fallback", "partial failed write repaired by host")
check(failedHandle.failed and failedRedraws == 2, "failure disables only adapter and repairs once")

local hookWidget, hookHandle = texture()
local hookHost = {Draw = function() hookWidget:SetTexture("native-current-owner") end}
hookHandle = assert(NS.RegisterIntegration("hook-failure", {refresh=function() hookHost.Draw() end}))
assert(NS.PostHook(hookHandle, hookHost, "Draw", function()
    assert(NS.Apply(hookHandle, hookWidget, arms, {token=1}))
    error("fixture failure after partial callback")
end))
hookHost.Draw()
check(hookHandle.failed, "posthook failure isolated")
equal(hookWidget.resource, "native-current-owner", "posthook failure repairs already-applied icon")
check(next(hookHandle.bindings) == nil, "posthook failure clears associations")

local refreshWidget, refreshHandle, refreshCalls = texture(), nil, 0
refreshHandle = assert(NS.RegisterIntegration("refresh-failure", {refresh=function()
    refreshCalls = refreshCalls + 1
    refreshWidget:SetTexture("native-current-refresh")
    NS.Apply(refreshHandle, refreshWidget, arms, {token=1})
    error("fixture refresh failure after write")
end}))
NS.RefreshIntegration(refreshHandle)
check(refreshHandle.failed and refreshCalls == 2, "failed refresh has one bounded native repair")
equal(refreshWidget.resource, "native-current-refresh", "refresh failure repairs partial write")
check(next(refreshHandle.bindings) == nil, "refresh failure releases associations")

local notifications = 0
local unsubscribe = assert(NS.Subscribe(function(reason) notifications=notifications+1; equal(reason,"configuration") end))
NS.SetOption("debug", nil, true); unsubscribe(); NS.SetOption("debug", nil, false)
equal(notifications, 1, "unsubscribe removes callback")
local capabilities = RetailSpecIconsForeverAPI.GetCapabilities()
capabilities.identityKinds.nativeKey = false
check(RetailSpecIconsForeverAPI.GetCapabilities().identityKinds.nativeKey, "capabilities are copies")
RetailSpecIconsForeverDB = {schemaVersion=0, custom={preserved=true}, enabled="bad", preserve={bad="bad",[3]=true}}
NS.LoadConfig()
check(NS.Config.enabled and NS.Config.custom.preserved, "migration preserves unknown fields and defaults invalid fields")
check(next(NS.Config.preserve) == nil, "invalid per-spec configuration removed safely")
local legacy = {schemaVersion=1, enabled=true, debug=false,
    integrations={fixture=false, foreign_integration=false}, preserve={foreign_branch=true}}
for _, entry in ipairs(NS.Data.entries) do
    if entry.decision == "replace" and entry.nativeKey ~= "survival" then
        legacy.preserve[entry.classToken .. ":" .. entry.nativeKey] = true
    end
end
legacy.preserve["ROGUE:combat"], legacy.preserve["DRUID:feral_combat"] = true, true
RetailSpecIconsForeverDB = legacy
NS.LoadConfig()
equal(NS.Config.retailDefaultsRevision, 1, "upgrade applies all retail defaults once")
for _, entry in ipairs(NS.Data.entries) do
    if entry.decision == "replace" then
        equal(NS.Resolve(NS.MakeIdentity(entry)).decision, "replace", "legacy keep flag must not block requested retail " .. entry.nativeKey)
    end
end
check(NS.Config.preserve.foreign_branch and NS.Config.integrations.foreign_integration == false, "unknown preferences survive apply-all migration")
check(NS.Config.preserve["ROGUE:combat"] and NS.Config.preserve["DRUID:feral_combat"], "hard exception preferences retained")
NS.Config.preserve["HUNTER:beast_mastery"] = true
NS.Config.enabled = false
NS.LoadConfig()
check(not NS.Config.enabled and NS.Config.preserve["HUNTER:beast_mastery"], "later preferences never reset at reload")
local allNotifications = 0
local stopAll = NS.Subscribe(function() allNotifications = allNotifications + 1 end)
check(NS.ApplyAllRetail(), "explicit apply-all succeeds")
equal(allNotifications, 1, "apply-all sends one change notification")
stopAll()
check(NS.Config.enabled and not NS.Config.preserve["HUNTER:beast_mastery"], "explicit apply-all activates retail")
equal(NS.Resolve(identity("HUNTER", "beast_mastery")).icon.fileDataID, 461112)
equal(NS.Resolve(identity("HUNTER", "marksmanship")).icon.fileDataID, 236179)
equal(NS.Resolve(identity("HUNTER", "survival")).icon.fileDataID, 461113)
local future = {schemaVersion=42, enabled=false}; RetailSpecIconsForeverDB=future
NS.LoadConfig()
check(NS.ConfigReadOnly and RetailSpecIconsForeverDB == future, "future saved schema never overwritten")
check(not NS.SetOption("enabled", nil, false), "future schema read-only")
check(not NS.ApplyAllRetail() and RetailSpecIconsForeverDB == future, "apply-all never rewrites future schema")
NS.Client.build, NS.Client.supported = 99999, false
equal(NS.Resolve(arms).decision, "keep", "new client build defaults to original")
check(not NS.ResourceDescriptor(132355))
print("core fixtures: " .. checks .. " assertions passed")
