local addonName, NS = ...
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        NS.LoadConfig()
        NS.TryAdapters()
        NS.NotifyChanged("ready")
    elseif NS.Config then
        NS.TryAdapters()
        if event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_LOGIN"
            or event == "PLAYER_ENTERING_WORLD" then NS.RefreshAll() end
    end
end)

-- Verified Forever 70938 signals, emitted after the native OnShow initializes
-- its current config/categories. Catch a lazily created UI even if no further
-- ADDON_LOADED occurs. Existing adapters already follow their renderer hooks;
-- opening a window must not start a second repaint loop or force-load the UI.
if NS.IsObject(EventRegistry) and NS.IsPublic(EventRegistry.RegisterCallback, "function") then
    local function DiscoverPlayerSpells()
        if NS.Config then NS.TryAdapters() end
    end
    EventRegistry:RegisterCallback("PlayerSpellsFrame.TalentTab.Show", DiscoverPlayerSpells, frame)
    EventRegistry:RegisterCallback("PlayerSpellsFrame.SpellBookFrame.Show", DiscoverPlayerSpells, frame)
end

SLASH_RETAILSPECICONSFOREVER1 = "/rsif"
SlashCmdList.RETAILSPECICONSFOREVER = function(message)
    if not NS.Config then return end
    message = NS.IsPublic(message, "string") and message or ""
    local command = message:match("^%s*(%S*)") or ""
    command = command:lower()
    if command == "status" then
        NS.PrintStatus()
    elseif command == "all" then
        local ok, reason = NS.ApplyAllRetail()
        if not ok then NS.Print(reason) end
    elseif command == "preview" then
        NS.ShowPreview()
    elseif command == "debug" then
        NS.SetOption("debug", nil, not NS.Config.debug)
        NS.Print("debug=" .. (NS.Config.debug and "on" or "off"))
    elseif command == "widget" then
        NS.DiagnoseMouseFocus()
    elseif command == "on" or command == "off" then
        NS.SetOption("enabled", nil, command == "on")
    elseif command == "" then
        NS.ShowOptions()
    else
        NS.Print("/rsif | /rsif all | /rsif status | /rsif preview | /rsif debug | /rsif widget | /rsif on | /rsif off")
    end
end
