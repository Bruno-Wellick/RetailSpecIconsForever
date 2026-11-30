local _, NS = ...
local subscribers = {}

local function applyAllDefaults(config)
    config.enabled = true
    -- Only verified replaceable branches and known integrations are affected.
    -- Combat/Feral and unknown consumer preferences retain their own policy.
    for _, entry in ipairs(NS.Data.entries) do
        if entry.decision == "replace" then
            config.preserve[entry.classToken .. ":" .. entry.nativeKey] = nil
        end
    end
    for id in pairs(NS.AdapterDefinitions) do config.integrations[id] = nil end
    for id in pairs(NS.Integrations) do config.integrations[id] = nil end
    if not (type(config.retailDefaultsRevision) == "number" and config.retailDefaultsRevision >= 1) then
        config.retailDefaultsRevision = 1
    end
end

function NS.LoadConfig()
    local saved = RetailSpecIconsForeverDB
    NS.ConfigReadOnly = false
    if type(saved) ~= "table" then saved = {} end
    if type(saved.schemaVersion) == "number" and saved.schemaVersion > 1 then
        NS.ConfigReadOnly = true
        NS.Config = {schemaVersion = 1, enabled = true, debug = false, integrations = {}, preserve = {}}
        NS.Note("config", "newer-schema-read-only")
        return
    end
    saved.schemaVersion = 1
    if type(saved.enabled) ~= "boolean" then saved.enabled = true end
    if type(saved.debug) ~= "boolean" then saved.debug = false end
    for _, field in ipairs({"integrations", "preserve"}) do
        if type(saved[field]) ~= "table" then saved[field] = {} end
        for key, value in pairs(saved[field]) do
            if type(key) ~= "string" or type(value) ~= "boolean" then saved[field][key] = nil end
        end
    end
    -- 0.1.2: the user requested every supported retail icon. Old keep-original
    -- checkboxes had disabled all 24 legacy branches, leaving only new Survival.
    -- Apply the requested defaults once; subsequent user choices survive reload.
    if not (type(saved.retailDefaultsRevision) == "number" and saved.retailDefaultsRevision >= 1) then
        applyAllDefaults(saved)
    end
    RetailSpecIconsForeverDB = saved
    NS.Config = saved
end

function NS.ApplyAllRetail()
    if not NS.Config then return nil, "not-ready" end
    if NS.ConfigReadOnly then return nil, "newer-schema-read-only" end
    applyAllDefaults(NS.Config)
    if NS.RefreshAll then NS.RefreshAll() end
    NS.NotifyChanged("configuration")
    return true
end

function NS.IsEnabled(id)
    return NS.Config and NS.Config.enabled and NS.Config.integrations[id] ~= false
end

function NS.Subscribe(callback)
    if type(callback) ~= "function" then return nil, "invalid-callback" end
    local subscription = {callback = callback}
    subscribers[subscription] = true
    return function() subscribers[subscription] = nil end
end

function NS.NotifyChanged(reason)
    local snapshot = {}
    for subscription in pairs(subscribers) do snapshot[#snapshot + 1] = subscription end
    for _, subscription in ipairs(snapshot) do
        if subscribers[subscription] then NS.Call("subscriber", subscription.callback, reason, NS.Data.version) end
    end
    if NS.RefreshUI then NS.RefreshUI() end
end

function NS.SetOption(kind, key, value)
    if NS.ConfigReadOnly then return nil, "newer-schema-read-only" end
    if not NS.IsPublic(value, "boolean") then return nil, "invalid-option" end
    if kind == "enabled" or kind == "debug" then
        NS.Config[kind] = value
    elseif (kind == "integration" or kind == "preserve") and NS.IsPublic(key, "string") then
        local field = kind == "integration" and "integrations" or "preserve"
        NS.Config[field][key] = value
    else
        return nil, "invalid-option"
    end
    if NS.RefreshAll then NS.RefreshAll() end
    NS.NotifyChanged("configuration")
    return true
end
