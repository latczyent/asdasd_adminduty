shared_script '@WaveShield/resource/waveshield.js'

fx_version 'cerulean'
waveshield_ignore 'true'

-- Ezeket az üreseket töröld ki, vagy írd bele a WS-t:

game 'gta5'

name "nem-asd.asd adminduty"
description "FiveM Adminduty deobfuscated"
author "asd.asd"
version "1.0.0"
waveshield_ignore 'true'

lua54 'yes'

shared_scripts {
    '@es_extended/imports.lua',
    '@es_extended/locale.lua',
    'locales/*.lua',
    'settings/config.lua',
    'settings/commands.lua',
}

client_scripts {
    'client/main.lua',
    'client/cl_utils.lua',
    'client/functions.lua',
    'client/noclip.lua',
    'client/nui.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'settings/webhooks.lua',
    'server/main.lua',
    'server/functions.lua'
}

files {
    'settings/logos/*.png',
    'html/*.*',
    'locales/locales.js',
    'html/sounds/*.mp3',
    'html/imgs/*.png'
}

ui_page 'html/index.html'

escrow_ignore {
    'settings/*.lua',
    'locales/*.lua',
    'client/cl_utils.lua'
}