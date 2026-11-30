-- Run from the repository root: luajit tests/client_patch.lua
-- Contract compatibility, resource identity and preferences; no pixel/taint claim.
local assertions = 0
local function Check(condition, message)
    assertions = assertions + 1
    assert(condition, message)
end

local secret = setmetatable({}, {
    __tostring = function() error("restricted value converted to text") end,
    __index = function() error("restricted value indexed") end,
    __eq = function() error("restricted value compared") end,
    __len = function() error("restricted value measured") end,
})

local expected = {
    SHAMAN = {elemental = 136048, enhancement = 237581, restoration = 136052},
    DRUID = {balance = 136096, feral_combat = false, restoration = 136041},
    HUNTER = {beast_mastery = 461112, marksmanship = 236179, survival = 461113},
    PALADIN = {holy = 135920, protection = 236264, retribution = 135873},
    ROGUE = {assassination = 236270, combat = false, subtlety = 132320},
    MAGE = {arcane = 135932, fire = 135810, frost = 135846},
    PRIEST = {discipline = 135940, holy = 237542, shadow = 136207},
    WARLOCK = {affliction = 136145, demonology = 136172, destruction = 136186},
    WARRIOR = {arms = 132355, fury = 132347, protection = 132341},
}

local function Identity(classToken, key)
    return {sourceClient = "forever", classToken = classToken, kind = "nativeKey", id = key}
end

local function Load(build, version, interface, options)
    options = options or {}
    GetBuildInfo = function() return version or "1.60.1", build, "fixture", interface or 16001 end
    WOW_PROJECT_ID = options.projectID == nil and 18 or options.projectID
    if options.noProjectConstant then WOW_PROJECT_CAMELOT = nil else WOW_PROJECT_CAMELOT = 18 end
    if options.noSecretGuard then issecretvalue = nil
    else issecretvalue = function(value) return rawequal(value, secret) end end
    if options.noHooks then hooksecurefunc = nil
    else hooksecurefunc = function() error("compatibility fixture must not install hooks") end end
    C_Traits, C_Texture = nil, nil
    CreateTextureMarkup, CreateAtlasMarkup = nil, nil
    local saved = options.saved or {
        schemaVersion = 1, retailDefaultsRevision = 1, enabled = true, debug = false,
        preserve = {}, integrations = {}, custom = {retained = true},
    }
    RetailSpecIconsForeverDB = saved
    local NS = {}
    assert(loadfile("Core/Init.lua"))("RetailSpecIconsForever", NS)
    assert(loadfile("Data/Equivalences.lua"))("RetailSpecIconsForever", NS)
    if options.prepareData then options.prepareData(NS.Data) end
    local paths, pathCalls = {}, 0
    for fileDataID, record in pairs(NS.Data.resourceManifest) do
        if type(record.nativePath) == "string" then paths[record.nativePath] = fileDataID end
    end
    local function ResolvePath(path)
        Check(type(path) == "string" and not rawequal(path, secret), "native resolver must receive a public canonical path")
        pathCalls = pathCalls + 1
        local id = paths[path]
        if id == options.missingAsset then return nil end
        if id == options.secretAsset then return secret end
        if id == options.mismatchedAsset then return id + 10000000 end
        return id
    end
    -- Verified native signature is GLOBAL, not C_Texture.GetFileIDFromPath.
    if options.noPathAPI or options.namespaceOnly then GetFileIDFromPath = nil
    else GetFileIDFromPath = ResolvePath end
    if options.namespaceOnly then C_Texture = {GetFileIDFromPath = ResolvePath} end
    assert(loadfile("Core/Client.lua"))("RetailSpecIconsForever", NS)
    assert(loadfile("Core/Config.lua"))("RetailSpecIconsForever", NS)
    assert(loadfile("Core/Resolver.lua"))("RetailSpecIconsForever", NS)
    NS.LoadConfig()
    return NS, saved, function() return pathCalls end
end

local function CheckSupported(build, version, audited, options)
    local NS, _, pathCalls = Load(build, version, 16001, options)
    Check(NS.Client.supported, "compatible Forever patch must not require a numeric-build allowlist")
    Check(NS.Client.build == tonumber(build), "diagnosis must report the actual current build")
    Check(NS.Client.audited == audited, "manual audit status must be independent of structural compatibility")
    Check(NS.Data.foreverBuild == 70938, "automatic compatibility must retain original audit provenance")
    local replaced, kept = 0, 0
    for classToken, branches in pairs(expected) do
        for key, target in pairs(branches) do
            local resolution = NS.Resolve(Identity(classToken, key))
            if target then
                replaced = replaced + 1
                Check(resolution.decision == "replace" and resolution.icon and resolution.icon.fileDataID == target,
                    classToken .. ":" .. key .. " must keep its verified retail resource")
            else
                kept = kept + 1
                Check(resolution.decision == "keep" and resolution.icon == nil,
                    classToken .. ":" .. key .. " must keep its original context")
            end
        end
    end
    Check(replaced == 25 and kept == 2, "compatible patches must retain 25 targets and two hard exceptions")
    local resourceCount = 0
    for fileDataID, record in pairs(NS.Data.resourceManifest) do
        resourceCount = resourceCount + 1
        Check(type(record.nativePath) == "string" and record.nativePath ~= "", "each resource needs an audited canonical path")
        local descriptor = NS.ResourceDescriptor(fileDataID)
        Check(descriptor and descriptor.fileDataID == fileDataID, "resource must resolve to its expected native ID")
        Check(record.verifiedBuild == 70938, "a compatible patch must not rewrite the primary byte audit")
        Check(descriptor.provenance.clientBuild == tonumber(build), "descriptor must report the current runtime build")
        Check(descriptor.provenance.verifiedClientBuild == (audited and tonumber(build) or nil),
            "unaudited future patches must not claim a new manual byte audit")
        Check(descriptor.provenance.resourceCheck == (audited and "audited" or "runtime-identity"),
            "descriptor must distinguish baseline audit from automatic resource identity checking")
    end
    Check(resourceCount == 34 and pathCalls() >= 34, "all 34 resources require native identity checks")
    Check(NS.Resolve(Identity("HUNTER", "survival")).reason == "user-requested-retail-survival-art",
        "automatic compatibility must preserve Survival's explicit visual-override reason")
end

-- Future build first: pre-fix allowlisted builds disable all replacements here.
CheckSupported("71140", "1.60.1", false)
CheckSupported("71141", "1.60.2", false)
CheckSupported("70938", "1.60.1", true)
CheckSupported("71037", "1.60.1", true)
CheckSupported("71139", "1.60.1", true)
CheckSupported("70938", "1.60.1", false, {prepareData = function(data) data.verifiedBuilds = nil end})

local function CheckRejected(build, version, interface, options)
    local NS = Load(build, version, interface, options)
    Check(not NS.Client.supported, "foreign client, missing capability or invalid public metadata must be rejected")
    local resolution = NS.Resolve(Identity("HUNTER", "beast_mastery"))
    Check(resolution.decision == "keep" and resolution.reason == "unsupported-client" and resolution.icon == nil,
        "incompatible client must preserve its native presentation")
    Check(NS.ResourceDescriptor(132355) == nil, "incompatible client must not authenticate preview or presentation resources")
end

CheckRejected("71140", "1.60.1", 16001, {projectID = 1})
CheckRejected("71140", "1.60.1", 16001, {projectID = secret})
CheckRejected("71140", "1.60.1", 16001, {noProjectConstant = true})
CheckRejected("71140", "1.60.1", 16002)
CheckRejected("garbage")
CheckRejected(nil)
CheckRejected(71140)
CheckRejected(secret)
CheckRejected("71140", "garbage")
CheckRejected("71140", secret)
CheckRejected("71140", "1.60.1", secret)
CheckRejected("71140", "1.60.1", 16001, {noSecretGuard = true})
CheckRejected("71140", "1.60.1", 16001, {noHooks = true})
CheckRejected("71140", "1.60.1", 16001, {noPathAPI = true})
CheckRejected("71140", "1.60.1", 16001, {namespaceOnly = true})

-- One missing/mismatched/restricted resource must not kill every integration.
for _, failure in ipairs({"missingAsset", "mismatchedAsset", "secretAsset"}) do
    local NS = Load("71140", "1.60.2", 16001, {[failure] = 132355})
    Check(NS.Client.supported, "one asset failure must not invalidate client contracts")
    Check(NS.ResourceDescriptor(132355) == nil, "bad native resource identity must be rejected")
    Check(NS.Resolve(Identity("WARRIOR", "arms")).decision == "keep", "affected branch must preserve its host icon")
    Check(NS.Resolve(Identity("HUNTER", "beast_mastery")).icon.fileDataID == 461112,
        "unaffected resources must continue replacing normally")
end

local NS = Load("71140")
local record = NS.Data.resourceManifest[132355]
for _, field in ipairs({"available", "verified"}) do
    local original = record[field]
    record[field] = false
    Check(NS.ResourceDescriptor(132355) == nil, "automatic compatibility must not bypass baseline resource verification")
    record[field] = original
end
local originalPath, originalBuild = record.nativePath, record.verifiedBuild
record.nativePath = "Interface\\Icons\\unverified-fixture-path"
Check(NS.ResourceDescriptor(132355) == nil, "unknown path must not inherit the ID's previous availability")
record.nativePath = originalPath
record.verifiedBuild = 99999
Check(NS.ResourceDescriptor(132355) == nil, "unaudited source metadata must not inherit future-client compatibility")
record.verifiedBuild = originalBuild
NS.Data.resourceManifest[9999999] = {available = true, verified = true, verifiedBuild = 70938,
    nativePath = originalPath, width = 64, height = 64}
Check(NS.ResourceDescriptor(9999999) == nil, "a forged manifest key must not pass another resource's canonical identity")

-- No patch gate or structural probe may reset current user preferences.
local saved = {
    schemaVersion = 1, retailDefaultsRevision = 1, enabled = true, debug = true,
    preserve = {["HUNTER:beast_mastery"] = true}, integrations = {fixture = false},
    custom = {retained = true},
}
local preferred = Load("71140", "1.60.2", 16001, {saved = saved})
Check(preferred.Config == saved and RetailSpecIconsForeverDB == saved, "compatible patch must retain the SavedVariables table")
Check(preferred.Config.debug and preferred.Config.custom.retained and preferred.Config.integrations.fixture == false,
    "compatible patch must retain debug, unknown preferences and integration choices")
Check(preferred.Resolve(Identity("HUNTER", "beast_mastery")).reason == "user-preserve", "existing branch opt-out must survive")
Check(preferred.Resolve(Identity("HUNTER", "marksmanship")).decision == "replace", "one branch opt-out must not disable others")
saved.enabled = false
local disabled = Load("71140", "1.60.2", 16001, {saved = saved})
Check(disabled.Resolve(Identity("HUNTER", "marksmanship")).reason == "disabled", "compatible patch must retain global opt-out")
print("Client compatibility fixtures: " .. assertions .. " assertions passed (contract-based; no in-game claim)")
