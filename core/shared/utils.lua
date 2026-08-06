vCore.utils = {}

function vCore.utils.log(level, ...)
    if level == 'debug' and not Config.Debug then return end
    local prefix = ('[%s] [%s]'):format(Config.Framework.name, level)
    print(prefix, ...)
end

function vCore.utils.tableContains(list, value)
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end
    return false
end

function vCore.utils.mergeGroups(target, source)
    for i = 1, #source do
        if not vCore.utils.tableContains(target, source[i]) then
            target[#target + 1] = source[i]
        end
    end
    return target
end

function vCore.utils.deepCopy(value)
    if type(value) ~= 'table' then
        return value
    end
    local copy = {}
    for k, v in pairs(value) do
        copy[k] = vCore.utils.deepCopy(v)
    end
    return copy
end

exports('log', function(level, ...)
    vCore.utils.log(level, ...)
end)
