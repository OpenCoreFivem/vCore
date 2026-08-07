local function getLicense(source)
    return GetPlayerIdentifierByType(source, 'license')
end

local function loadSettings(license)
    if not vCore.db.available() then return nil end
    local row = vCore.db.single('SELECT settings FROM vcore_hud_settings WHERE license = ?', { license })
    if row and row.settings then
        return json.decode(row.settings)
    end
    return nil
end

local function saveSettings(license, data)
    if not vCore.db.available() then return end
    vCore.db.prepare(
        'INSERT INTO vcore_hud_settings (license, settings) VALUES (?, ?) ON DUPLICATE KEY UPDATE settings = VALUES(settings)',
        { license, json.encode(data) }
    )
end

vCore.registerModule('hud', {})

lib.callback.register('vcore:hud:load', function(source)
    local license = getLicense(source)
    if not license then return nil end
    return loadSettings(license)
end)

RegisterNetEvent('vcore:hud:save', function(data)
    local license = getLicense(source)
    if license and type(data) == 'table' then
        saveSettings(license, data)
    end
end)

exports('getPlayerHudSettings', function(source)
    local license = getLicense(source)
    return license and loadSettings(license) or nil
end)
