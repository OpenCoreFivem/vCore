vCore.db = {}

local function available()
    return GetResourceState('oxmysql') == 'started'
end

vCore.db.available = available

function vCore.db.query(query, params)
    return MySQL.query.await(query, params)
end

function vCore.db.single(query, params)
    return MySQL.single.await(query, params)
end

function vCore.db.scalar(query, params)
    return MySQL.scalar.await(query, params)
end

function vCore.db.insert(query, params)
    return MySQL.insert.await(query, params)
end

function vCore.db.update(query, params)
    return MySQL.update.await(query, params)
end

function vCore.db.prepare(query, params)
    return MySQL.prepare.await(query, params)
end

local function splitStatements(sql)
    local statements = {}
    for statement in sql:gmatch('[^;]+') do
        local trimmed = statement:gsub('^%s+', ''):gsub('%s+$', '')
        if trimmed ~= '' then
            statements[#statements + 1] = trimmed
        end
    end
    return statements
end

function vCore.db.ensureSchema()
    if not available() then
        vCore.utils.log('warning', 'oxmysql not started, skipping schema migration')
        return false
    end

    local sql = LoadResourceFile(GetCurrentResourceName(), 'sql/vcore.sql')
    if not sql then
        vCore.utils.log('warning', 'sql/vcore.sql missing, skipping schema migration')
        return false
    end

    local statements = splitStatements(sql)
    for i = 1, #statements do
        MySQL.query.await(statements[i])
    end

    vCore.utils.log('info', ('database schema ensured, %d statements'):format(#statements))
    return true
end

exports('db', function()
    return vCore.db
end)
