Config = Config or {}

Config.Minimap = {
    shape = 'square',
    maskDict = 'squaremap',
    maskTexture = 'radarmasksm',
    hideNorthBlip = true,

    anchors = {
        minimap = { align = 'L', valign = 'B', x = 0.0,   y = -0.047, w = 0.1638, h = 0.183 },
        mask    = { align = 'L', valign = 'B', x = 0.0,   y = 0.0,    w = 0.128,  h = 0.20  },
        blur    = { align = 'L', valign = 'B', x = 0.0,   y = 0.015,  w = 0.262,  h = 0.300 }
    }
}
