vCore = {
    version = '0.1.0',
    context = IsDuplicityVersion() and 'server' or 'client',
    modules = {},
    ready = false
}

local function isEnabled(name)
    local toggle = Config.Modules[name]
    return toggle == nil or toggle == true
end

function vCore.registerModule(name, definition)
    if vCore.modules[name] then
        return vCore.modules[name]
    end

    definition = definition or {}
    definition.name = name
    definition.enabled = isEnabled(name)
    definition.exports = definition.exports or {}

    vCore.modules[name] = definition

    if vCore.ready and definition.enabled and definition.onStart then
        definition.onStart(definition)
    end

    return definition
end

function vCore.getModule(name)
    return vCore.modules[name]
end

function vCore.isModuleEnabled(name)
    local module = vCore.modules[name]
    if module then
        return module.enabled
    end
    return isEnabled(name)
end

function vCore.startModules()
    if vCore.ready then return end
    vCore.ready = true

    for _, module in pairs(vCore.modules) do
        if module.enabled and module.onStart then
            module.onStart(module)
        end
    end
end

exports('getCore', function()
    return vCore
end)

exports('getModule', function(name)
    return vCore.getModule(name)
end)

exports('isModuleEnabled', function(name)
    return vCore.isModuleEnabled(name)
end)
