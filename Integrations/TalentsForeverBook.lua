local _, NS = ...

-- Source audits through TalentsForeverBook 0.38.34.20261129 confirm the same
-- public render methods and nine-class/27-branch data contract. TreeHot (764)
-- returns the branch panel's button; PanelHeader (1074-1103) creates .icon;
-- RebuildTrees (3866) recreates it. Compatibility checks these actual inputs,
-- not the host's version text. See docs/evidence/ui-patch-71139.json.
-- No source is copied, host data changed, or private upvalue inspected.

local rendered = setmetatable({}, { __mode = "k" })
local expectedClasses = {}
for _, entry in ipairs(NS.Data.entries) do
    local class = expectedClasses[entry.classToken] or { treeID = entry.treeID, branches = {} }
    expectedClasses[entry.classToken] = class
    class.branches[entry.orderIndex + 1] = entry
end

local function Object(value)
    if not NS.IsPublic(value) then return nil end
    local kind = type(value)
    if kind ~= "table" and kind ~= "userdata" then return nil end
    return value
end

local function Host()
    local host = Object(_G.TalentsForeverBook)
    return host, host and Object(host.UI)
end

local function BranchName(tree)
    if not NS.IsPublic(tree.name, "string") or not NS.IsPublic(tree.en) then return nil end
    if tree.en ~= nil then
        if NS.IsPublic(tree.en, "string") then return tree.en end
        return nil
    end
    return tree.name
end

local function ValidateModel(host)
    local data = host and host.D
    if not NS.IsPublic(data, "table") or not NS.IsPublic(data.classes, "table") then return false end
    local count = 0
    for classToken in pairs(data.classes) do
        count = count + 1
        if count > 9 or not NS.IsPublic(classToken, "string") or not expectedClasses[classToken] then return false end
    end
    if count ~= 9 then return false end
    for classToken, expected in pairs(expectedClasses) do
        local class = data.classes[classToken]
        if not NS.IsPublic(class, "table") or not NS.IsPublic(class.tree, "number")
            or class.tree ~= expected.treeID or not NS.IsPublic(class.trees, "table") then return false end
        local trees = class.trees
        if not NS.IsPublic(trees[4]) or trees[4] ~= nil then return false end
        for i = 1, 3 do
            local tree = trees[i]
            if not NS.IsPublic(tree, "table") or BranchName(tree) ~= expected.branches[i].labelEn then return false end
        end
    end
    return true
end

local function ApplyHeaders(handle)
    local host, ui = Host()
    if not ValidateModel(host) then
        NS.ForgetTextures(handle)
        if NS.Note then NS.Note(handle.id, "planner_model_changed") end
        rendered = setmetatable({}, { __mode = "k" })
        return
    end
    local plan = host and Object(host.plan)
    local data = host and Object(host.D)
    local classes = data and Object(data.classes)
    local classToken = plan and plan.cls
    if not ui or not classes or not NS.IsPublic(classToken, "string") then
        NS.ForgetTextures(handle)
        rendered = setmetatable({}, { __mode = "k" })
        return
    end
    local class = Object(classes[classToken])
    local trees = class and Object(class.trees)
    if not trees or not NS.IsPublic(class.tree, "number") then
        NS.ForgetTextures(handle)
        rendered = setmetatable({}, { __mode = "k" })
        return
    end
    local candidates = {}
    for i = 1, 3 do
        local tree = Object(trees[i])
        local hot = Object(ui.TreeHot(i))
        if tree and hot and NS.IsPublic(hot.GetParent, "function") then
            local panel = Object(hot:GetParent())
            local icon = panel and Object(panel.icon)
            -- Class + source tree + a verified branch label in the audited
            -- host is context. The image never identifies arbitrary widgets.
            local name = BranchName(tree)
            if icon and NS.IsPublic(name, "string") then
                for _, entry in ipairs(NS.Data.entries) do
                    if entry.classToken == classToken and entry.treeID == class.tree
                        and entry.orderIndex == i - 1 and entry.labelEn == name then
                        local token = "planner:" .. classToken .. ":" .. entry.nativeKey
                        candidates[#candidates + 1] = { icon = icon, entry = entry, token = token }
                        break
                    end
                end
            end
        end
    end
    -- Refresh redraws individual talents, not header art. Only a real rebuild
    -- or changed context invalidates bindings; talent-only updates must not
    -- fight another author or abandon ownership of art still applied by us.
    local changed = #candidates ~= 3
    for _, candidate in ipairs(candidates) do
        if rendered[candidate.icon] ~= candidate.token then changed = true end
    end
    if not changed then return end
    NS.ForgetTextures(handle)
    rendered = setmetatable({}, { __mode = "k" })
    for _, candidate in ipairs(candidates) do
        NS.Apply(handle, candidate.icon, {
            sourceClient = "forever", classToken = classToken,
            kind = "nativeKey", id = candidate.entry.nativeKey,
        }, { token = candidate.token, crop = { 0.07, 0.93, 0.07, 0.93 } })
        rendered[candidate.icon] = candidate.token
    end
end

NS.RegisterAdapter("talentsforeverbook", {
    label = "TalentsForeverBook: cabeceras de ramas",
    addon = "TalentsForeverBook",
    version = "identity-and-render-contract",
    compatibility = "contract",
    probe = function()
        local host, ui = Host()
        if not host then return false, "host_absent" end
        if not ui or not NS.IsPublic(ui.TreeHot, "function")
            or not NS.IsPublic(ui.Refresh, "function") or not NS.IsPublic(ui.Show, "function")
            or not NS.IsPublic(ui.RebuildTrees, "function") then
            return false, "planner_headers_unavailable"
        end
        if not ValidateModel(host) then return false, "planner_model_changed" end
        return true
    end,
    install = function(handle)
        local _, ui = Host()
        local callback = function() ApplyHeaders(handle) end
        -- Refresh also follows the host's private BuildTrees on class changes;
        -- Show covers first creation, RebuildTrees covers locale/style changes.
        assert(NS.PostHook(handle, ui, "Refresh", callback))
        assert(NS.PostHook(handle, ui, "Show", callback))
        assert(NS.PostHook(handle, ui, "RebuildTrees", callback))
    end,
    refresh = function()
        rendered = setmetatable({}, { __mode = "k" })
        local _, ui = Host()
        if ui and NS.IsPublic(ui.RebuildTrees, "function") then
            -- Refresh alone changes talent tiles but never redraws the branch
            -- art. Recreate headers from the current plan, not a saved player.
            ui.RebuildTrees()
        end
    end,
})
