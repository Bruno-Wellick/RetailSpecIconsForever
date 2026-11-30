-- Optional consumer: draw host state first; an absent API remains harmless.
-- The checked fixture belongs to this example. It is not specialization art.
local api, integration, binding, unsubscribe
local rendering = false
local desiredAttached = true
local index = 1
local ownerToken = 1
local fixture = "Interface\\AddOns\\RSIF_BGExample\\Media\\neutral-fixture.tga"
local rows = {
    {
        label = "WARRIOR / Arms / trait group 11650",
        identity = {sourceClient = "forever", classToken = "WARRIOR", kind = "traitGroup", treeID = 1117, id = 11650},
    },
    {
        label = "ROGUE / Combat / preserve original",
        identity = {sourceClient = "forever", classToken = "ROGUE", kind = "traitGroup", treeID = 1111, id = 11573},
    },
    {label = "Unknown specialization / host fallback"},
}

local frame = CreateFrame("Frame", "RSIFBGExampleFrame", UIParent, "BackdropTemplate")
frame:SetSize(520, 190)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
frame:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
frame:SetBackdropColor(0.06, 0.06, 0.08, 0.96)
frame:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)
frame:EnableMouse(true)
frame:SetMovable(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 18, -16)
title:SetText("RSIF BG Example — fixture")
local icon = frame:CreateTexture(nil, "ARTWORK")
icon:SetSize(48, 48)
icon:SetPoint("TOPLEFT", 18, -48)
local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
label:SetPoint("TOPLEFT", icon, "TOPRIGHT", 12, -2)
local richText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
richText:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -14)
local status = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
status:SetPoint("TOPLEFT", icon, "TOPRIGHT", 12, -24)

local function ReleaseBinding()
    if binding and api then
        local oldBinding = binding
        binding = nil
        local previous = rendering
        rendering = true
        api.Release(oldBinding, ownerToken)
        rendering = previous
    end
end

local function Render()
    if rendering then return end
    rendering = true
    ReleaseBinding()
    local row = rows[index]
    -- The host owns its current row, layout, identity and normal visual.
    icon:SetTexture(fixture)
    icon:SetTexCoord(0, 1, 0, 1)
    label:SetText(row.label)
    local prefix = "BG || |cffffd100"
    local suffix = "|r |Hitem:6948|h[Host link]|h"
    local markup = "|T" .. fixture .. ":18:18:1:-1|t"
    local reason = "API absent: host icon"
    if api and integration then
        binding, reason = api.Apply(integration, icon, row.identity, {token = ownerToken})
        if binding then
            local resolved = api.GetMarkup(row.identity, {width = 18, height = 18, offsetX = 1, offsetY = -1})
            if resolved then markup = resolved end
        end
        reason = reason or (binding and "Applied to host-owned texture" or "Host fallback")
    end
    -- Only this identified icon segment is replaced; prefix/suffix remain byte-for-byte.
    richText:SetText(prefix .. markup .. suffix)
    status:SetText(reason)
    rendering = false
end

local function NextRow()
    ReleaseBinding()
    ownerToken = ownerToken + 1 -- New public ownership token for the recycled row.
    index = index % #rows + 1
    Render()
end

local function Attach()
    desiredAttached = true
    if integration then return end
    local candidate = _G.RetailSpecIconsForeverAPI
    if type(candidate) ~= "table" or candidate.version ~= 1 then
        Render()
        return
    end
    api = candidate
    local reason
    integration, reason = api.RegisterIntegration("bg_example", {label = "BG executable example", refresh = Render})
    if integration then
        unsubscribe = api.Subscribe(Render)
    elseif reason then
        status:SetText(reason)
    end
    Render()
end

local function Detach()
    desiredAttached = false
    local oldHandle = integration
    integration = nil
    if unsubscribe then unsubscribe(); unsubscribe = nil end
    ReleaseBinding()
    if api and oldHandle then api.UnregisterIntegration(oldHandle) end
    api = nil
    Render()
end

local nextButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
nextButton:SetSize(150, 24)
nextButton:SetPoint("BOTTOMLEFT", 18, 14)
nextButton:SetText("Siguiente / Next")
nextButton:SetScript("OnClick", NextRow)
local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT")
frame:Hide()

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function() if desiredAttached and not integration then Attach() end end)
Attach()

SLASH_RSIFBGEXAMPLE1 = "/rsifbg"
SlashCmdList.RSIFBGEXAMPLE = function(command)
    command = (command or ""):lower()
    if command == "next" then NextRow()
    elseif command == "detach" then Detach()
    elseif command == "attach" then Attach()
    else frame:SetShown(not frame:IsShown()); Render() end
end

-- A small test surface, independent of other BG addons and other players.
_G.RSIF_BGExample = {
    Next = NextRow,
    Render = Render,
    Attach = Attach,
    Detach = Detach,
    GetState = function() return icon, ownerToken, binding, index, integration end,
}
