local _, NS = ...
local L = NS.L
local window, pages, tabs
local controls, comparisons, integrationControls = {}, {}, {}
local refreshing = false

local function Public(value, expectedType)
    return NS.IsPublic(value, expectedType)
end

local function SafeText(value)
    if Public(value, "string") then return value end
    if Public(value, "number") then return tostring(value) end
    return L("unknown")
end

local function Output(message)
    local text = "|cff70cfffRSIF|r " .. message
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage(text)
    elseif print then
        print(text)
    end
end

local function ChangeOption(kind, key, value)
    local ok, reason = NS.SetOption(kind, key, value)
    if not ok then
        Output(L(reason or "unknown"))
        NS.RefreshUI()
    end
end

local function Label(parent, text, x, y, width, font)
    local label = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    label:SetPoint("TOPLEFT", x, y)
    label:SetWidth(width)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(true)
    label:SetText(text)
    return label
end

local function Button(parent, text, x, y, width, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, 26)
    button:SetPoint("TOPLEFT", x, y)
    button:SetText(text)
    button:SetScript("OnClick", onClick)
    return button
end

local function Check(parent, text, x, y, width, onClick)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetSize(26, 26)
    check:SetPoint("TOPLEFT", x, y)
    -- Own font region: template-generated global names are not required.
    check.label = Label(parent, text, x + 30, y - 6, width - 30)
    check:SetScript("OnClick", function(self)
        if not refreshing then onClick(self:GetChecked() and true or false) end
    end)
    return check
end

local function Entries()
    return NS.Data and NS.Data.entries or {}
end

local function BranchLabel(row)
    local names = LOCALIZED_CLASS_NAMES_MALE
    local class = names and names[row.classToken] or row.classToken
    local name = NS.isSpanish and row.labelEs or row.labelEn
    return SafeText(class) .. " · " .. SafeText(name)
end

local function Reason(reason)
    if not Public(reason, "string") then return L("unknown") end
    return L(reason)
end

local function IntegrationLabel(integration)
    local key = "integration-" .. SafeText(integration.id)
    local localized = L(key)
    if localized ~= key then return localized end
    return SafeText(integration.label or integration.id)
end

local function CapabilitiesText(status)
    local capabilities = status.client and status.client.capabilities or {}
    local values = {}
    for key, value in pairs(capabilities) do
        if Public(key, "string") and Public(value, "boolean") then
            values[#values + 1] = key .. "=" .. L(value and "yes" or "no")
        end
    end
    table.sort(values)
    return L("capabilities") .. ": " .. table.concat(values, ", ")
end

local function Resolve(row)
    local resolution = NS.Resolve(NS.MakeIdentity(row))
    if type(resolution) == "table" then return resolution end
    return { decision = "keep", reason = "unknown" }
end

local function GetStatus()
    local status = NS.GetStatus()
    return type(status) == "table" and status or { client = NS.Client, integrations = {} }
end

local function ClientText(client)
    client = client or NS.Client or {}
    return L("client") .. ": " .. SafeText(client.version) .. " / " .. SafeText(client.build)
        .. " / Interface " .. SafeText(client.interface) .. "\n"
        .. L(client.supported and (client.audited and "auditedClient" or "contractClient") or "unsupported")
end

local function ScrollPage(parent)
    local page = CreateFrame("Frame", nil, parent)
    page:SetPoint("TOPLEFT", 16, -87)
    page:SetPoint("BOTTOMRIGHT", -40, 16)
    local scroll = CreateFrame("ScrollFrame", nil, page, "UIPanelScrollFrameTemplate")
    scroll:SetAllPoints(page)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(804, 1)
    scroll:SetScrollChild(content)
    page.content, page.scroll = content, scroll
    page:Hide()
    return page
end

local function SetMode(mode)
    for id, page in pairs(pages) do
        page:SetShown(id == mode)
        if id == mode then tabs[id]:Disable() else tabs[id]:Enable() end
    end
    window.mode = mode
    NS.RefreshUI()
end

local function BuildOptions()
    local parent = pages.options.content
    Label(parent, L("optionsHelp"), 0, 0, 790)
    controls.enabled = Check(parent, L("enabled"), 0, -48, 790, function(value)
        ChangeOption("enabled", nil, value)
    end)
    controls.debug = Check(parent, L("debug"), 0, -80, 790, function(value)
        ChangeOption("debug", nil, value)
    end)
    Label(parent, L("preserveTitle"), 0, -126, 580, "GameFontNormalLarge")
    controls.applyAll = Button(parent, L("applyAll"), 600, -122, 190, function()
        local ok, reason = NS.ApplyAllRetail()
        if not ok then
            Output(L(reason or "unknown"))
            NS.RefreshUI()
        end
    end)
    Label(parent, L("preserveHelp"), 0, -158, 790)
    controls.rows = {}
    local y = -205
    for _, row in ipairs(Entries()) do
        local entry = row
        local key = entry.classToken .. ":" .. entry.nativeKey
        local check = Check(parent, BranchLabel(entry), 0, y, 380, function(value)
            ChangeOption("preserve", key, not value)
        end)
        local reason = Label(parent, "", 385, y - 6, 405, "GameFontHighlightSmall")
        controls.rows[#controls.rows + 1] = { entry = entry, check = check, reason = reason, key = key }
        y = y - 50
    end
    parent:SetHeight(-y + 20)
end

local function PreviewImage(parent, x, y)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(110, 82)
    holder:SetPoint("TOPLEFT", x, y)
    local texture = holder:CreateTexture(nil, "ARTWORK")
    texture:SetSize(64, 64)
    texture:SetPoint("TOP", 0, 0)
    local missing = Label(holder, "", 0, -15, 110, "GameFontHighlightSmall")
    missing:SetJustifyH("CENTER")
    return { texture = texture, missing = missing }
end

local function SetPreview(image, descriptor, missingText)
    local texture = image.texture
    if descriptor and descriptor.kind == "texture" and (descriptor.fileDataID or descriptor.path) then
        texture:SetTexture(descriptor.fileDataID or descriptor.path)
        texture:SetTexCoord(unpack(descriptor.uv or { 0, 1, 0, 1 }))
        texture:Show()
        image.missing:Hide()
    elseif descriptor and descriptor.kind == "atlas" and descriptor.atlas and texture.SetAtlas then
        texture:SetAtlas(descriptor.atlas, false)
        if descriptor.uv then texture:SetTexCoord(unpack(descriptor.uv)) end
        texture:Show()
        image.missing:Hide()
    else
        texture:Hide()
        image.missing:SetText(missingText or L("unverified"))
        image.missing:Show()
    end
end

local function Original(row)
    if row.originalFileDataID then
        return NS.ResourceDescriptor(row.originalFileDataID)
    end
end

local function BuildPreview()
    local parent = pages.preview.content
    Label(parent, L("previewHelp"), 0, 0, 790)
    Label(parent, L("original"), 410, -48, 110, "GameFontNormal")
    Label(parent, L("retail"), 540, -48, 110, "GameFontNormal")
    Label(parent, L("result"), 670, -48, 110, "GameFontNormal")
    local y = -80
    for _, row in ipairs(Entries()) do
        local entry = { row = row }
        Label(parent, BranchLabel(row), 0, y - 3, 400, "GameFontNormal")
        entry.reason = Label(parent, "", 0, y - 28, 400, "GameFontHighlightSmall")
        entry.source = Label(parent, L("source") .. ": " .. SafeText(row.originalFileDataID)
            .. " · " .. L("target") .. ": " .. (row.retailFileDataID and SafeText(row.retailFileDataID) or L("noEquivalent")), 0, y - 79, 400, "GameFontDisableSmall")
        entry.original = PreviewImage(parent, 410, y)
        entry.retail = PreviewImage(parent, 540, y)
        entry.result = PreviewImage(parent, 670, y)
        comparisons[#comparisons + 1] = entry
        y = y - 115
    end
    parent:SetHeight(-y + 20)
end

local function BuildStatus()
    local parent = pages.compatibility.content
    controls.client = Label(parent, "", 0, 0, 790, "GameFontNormal")
    controls.mapping = Label(parent, "", 0, -48, 790)
    Label(parent, L("integrationHelp"), 0, -77, 790)
    Label(parent, L("statusHelp"), 0, -128, 790, "GameFontHighlightSmall")
    Label(parent, L("diagnoseHelp"), 0, -172, 790, "GameFontHighlightSmall")
    controls.noIntegrations = Label(parent, L("noIntegrations"), 0, -230, 790)
    controls.statusDetails = Label(parent, "", 0, -270, 790, "GameFontHighlightSmall")
    parent:SetHeight(300)
end

local function EnsureWindow()
    if window then return end
    window = CreateFrame("Frame", "RetailSpecIconsForeverOptions", UIParent)
    window:SetSize(900, 660)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    local bg = window:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.04, 0.05, 0.07, 0.98)
    Label(window, "RetailSpecIconsForever " .. SafeText(NS.VERSION), 16, -15, 810, "GameFontNormalLarge")
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -3, -3)
    close:SetScript("OnClick", function() window:Hide() end)
    pages, tabs = {}, {}
    local names = { "options", "preview", "compatibility" }
    for index, mode in ipairs(names) do
        local pageMode = mode
        pages[mode] = ScrollPage(window)
        tabs[mode] = Button(window, L(mode), 16 + (index - 1) * 170, -48, 160, function()
            SetMode(pageMode)
        end)
    end
    BuildOptions()
    BuildPreview()
    BuildStatus()
    if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = "RetailSpecIconsForeverOptions" end
    window:Hide()
end

function NS.RefreshUI()
    if not window or not window:IsShown() then return end
    refreshing = true
    local config = NS.Config or {}
    controls.enabled:SetChecked(config.enabled and true or false)
    controls.debug:SetChecked(config.debug and true or false)
    if NS.ConfigReadOnly then controls.applyAll:Disable() else controls.applyAll:Enable() end
    for _, entry in ipairs(controls.rows) do
        local fixed = entry.entry.decision ~= "replace"
        entry.check:SetChecked(not fixed and not (config.preserve and config.preserve[entry.key]))
        if fixed then entry.check:Disable() else entry.check:Enable() end
        local resolution = Resolve(entry.entry)
        entry.reason:SetText(L(resolution.decision == "replace" and "replace" or "keep") .. ": " .. Reason(resolution.reason))
    end
    for _, entry in ipairs(comparisons) do
        local row = entry.row
        local resolution = Resolve(row)
        SetPreview(entry.original, Original(row))
        local retail = row.retailFileDataID and NS.ResourceDescriptor(row.retailFileDataID)
        SetPreview(entry.retail, retail, row.retailSpecID and L("unverified") or L("noEquivalent"))
        SetPreview(entry.result, resolution.decision == "replace" and resolution.icon or Original(row))
        entry.reason:SetText(L(resolution.decision == "replace" and "replace" or "keep") .. ": " .. Reason(resolution.reason))
    end
    local status = GetStatus()
    controls.client:SetText(ClientText(status.client))
    controls.mapping:SetText(L("mapping") .. ": " .. SafeText(status.mappingVersion))
    local integrations = status.integrations or {}
    controls.noIntegrations:SetShown(#integrations == 0)
    for _, entry in ipairs(integrationControls) do
        entry.check:Hide(); entry.check.label:Hide(); entry.reason:Hide()
    end
    local y = -230
    for index, integration in ipairs(integrations) do
        local control = integrationControls[index]
        if not control then
            control = {}
            control.check = Check(pages.compatibility.content, "", 0, y, 385, function(value)
                if control.id then ChangeOption("integration", control.id, value) end
            end)
            control.reason = Label(pages.compatibility.content, "", 390, y - 6, 400, "GameFontHighlightSmall")
            integrationControls[index] = control
        end
        control.id = integration.id
        control.check.label:SetText(IntegrationLabel(integration))
        local unsupported = integration.state == "not-covered" or integration.state == "absent"
        control.check:SetChecked(not unsupported and not (config.integrations and config.integrations[integration.id] == false))
        if unsupported then control.check:Disable() else control.check:Enable() end
        local reason = Reason(integration.state) .. ": " .. Reason(integration.reason)
        if Public(integration.incident, "string") then reason = reason .. "\n" .. Reason(integration.incident) end
        if Public(integration.version, "string") then reason = reason .. " · " .. integration.version end
        control.reason:SetText(reason)
        control.check:Show(); control.check.label:Show(); control.reason:Show()
        y = y - 65
    end
    if #integrations == 0 then y = y - 40 end
    local details = { CapabilitiesText(status), L("provenance") }
    if type(status.incidents) == "table" then
        for key, reason in pairs(status.incidents) do
            if Public(key, "string") and Public(reason, "string") then
                details[#details + 1] = L("incidents") .. ": " .. key .. " · " .. Reason(reason)
            end
        end
    end
    controls.statusDetails:ClearAllPoints()
    controls.statusDetails:SetPoint("TOPLEFT", 0, y - 10)
    controls.statusDetails:SetText(table.concat(details, "\n\n"))
    pages.compatibility.content:SetHeight(math.max(300, -y + #details * 45 + 30))
    refreshing = false
end

local function Show(mode)
    EnsureWindow()
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    if Public(width, "number") and Public(height, "number") and width > 0 and height > 0 then
        window:SetScale(math.min(1, (width - 30) / 900, (height - 30) / 660))
    end
    window:Show()
    SetMode(mode)
end

function NS.ShowOptions() Show("options") end
function NS.ShowPreview() Show("preview") end

function NS.PrintStatus()
    local status = GetStatus()
    Output(ClientText(status.client):gsub("\n", " · "))
    Output(L("mapping") .. ": " .. SafeText(status.mappingVersion) .. " · "
        .. L("debug") .. ": " .. L(status.debug and "yes" or "no"))
    for _, integration in ipairs(status.integrations or {}) do
        Output(IntegrationLabel(integration) .. " — " .. Reason(integration.state) .. ": " .. Reason(integration.reason))
        if Public(integration.incident, "string") then Output(L("incidents") .. ": " .. Reason(integration.incident)) end
    end
    Output(CapabilitiesText(status))
    Output(L("provenance"))
    if type(status.incidents) == "table" then
        for key, reason in pairs(status.incidents) do
            if Public(key, "string") and Public(reason, "string") then
                Output(L("incidents") .. ": " .. key .. " · " .. Reason(reason))
            end
        end
    end
end

-- Read-only, bounded diagnosis of the current mouse target. No unit or identity data is read.
local function Read(object, method)
    if not NS.IsObject(object) then return nil end
    local permissionOK, permitted = pcall(NS.CanTouch, object)
    if not permissionOK or not permitted then return nil end
    local ok, value = pcall(function()
        local getter = object[method]
        if not Public(getter, "function") then return nil end
        return getter(object)
    end)
    if ok and Public(value) then return value end
end

local function TextureDiagnosis(texture, index)
    local permissionOK, permitted, reason = pcall(NS.CanTouch, texture)
    if not permissionOK or not permitted then
        Output("#" .. index .. " " .. Reason(reason or "restricted-widget"))
        return
    end
    local resource = Read(texture, "GetTexture")
    local atlas = Read(texture, "GetAtlas")
    local description = "#" .. index .. " " .. L("texture") .. ": " .. SafeText(resource)
    if Public(atlas, "string") and atlas ~= "" then description = description .. " · " .. L("atlas") .. ": " .. atlas end
    Output(description)
    local ok, coords = pcall(function()
        local getter = texture.GetTexCoord
        if not Public(getter, "function") then return {} end
        return { getter(texture) }
    end)
    if ok then
        local values = {}
        for coordIndex = 1, math.min(#coords, 8) do
            if not Public(coords[coordIndex], "number") then return end
            values[#values + 1] = string.format("%.4f", coords[coordIndex])
        end
        if #values > 0 then Output("  " .. L("uv") .. ": " .. table.concat(values, ", ")) end
    end
end

function NS.DiagnoseMouseFocus()
    if not Public(GetMouseFoci, "function") then Output(L("mouseUnavailable")); return end
    local ok, foci = pcall(GetMouseFoci)
    if not ok or not Public(foci, "table") then Output(L("noFocus")); return end
    local focus = foci[1]
    if not NS.IsObject(focus) then Output(L("noFocus")); return end
    local permissionOK, permitted, reason = pcall(NS.CanTouch, focus)
    if not permissionOK or not permitted then Output(Reason(reason or "restricted-widget")); return end
    local name = Read(focus, "GetName")
    local objectType = Read(focus, "GetObjectType")
    Output(L("widget") .. ": " .. SafeText(name) .. " · " .. L("objectType") .. ": " .. SafeText(objectType))
    local protected = Read(focus, "IsProtected")
    if Public(protected, "boolean") then Output(L("protected") .. ": " .. L(protected and "yes" or "no")) end
    local count = 0
    if objectType == "Texture" then
        TextureDiagnosis(focus, 1); count = 1
    else
        local regionsOK, regions = pcall(function()
            if not Public(focus.GetRegions, "function") then return {} end
            return { focus:GetRegions() }
        end)
        if regionsOK and Public(regions, "table") then
            for index = 1, math.min(#regions, 6) do
                local region = regions[index]
                local kind = Read(region, "GetObjectType")
                if Public(kind, "string") and kind == "Texture" then
                    count = count + 1
                    TextureDiagnosis(region, count)
                end
            end
        end
    end
    if count == 0 then Output(L("noTextures")) end
    Output(L("inspectHelp"))
end
