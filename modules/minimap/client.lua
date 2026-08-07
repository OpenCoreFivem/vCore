local settings = Config.Minimap

local function applyAnchor(component, anchor)
    SetMinimapComponentPosition(component, anchor.align, anchor.valign, anchor.x + 0.0, anchor.y + 0.0, anchor.w + 0.0, anchor.h + 0.0)
end

local function applyAnchors()
    applyAnchor('minimap', settings.anchors.minimap)
    applyAnchor('minimap_mask', settings.anchors.mask)
    applyAnchor('minimap_blur', settings.anchors.blur)
end

local function setupMinimap()
    if settings.shape == 'square' then
        RequestStreamedTextureDict(settings.maskDict, false)
        while not HasStreamedTextureDictLoaded(settings.maskDict) do Wait(0) end

        SetMinimapClipType(0)
        AddReplaceTexture('platform:/textures/graphics', 'radarmasksm', settings.maskDict, settings.maskTexture)
        AddReplaceTexture('platform:/textures/graphics', 'radarmask1g', settings.maskDict, settings.maskTexture)

        applyAnchors()

        SetRadarBigmapEnabled(true, false)
        Wait(0)
        SetRadarBigmapEnabled(false, false)
    end

    if settings.hideNorthBlip then
        SetBlipAlpha(GetNorthRadarBlip(), 0)
    end

    DisplayRadar(true)
end

vCore.registerModule('minimap', {
    onStart = function()
        CreateThread(function()
            while not NetworkIsSessionStarted() do Wait(200) end
            setupMinimap()
        end)
    end
})

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    setupMinimap()
end)

exports('setupMinimap', setupMinimap)

exports('refreshMinimapAnchors', function()
    applyAnchors()
end)
