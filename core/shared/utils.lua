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

function vCore.utils.printBanner()
    local art = [[

^5    ██╗   ██╗ ██████╗ ██████╗ ██████╗ ███████╗
^5    ██║   ██║██╔════╝██╔═══██╗██╔══██╗██╔════╝
^5    ██║   ██║██║     ██║   ██║██████╔╝█████╗
^5    ╚██╗ ██╔╝██║     ██║   ██║██╔══██╗██╔══╝
^5     ╚████╔╝ ╚██████╗╚██████╔╝██║  ██║███████╗
^5      ╚═══╝   ╚═════╝ ╚═════╝ ╚═╝  ╚═╝╚══════╝^0
]]
    print(art)
    print(('^7    %s ^5v%s^7  -  %s^0'):format(Config.Framework.name, vCore.version, Config.Framework.tagline))
    print('^7    OpenCoreFivem  -  https://github.com/OpenCoreFivem/vCore^0')
    print(('^7    %d modules registered^0\n'):format((function()
        local count = 0
        for _ in pairs(vCore.modules) do count = count + 1 end
        return count
    end)()))
end

exports('log', function(level, ...)
    vCore.utils.log(level, ...)
end)
