local _, NS = ...

local function finite(value)
    return NS.IsPublic(value, "number") and value == value and value ~= math.huge and value ~= -math.huge
end

local function coordinates(values)
    if not NS.IsPublic(values, "table") then return nil end
    local count = #values
    if count ~= 4 and count ~= 8 then return nil end
    for i = 1, count do if not finite(values[i]) then return nil end end
    if count == 8 then return NS.Copy(values) end
    return {values[1], values[3], values[1], values[4], values[2], values[3], values[2], values[4]}
end

local function compose(uv, crop)
    if not NS.IsPublic(crop) then return nil end
    crop = crop or {0, 1, 0, 1}
    if not NS.IsPublic(crop, "table") or #crop ~= 4 then return nil end
    for i = 1, 4 do
        if not finite(crop[i]) or crop[i] < 0 or crop[i] > 1 then return nil end
    end
    local function point(x, y)
        return uv[1] * (1-x) * (1-y) + uv[3] * (1-x) * y + uv[5] * x * (1-y) + uv[7] * x * y,
            uv[2] * (1-x) * (1-y) + uv[4] * (1-x) * y + uv[6] * x * (1-y) + uv[8] * x * y
    end
    local ax, ay = point(crop[1], crop[3])
    local bx, by = point(crop[1], crop[4])
    local cx, cy = point(crop[2], crop[3])
    local dx, dy = point(crop[2], crop[4])
    return {ax, ay, bx, by, cx, cy, dx, dy}
end

-- Private renderer. Public consumers go through Apply and the verified resolver.
function NS.ApplyDescriptor(texture, descriptor, crop)
    local allowed, reason = NS.CanTouch(texture)
    if not allowed then return nil, reason end
    if type(texture.SetTexCoord) ~= "function" then return nil, "unsupported-widget" end
    local uv, asset
    if descriptor.kind == "texture" then
        asset = descriptor.fileDataID or descriptor.path
        if not NS.IsPublic(asset) or (type(asset) ~= "number" and type(asset) ~= "string") then return nil, "invalid-resource" end
        if type(texture.SetTexture) ~= "function" then return nil, "unsupported-widget" end
        uv = coordinates(descriptor.uv or {0, 1, 0, 1})
    elseif descriptor.kind == "atlas" then
        asset = descriptor.atlas
        if not NS.IsPublic(asset, "string") or not C_Texture or not C_Texture.GetAtlasExists
            or not C_Texture.GetAtlasExists(asset) or not texture.SetAtlas then return nil, "unavailable-atlas" end
        local info = C_Texture.GetAtlasInfo(asset)
        if not NS.IsPublic(info, "table") then return nil, "unavailable-atlas" end
        uv = coordinates({info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord})
        if descriptor.uv then
            -- Optional UV is normalized within this atlas cell, never the sheet.
            if #descriptor.uv ~= 4 then return nil, "unsupported-atlas-uv" end
            uv = uv and compose(uv, descriptor.uv)
        end
    else
        return nil, "unsupported-resource-kind"
    end
    if not uv then return nil, "invalid-uv" end
    uv = compose(uv, crop)
    if not uv then return nil, "invalid-crop" end
    if descriptor.kind == "atlas" then
        texture:SetAtlas(asset, false)
    else
        local loaded = texture:SetTexture(asset)
        if not NS.IsPublic(loaded) or loaded == false then return nil, "texture-load-failed" end
    end
    texture:SetTexCoord(unpack(uv))
    return {kind = descriptor.kind, asset = asset, uv = uv}
end

function NS.MarkupDescriptor(descriptor, layout)
    if not NS.IsPublic(layout, "table") then return nil, "explicit-dimensions-required" end
    for _, key in ipairs({"width", "height", "offsetX", "offsetY"}) do
        local value = layout[key]
        if not NS.IsPublic(value) then return nil, "restricted-dimensions" end
        if key == "offsetX" or key == "offsetY" then
            if value == nil then value = 0 end
        end
        if not finite(value) or value % 1 ~= 0 then return nil, "invalid-dimensions" end
        if (key == "width" or key == "height") and (value < 1 or value > 512) then return nil, "invalid-dimensions" end
        if (key == "offsetX" or key == "offsetY") and math.abs(value) > 512 then return nil, "invalid-dimensions" end
    end
    if descriptor.kind == "atlas" then
        if descriptor.uv then return nil, "unsupported-markup-crop" end
        if not CreateAtlasMarkup or not C_Texture.GetAtlasExists(descriptor.atlas) then return nil, "unavailable-atlas" end
        return CreateAtlasMarkup(descriptor.atlas, layout.width, layout.height, layout.offsetX or 0, layout.offsetY or 0)
    end
    if not CreateTextureMarkup then return nil, "markup-unavailable" end
    local uv = descriptor.uv or {0, 1, 0, 1}
    if #uv ~= 4 then return nil, "unsupported-markup-crop" end
    return CreateTextureMarkup(descriptor.fileDataID or descriptor.path, descriptor.width, descriptor.height,
        layout.width, layout.height, uv[1], uv[2], uv[3], uv[4], layout.offsetX or 0, layout.offsetY or 0)
end

function NS.GetMarkup(identity, layout)
    local resolution = NS.Resolve(identity)
    if resolution.decision ~= "replace" then return nil, resolution.reason end
    return NS.MarkupDescriptor(resolution.icon, layout)
end
