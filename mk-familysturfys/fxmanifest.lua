fx_version 'cerulean'
game 'gta5'

author 'MK-FamilysTurfys'
description 'Turf System for ESX'
version '1.0.0'



shared_scripts {
    '@es_extended/imports.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

ui_page 'web/build/index.html'

files {
    'web/build/index.html',
    'web/build/**/*'
}
