fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'hg-framework-core'
author 'Hirogi Games'
description 'Hirogi Games RP framework core - players, money, jobs, persistence'
version '0.1.0'

dependencies {
    'hg-lib',
    'hgpostgresql',
    'connectqueue',
}

shared_scripts {
    '@hg-lib/init.lua',
    'config.lua',
    'shared/jobs.lua',
    'shared/items.lua',
}

server_scripts {
    '@hgpostgresql/lib/PostgreSQL.lua',
    'server/player.lua',
    'server/main.lua',
    'server/commands.lua',
}

client_script 'client/main.lua'
