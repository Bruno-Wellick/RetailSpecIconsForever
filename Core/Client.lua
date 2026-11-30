local _, NS = ...
local version, build, date, interface = GetBuildInfo()
local safe = NS.IsPublic(version, "string") and NS.IsPublic(build, "string")
    and NS.IsPublic(interface, "number")
local buildNumber = safe and tonumber(build) or 0
local auditedBuild = NS.Data and NS.Data.verifiedBuilds
    and NS.Data.verifiedBuilds[buildNumber] == true or false
local clientFormat = safe and version:match("^%d+%.%d+%.%d+$") ~= nil
    and build:match("^%d+$") ~= nil and buildNumber > 0 and buildNumber < math.huge
local foreverProject = NS.IsPublic(WOW_PROJECT_ID, "number")
    and NS.IsPublic(WOW_PROJECT_CAMELOT, "number") and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT

NS.Client = {
    version = safe and version or "unavailable",
    build = buildNumber,
    interface = safe and interface or 0,
    supported = clientFormat and foreverProject and interface == 16001 or false,
    audited = auditedBuild,
    capabilities = {
        secrets = type(issecretvalue) == "function",
        hooks = type(hooksecurefunc) == "function",
        resourceIdentity = type(GetFileIDFromPath) == "function",
        traits = C_Traits and type(C_Traits.GetGroupDisplayInfoByTreeID) == "function" or false,
        atlas = C_Texture and type(C_Texture.GetAtlasExists) == "function" or false,
        textureMarkup = type(CreateTextureMarkup) == "function",
        atlasMarkup = type(CreateAtlasMarkup) == "function",
    },
}
-- Project/interface and API contracts establish compatibility. Audited build
-- numbers describe evidence only; a compatible maintenance patch keeps working.
NS.Client.supported = NS.Client.supported and NS.Client.capabilities.secrets
    and NS.Client.capabilities.hooks and NS.Client.capabilities.resourceIdentity
NS.Client.audited = NS.Client.supported and auditedBuild

function NS.CanTouch(region)
    if not NS.Client.supported then return false, "unsupported-client" end
    if not NS.IsObject(region) then return false, "invalid-widget" end
    local current = region
    for _ = 1, 12 do
        if not NS.IsObject(current) then return false, "inaccessible-widget" end
        if current.IsForbidden then
            local forbidden = current:IsForbidden()
            if not NS.IsPublic(forbidden, "boolean") or forbidden then return false, "forbidden-widget" end
        end
        if current.HasSecretValues then
            local secret = current:HasSecretValues()
            if not NS.IsPublic(secret, "boolean") or secret then return false, "restricted-widget" end
        end
        if InCombatLockdown and InCombatLockdown() and current.IsProtected then
            local protected = current:IsProtected()
            if not NS.IsPublic(protected, "boolean") or protected then return false, "combat-protected" end
        end
        if not current.GetParent then return true end
        local parent = current:GetParent()
        if not NS.IsPublic(parent) then return false, "restricted-widget" end
        if parent == nil then return true end
        current = parent
    end
    return false, "parent-depth-limit"
end
