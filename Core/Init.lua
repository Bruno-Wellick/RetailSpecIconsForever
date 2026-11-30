local addonName, NS = ...
NS.name = addonName
NS.VERSION = "0.2.1"
NS.API_VERSION = 1
NS.Integrations = {}
NS.AdapterDefinitions = {}
NS.AdapterStates = {}
NS.Incidents = {}
NS.HookCount = 0

function NS.IsPublic(value, expectedType)
    if issecretvalue and issecretvalue(value) then return false end
    return expectedType == nil or type(value) == expectedType
end

function NS.IsObject(value)
    if not NS.IsPublic(value) then return false end
    local kind = type(value)
    return kind == "table" or kind == "userdata"
end

function NS.Copy(value)
    if not NS.IsPublic(value) then return nil end
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do
        if NS.IsPublic(key) and NS.IsPublic(item) then result[key] = NS.Copy(item) end
    end
    return result
end

function NS.Note(id, reason)
    -- Only our own short reason codes, never unit data or caught error objects.
    if not NS.IsPublic(id, "string") or not NS.IsPublic(reason, "string") then return end
    local changed = NS.Incidents[id] ~= reason
    NS.Incidents[id] = reason
    if changed and NS.Config and NS.Config.debug and NS.Print then NS.Print(id .. ": " .. reason) end
end

function NS.Call(id, callback, ...)
    local ok, result = pcall(callback, ...)
    if not ok then NS.Note(id, "callback-error") end
    return ok, result
end

function NS.Print(message)
    if not NS.IsPublic(message, "string") then return end
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffRSIF|r: " .. message)
    elseif print then
        print("RSIF: " .. message)
    end
end
