fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'vcore'
author 'OpenCoreFivem'
description 'Standalone RP framework for vMenu FiveM servers'
version '0.1.0'

dependencies {
    '/server:7290',
    'ox_lib',
    'oxmysql'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config/shared.lua',
    'config/permissions.lua',
    'config/modules.lua',
    'core/shared/*.lua',
    'modules/**/config.lua'
}

client_scripts {
    'core/client/*.lua',
    'modules/**/client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config/server.lua',
    'core/server/*.lua',
    'modules/**/sconfig.lua',
    'modules/**/server.lua'
}

ui_page 'ui/dist/index.html'

files {
    'ui/dist/index.html',
    'ui/dist/assets/*',
    'ui/dist/audio/*',
    'ui/dist/fonts/*'
}
