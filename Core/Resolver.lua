local _, NS = ...
local byClass, byGroup = {}, {}
for _, entry in ipairs(NS.Data.entries) do
    local class = byClass[entry.classToken] or {nativeKey = {}, skillLine = {}}
    byClass[entry.classToken] = class
    class.nativeKey[entry.nativeKey] = entry
    class.skillLine[entry.skillLineID] = entry
    byGroup[entry.treeID] = byGroup[entry.treeID] or {}
    byGroup[entry.treeID][entry.groupID] = entry
end

function NS.FindByGroup(treeID, groupID)
    if not NS.IsPublic(treeID, "number") or not NS.IsPublic(groupID, "number") then return nil end
    return byGroup[treeID] and byGroup[treeID][groupID]
end

function NS.MakeIdentity(entry)
    return {sourceClient = "forever", classToken = entry.classToken,
        kind = "traitGroup", treeID = entry.treeID, id = entry.groupID}
end

function NS.ResourceDescriptor(fileDataID)
    if not NS.Client.supported then return nil, "unverified-resource" end
    if not NS.IsPublic(fileDataID, "number") then return nil, "unverified-resource" end
    local record = NS.Data.resourceManifest[fileDataID]
    if not record or record.verifiedBuild ~= NS.Data.foreverBuild or record.available ~= true
        or record.verified ~= true then return nil, "unverified-resource" end
    if not NS.IsPublic(record.nativePath, "string") then return nil, "resource-identity-unavailable" end
    -- This validates the identity of an already audited native asset. It does
    -- not claim to hash pixels from Lua or re-audit a future client's bytes.
    local ok, nativeID = pcall(GetFileIDFromPath, record.nativePath)
    if not ok or not NS.IsPublic(nativeID, "number") or nativeID ~= fileDataID then
        return nil, "resource-identity-unavailable"
    end
    return {kind = "texture", fileDataID = fileDataID, path = record.nativePath, uv = {0, 1, 0, 1},
        width = record.width, height = record.height,
        provenance = {foreverBuild = NS.Data.foreverBuild, clientBuild = NS.Client.build,
            verifiedClientBuild = NS.Client.audited and NS.Client.build or nil,
            resourceCheck = NS.Client.audited and "audited" or "runtime-identity",
            retailBuild = NS.Data.retailBuild,
            sha256 = record.sha256, retailCKey = record.retailCKey, source = "Blizzard CASC"}}
end

local function keep(reason, entry)
    return {decision = "keep", reason = reason,
        key = entry and (entry.classToken .. ":" .. entry.nativeKey) or nil}
end

function NS.Resolve(identity)
    if not NS.IsPublic(identity, "table") then return keep("missing-identity") end
    for _, field in ipairs({"sourceClient", "classToken", "kind", "id", "treeID"}) do
        if not NS.IsPublic(identity[field]) then return keep("restricted-identity") end
    end
    if identity.sourceClient ~= "forever" then return keep("unsupported-source-client") end
    if type(identity.classToken) ~= "string" or type(identity.kind) ~= "string" then return keep("invalid-identity") end
    local class = byClass[identity.classToken]
    if not class then return keep("unknown-class") end
    local entry
    if identity.kind == "traitGroup" then
        if type(identity.treeID) ~= "number" or type(identity.id) ~= "number" then return keep("invalid-identity") end
        entry = NS.FindByGroup(identity.treeID, identity.id)
    elseif identity.kind == "skillLine" and type(identity.id) == "number" then
        entry = class.skillLine[identity.id]
    elseif identity.kind == "nativeKey" and type(identity.id) == "string" then
        entry = class.nativeKey[identity.id]
    else
        return keep("unsupported-identity-kind")
    end
    if not entry or entry.classToken ~= identity.classToken then return keep("unknown-branch") end
    -- Hard exceptions precede generic mechanisms and user options.
    if entry.decision ~= "replace" then return keep(entry.reason, entry) end
    if not NS.Client.supported then return keep("unsupported-client", entry) end
    if not NS.Config or not NS.Config.enabled then return keep("disabled", entry) end
    local key = entry.classToken .. ":" .. entry.nativeKey
    if NS.Config.preserve[key] then return keep("user-preserve", entry) end
    local descriptor, reason = NS.ResourceDescriptor(entry.retailFileDataID)
    if not descriptor then return keep(reason, entry) end
    return {decision = "replace", reason = entry.reason, key = key, icon = descriptor}
end
