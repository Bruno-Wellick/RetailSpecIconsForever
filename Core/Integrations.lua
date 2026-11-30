local _, NS = ...
local textureBindings = setmetatable({}, {__mode = "k"})
local hooks = setmetatable({}, {__mode = "k"})
local knownHandles = setmetatable({}, {__mode = "k"})
local knownBindings = setmetatable({}, {__mode = "k"})

local function forget(binding)
    if not binding.active then return end
    local texture = binding.textureRef[1]
    if texture and textureBindings[texture] == binding then textureBindings[texture] = nil end
    binding.handle.bindings[binding] = nil
    binding.active = false
end

function NS.ForgetTextures(handle)
    for binding in pairs(handle.bindings) do forget(binding) end
end

function NS.RefreshIntegration(handle, suppressTexture)
    if handle.refreshing then
        if suppressTexture then handle.repairPending = true end
        return
    end
    if suppressTexture then handle.suppressed[suppressTexture] = true end
    NS.ForgetTextures(handle)
    if InCombatLockdown and InCombatLockdown() then
        handle.refreshPending = true
        NS.Note(handle.id, "combat-refresh-deferred")
        return
    end
    handle.refreshing = true
    handle.refreshPending = false
    if NS.Incidents[handle.id] == "combat-refresh-deferred" then NS.Incidents[handle.id] = nil end
    local ok = NS.Call(handle.id, handle.refresh)
    if not ok then
        handle.failed, handle.failureReason, handle.repairPending = true, "callback-error", true
        NS.AdapterStates[handle.id] = {id = handle.id, label = handle.label, state = "error", reason = "callback-error"}
    end
    handle.suppressed = setmetatable({}, {__mode = "k"})
    handle.refreshing = false
    if handle.repairPending then
        handle.repairPending = false
        NS.ForgetTextures(handle)
        -- A partial presentation failure disables this integration first.
        -- Its native redraw therefore cannot reacquire any substitution.
        handle.refreshing = true
        NS.Call(handle.id, handle.refresh)
        handle.refreshing = false
    end
end

function NS.RegisterIntegration(id, options)
    if not NS.IsPublic(id, "string") or id == "" or #id > 80 or not id:match("^[%w_.%-]+$") then return nil, "invalid-integration-id" end
    if not NS.IsPublic(options, "table") or not NS.IsPublic(options.refresh, "function") then return nil, "refresh-required" end
    if NS.Integrations[id] then return nil, "already-registered" end
    local handle = {id = id, label = NS.IsPublic(options.label, "string") and options.label or id,
        refresh = options.refresh, registered = true, bindings = setmetatable({}, {__mode = "k"}),
        suppressed = setmetatable({}, {__mode = "k"})}
    NS.Integrations[id] = handle
    knownHandles[handle] = true
    return handle
end

local function validHandle(handle)
    return NS.IsPublic(handle, "table") and knownHandles[handle] and handle.registered and NS.Integrations[handle.id] == handle
end

function NS.UnregisterIntegration(handle)
    if not validHandle(handle) then return nil, "invalid-integration" end
    handle.registered = false
    NS.Integrations[handle.id] = nil
    for _, methods in pairs(hooks) do
        for _, dispatch in pairs(methods) do dispatch.listeners[handle] = nil end
    end
    -- Retain only deferred redraw work until combat ends, never a hook listener.
    if InCombatLockdown and InCombatLockdown() then
        NS.PendingUnregister = NS.PendingUnregister or {}
        NS.PendingUnregister[handle] = true
    end
    NS.RefreshIntegration(handle)
    return true
end

function NS.Apply(handle, texture, identity, context)
    if not validHandle(handle) or handle.failed then return nil, "inactive-integration" end
    if not NS.IsEnabled(handle.id) then return nil, "integration-disabled" end
    if not NS.IsPublic(texture) then return nil, "restricted-widget" end
    if handle.suppressed[texture] then return nil, "released" end
    if not NS.IsPublic(context, "table") or not NS.IsPublic(context.token) or context.token == nil then return nil, "context-token-required" end
    local tokenType = type(context.token)
    if tokenType ~= "string" and tokenType ~= "number" and tokenType ~= "table" then return nil, "invalid-context-token" end
    local allowed, reason = NS.CanTouch(texture)
    if not allowed then NS.Note(handle.id, reason); return nil, reason end
    local previous = textureBindings[texture]
    if previous then forget(previous) end
    local resolution = NS.Resolve(identity)
    if resolution.decision ~= "replace" then return nil, resolution.reason end
    -- Callers render their current native state before Apply. No stale snapshot.
    local ok, fingerprint, applyReason = pcall(NS.ApplyDescriptor, texture, resolution.icon, context.crop)
    if not ok or not fingerprint then
        reason = ok and applyReason or "presentation-error"
        NS.Note(handle.id, reason)
        handle.failed, handle.failureReason = true, reason
        -- Undo a partial write using the consumer's CURRENT state, without reapplying.
        NS.RefreshIntegration(handle, texture)
        return nil, reason
    end
    local binding = {handle = handle, token = context.token, key = resolution.key, active = true,
        fingerprint = fingerprint, textureRef = setmetatable({texture}, {__mode = "v"})}
    textureBindings[texture] = binding
    handle.bindings[binding] = true
    knownBindings[binding] = true
    return binding
end

function NS.Release(binding, token)
    if not NS.IsPublic(binding, "table") or not knownBindings[binding] or not NS.IsPublic(token) or not binding.active then return nil, "stale-binding" end
    if binding.token ~= token then return nil, "stale-context" end
    local texture = binding.textureRef[1]
    if not texture or textureBindings[texture] ~= binding then return nil, "stale-binding" end
    local handle = binding.handle
    forget(binding)
    NS.RefreshIntegration(handle, texture)
    return true
end

function NS.PostHook(handle, target, method, callback)
    if not validHandle(handle) or not NS.IsObject(target) or type(target[method]) ~= "function"
        or type(callback) ~= "function" then return nil, "invalid-hook" end
    hooks[target] = hooks[target] or {}
    local dispatch = hooks[target][method]
    if not dispatch then
        dispatch = {listeners = {}}
        hooks[target][method] = dispatch
        hooksecurefunc(target, method, function(...)
            if dispatch.running then return end
            dispatch.running = true
            for owner, listener in pairs(dispatch.listeners) do
                if owner.registered and not owner.failed and NS.IsEnabled(owner.id) then
                    local ok = NS.Call(owner.id, listener, ...)
                    if not ok then
                        owner.failed, owner.failureReason = true, "callback-error"
                        if owner.refreshing then owner.repairPending = true
                        else NS.RefreshIntegration(owner) end
                    end
                end
            end
            dispatch.running = false
        end)
        NS.HookCount = NS.HookCount + 1
    end
    -- Keyed by integration ID so unregister/re-register doesn't accumulate callbacks.
    for owner in pairs(dispatch.listeners) do
        if owner.id == handle.id then dispatch.listeners[owner] = nil end
    end
    dispatch.listeners[handle] = callback
    return true
end

function NS.RegisterAdapter(id, definition)
    NS.AdapterDefinitions[id] = definition
    NS.AdapterStates[id] = {id = id, label = definition.label or id, state = "waiting", reason = "not-loaded"}
end

function NS.TryAdapters()
    for id, definition in pairs(NS.AdapterDefinitions) do
        if not NS.Integrations[id] then
            local reason, ready
            if not NS.Client.supported then
                reason = "unsupported-client"
            else
                local ok, result, detail = pcall(definition.probe)
                ready = ok and result
                reason = ok and detail or "probe-error"
            end
            if ready then
                local handle = NS.RegisterIntegration(id, {label = definition.label, refresh = definition.refresh})
                local ok = handle and NS.Call(id, definition.install, handle)
                if ok then
                    NS.AdapterStates[id] = {id = id, label = definition.label, state = "active", reason = "pending-in-game-test"}
                    NS.RefreshIntegration(handle)
                else
                    if handle then
                        handle.failed, handle.failureReason = true, "install-error"
                        NS.RefreshIntegration(handle)
                    end
                    NS.AdapterStates[id] = {id = id, label = definition.label, state = "error", reason = "install-error"}
                end
            else
                NS.AdapterStates[id] = {id = id, label = definition.label, state = "unavailable", reason = reason or "not-loaded"}
            end
        end
    end
end

function NS.RefreshAll()
    for _, handle in pairs(NS.Integrations) do NS.RefreshIntegration(handle) end
    if NS.PendingUnregister and not (InCombatLockdown and InCombatLockdown()) then
        for handle in pairs(NS.PendingUnregister) do
            NS.PendingUnregister[handle] = nil
            NS.RefreshIntegration(handle)
        end
    end
end

function NS.AuditBindings()
    for texture, binding in pairs(textureBindings) do
        if binding.active and NS.CanTouch(texture) then
            local kind = binding.fingerprint.kind
            local value
            if kind == "atlas" then
                if texture.GetAtlas then value = texture:GetAtlas() end
            elseif texture.GetTextureFileID then
                value = texture:GetTextureFileID()
            elseif texture.GetTexture then
                value = texture:GetTexture()
            end
            if NS.IsPublic(value) and value ~= binding.fingerprint.asset then
                NS.Note(binding.handle.id, "overwritten-by-host-or-addon")
                -- Let the later writer win; diagnosis never initiates a repaint.
            end
        end
    end
end
