local _, NS = ...
local audited = {
    {id = "blizzard-damage-meter", label = "Blizzard Damage Meter", addon = "Blizzard_DamageMeter", reason = "secret-icon-without-public-branch"},
    {id = "details", label = "Details!", addon = "Details", reason = "branch-provenance-unavailable"},
    {id = "betterblizzframes", label = "BetterBlizzFrames", addon = "BetterBlizzFrames", reason = "branch-provenance-unavailable"},
    {id = "betterblizzplates", label = "BetterBlizzPlates", addon = "BetterBlizzPlates", reason = "branch-provenance-unavailable"},
    {id = "miniauras", label = "MiniAuras", addon = "MiniAuras", reason = "no-supported-render-provider"},
    {id = "elvui", label = "ElvUI", addon = "ElvUI", reason = "not-audited"},
    {id = "ellesmereui", label = "EllesmereUI", addon = "EllesmereUI", reason = "not-audited"},
    {id = "battlegroundenemiesfixed", label = "BattleGroundEnemiesFixed", addon = "BattleGroundEnemiesFixed", reason = "no-integration-provided"},
}

function NS.GetCapabilities()
    return {apiVersion = NS.API_VERSION, version = NS.VERSION,
        supported = NS.Client.supported, audited = NS.Client.audited, ready = NS.Config ~= nil,
        sourceClient = "forever", build = NS.Client.build, mappingVersion = NS.Data.version,
        identityKinds = {traitGroup = true, skillLine = true, nativeKey = true},
        presentation = {texture = true, atlas = NS.Client.capabilities.atlas,
            uv = true, textureMarkup = NS.Client.capabilities.textureMarkup,
            atlasMarkup = NS.Client.capabilities.atlasMarkup},
        client = NS.Copy(NS.Client)}
end

function NS.GetStatus()
    NS.Call("diagnostic", NS.AuditBindings)
    local integrations = {}
    for id, state in pairs(NS.AdapterStates) do
        local entry = NS.Copy(state)
        local handle = NS.Integrations[id]
        if handle then
            if handle.failed then entry.state, entry.reason = "error", handle.failureReason or "callback-error"
            elseif not NS.IsEnabled(id) then entry.state, entry.reason = "disabled", "configuration"
            end
        end
        entry.incident = NS.Incidents[id]
        integrations[#integrations + 1] = entry
    end
    for id, handle in pairs(NS.Integrations) do
        if not NS.AdapterStates[id] then
            integrations[#integrations + 1] = {id = id, label = handle.label,
                state = NS.IsEnabled(id) and "active" or "disabled",
                reason = "consumer-registered", incident = NS.Incidents[id]}
        end
    end
    for _, candidate in ipairs(audited) do
        local version = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(candidate.addon, "Version")
        if not NS.IsPublic(version, "string") then version = nil end
        integrations[#integrations + 1] = {id = candidate.id, label = candidate.label,
            state = version and "not-covered" or "absent", reason = candidate.reason, version = version}
    end
    table.sort(integrations, function(a, b) return a.id < b.id end)
    return {client = NS.Copy(NS.Client), integrations = integrations, mappingVersion = NS.Data.version,
        debug = NS.Config and NS.Config.debug or false, hooks = NS.HookCount,
        incidents = NS.Copy(NS.Incidents), readOnly = NS.ConfigReadOnly or false}
end

-- API version is independent of addon version. All calls use dot syntax.
RetailSpecIconsForeverAPI = {
    version = NS.API_VERSION,
    GetCapabilities = NS.GetCapabilities,
    Resolve = NS.Resolve,
    RegisterIntegration = NS.RegisterIntegration,
    UnregisterIntegration = NS.UnregisterIntegration,
    Apply = NS.Apply,
    Release = NS.Release,
    GetMarkup = NS.GetMarkup,
    Subscribe = NS.Subscribe,
}
