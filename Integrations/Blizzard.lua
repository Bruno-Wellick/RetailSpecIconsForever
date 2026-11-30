local _, NS = ...

-- Blizzard sources: Gethe/wow-ui-source, bebcb6bf309cf41b41bd74f8ca651e6a105b2676,
-- Forever 1.60.1.70938. Camelot/ClassTalents/Blizzard_ClassTalentsFrame.lua
-- Also audited unchanged in 71037, commit 734f065329cff4992835b01a84f210a297db91b6.
-- RefreshTreeHeaders/Setup; Camelot/SpellBook/Blizzard_SpellBookFrame.lua
-- CreateCategoryMixins; SharedTraitsDocumentation TraitGroupDisplayInfo.
-- These are branch labels. Neither individual talent nodes nor spell icons
-- are registered. Group and skill-line IDs come from the client data manifest.

local function Object(value)
    if not NS.IsPublic(value) then return nil end
    local kind = type(value)
    if kind ~= "table" and kind ~= "userdata" then return nil end
    return value
end

local function Method(object, name)
    return Object(object) and NS.IsPublic(object[name], "function")
end

local function TalentFrame()
    local frame = Object(_G.PlayerSpellsFrame)
    return frame and Object(frame.TalentsFrame)
end

local function SpellBookFrame()
    local frame = Object(_G.PlayerSpellsFrame)
    return frame and Object(frame.SpellBookFrame)
end

local function CanRedrawTalents(frame)
    if not Method(frame, "GetTalentTreeID") or not Method(frame, "GetConfigID") then return false end
    local treeID, configID = frame:GetTalentTreeID(), frame:GetConfigID()
    return NS.IsPublic(treeID, "number") and treeID > 0
        -- Negative configs are native, not missing: inspection=-1, starter=-2,
        -- linked/viewed build=-3 (TraitConstantsDocumentation.lua:352-354).
        -- The config never identifies a branch; the rendered group IDs do.
        and NS.IsPublic(configID, "number")
end

local function ApplyHeaders(handle, frame)
    NS.ForgetTextures(handle)
    if not CanRedrawTalents(frame) then return end
    local treeID = frame:GetTalentTreeID()
    local headers = Object(frame.treeHeaders)
    if not headers then return end
    -- There are exactly three branch headers in the audited build. Do not scan
    -- arbitrary descendants or expand discovery to talent-node textures.
    for i = 1, 3 do
        local header = Object(headers[i])
        local info = header and Object(header.displayInfo)
        local icon = header and Object(header.Icon)
        if info and icon and NS.IsPublic(info.groupID, "number")
            and NS.IsPublic(info.treeID, "number") and info.treeID == treeID then
            local entry = NS.FindByGroup(treeID, info.groupID)
            if entry and NS.IsPublic(info.skillLineID, "number")
                and info.skillLineID == entry.skillLineID then
                NS.Apply(handle, icon, {
                    sourceClient = "forever", classToken = entry.classToken,
                    kind = "traitGroup", treeID = treeID, id = entry.groupID,
                }, { token = "trait:" .. treeID .. ":" .. entry.groupID, crop = { 0, 1, 0, 1 } })
            end
        end
    end
end

NS.RegisterAdapter("blizzard-talents", {
    label = "Blizzard: ramas de talentos e inspección",
    addon = "Blizzard_PlayerSpells",
    version = "1.60.1 (70938, 71037)",
    probe = function()
        local frame = TalentFrame()
        if not Method(frame, "RefreshTreeHeaders") or not Method(frame, "GetTalentTreeID")
            or not Method(frame, "GetConfigID") then
            return false, "talent_headers_unavailable"
        end
        return true
    end,
    install = function(handle)
        assert(NS.PostHook(handle, TalentFrame(), "RefreshTreeHeaders", function(frame)
            ApplyHeaders(handle, frame)
        end))
    end,
    refresh = function()
        local frame = TalentFrame()
        if Object(frame) and NS.CanTouch(frame) and CanRedrawTalents(frame)
            and Method(frame, "RefreshTreeHeaders") then
            frame:RefreshTreeHeaders()
        end
    end,
})

local function ApplySpellBookTabs(handle, frame)
    NS.ForgetTextures(handle)
    if not Object(C_SpellBook) or not NS.IsPublic(C_SpellBook.GetSkillLineIndexByID, "function") then return end
    local categories = Object(frame.categoryMixins)
    local tabs = Object(frame.CategoryTabSystem)
    if not categories or not Method(tabs, "GetTabButton") then return end
    -- Match an actual native skill-line ID to the host's current index. The
    -- General, pet and transmog categories never acquire an identity here.
    for _, entry in ipairs(NS.Data.entries) do
        local skillIndex = C_SpellBook.GetSkillLineIndexByID(entry.skillLineID)
        if NS.IsPublic(skillIndex, "number") then
            -- Bounded discovery inside this documented category list only.
            -- Extra host categories cannot turn into specs without a native ID.
            for i = 1, 32 do
                local category = Object(categories[i])
                if category and NS.IsPublic(category.skillLineIndex, "number")
                    and category.skillLineIndex == skillIndex and Method(category, "GetTabID") then
                    local tabID = category:GetTabID()
                    if NS.IsPublic(tabID, "number") then
                        local tab = Object(tabs:GetTabButton(tabID))
                        local icon = tab and Object(tab.Icon)
                        if icon then
                            NS.Apply(handle, icon, {
                                sourceClient = "forever", classToken = entry.classToken,
                                kind = "skillLine", id = entry.skillLineID,
                            }, { token = "skill:" .. entry.classToken .. ":" .. entry.skillLineID,
                                crop = { 0, 1, 0, 1 } })
                        end
                    end
                end
            end
        end
    end
end

NS.RegisterAdapter("blizzard-spellbook", {
    label = "Blizzard: pestañas de ramas del libro",
    addon = "Blizzard_PlayerSpells",
    version = "1.60.1 (70938, 71037)",
    probe = function()
        local frame = SpellBookFrame()
        if not Method(frame, "CreateCategoryMixins") or not Method(frame, "MarkSpellDataDirty")
            or not Object(C_SpellBook) or not NS.IsPublic(C_SpellBook.GetSkillLineIndexByID, "function") then
            return false, "spellbook_categories_unavailable"
        end
        return true
    end,
    install = function(handle)
        assert(NS.PostHook(handle, SpellBookFrame(), "CreateCategoryMixins", function(frame)
            ApplySpellBookTabs(handle, frame)
        end))
    end,
    refresh = function()
        local frame = SpellBookFrame()
        if Object(frame) and NS.CanTouch(frame) and Method(frame, "MarkSpellDataDirty") then
            -- Blizzard redraws immediately when visible and defers otherwise.
            -- Its UpdateAllSpellData preserves selection and page state.
            frame:MarkSpellDataDirty()
        end
    end,
})
