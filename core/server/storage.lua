vCore.storage = {}

local provider = Config.Storage.provider
local tableName = Config.Storage.databaseTable

local function kvpKey(namespace, key)
    return ('%s:%s'):format(namespace, key)
end

local function getKvp(namespace, key)
    local raw = GetResourceKvpString(kvpKey(namespace, key))
    if not raw then return nil end
    return json.decode(raw)
end

local function setKvp(namespace, key, value)
    SetResourceKvp(kvpKey(namespace, key), json.encode(value))
end

local function deleteKvp(namespace, key)
    DeleteResourceKvp(kvpKey(namespace, key))
end

local function getDatabase(namespace, key)
    local row = MySQL.single.await(
        ('SELECT data FROM %s WHERE namespace = ? AND id = ?'):format(tableName),
        { namespace, key }
    )
    if not row then return nil end
    return json.decode(row.data)
end

local function setDatabase(namespace, key, value)
    MySQL.prepare.await(
        ('INSERT INTO %s (namespace, id, data) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data)'):format(tableName),
        { namespace, key, json.encode(value) }
    )
end

local function deleteDatabase(namespace, key)
    MySQL.prepare.await(
        ('DELETE FROM %s WHERE namespace = ? AND id = ?'):format(tableName),
        { namespace, key }
    )
end

function vCore.storage.get(namespace, key)
    if provider == 'database' then
        return getDatabase(namespace, key)
    end
    return getKvp(namespace, key)
end

function vCore.storage.set(namespace, key, value)
    if provider == 'database' then
        return setDatabase(namespace, key, value)
    end
    return setKvp(namespace, key, value)
end

function vCore.storage.delete(namespace, key)
    if provider == 'database' then
        return deleteDatabase(namespace, key)
    end
    return deleteKvp(namespace, key)
end

exports('storageGet', function(namespace, key)
    return vCore.storage.get(namespace, key)
end)

exports('storageSet', function(namespace, key, value)
    return vCore.storage.set(namespace, key, value)
end)

exports('storageDelete', function(namespace, key)
    return vCore.storage.delete(namespace, key)
end)
