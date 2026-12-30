fx_version 'cerulean'
game 'gta5'
name 'rsg-vending'
author 'RexShack'
version '1.1.0'
repository 'https://github.com/Rexshack-FiveM/rsg-vending'
description 'RSG vending machines for FiveM for GTA V Enhanced: every drink, water, coffee, snack and cigarette machine on the map sells real items, with stock that refills over time'
shared_scripts { '@rsg-core/shared/locale.lua', '@rsg-core/shared/callback.lua', 'shared/config.lua' }
client_scripts { 'client/main.lua' }
server_scripts { '@rsg-core/shared/economy.lua', 'server/main.lua' }
ui_page 'html/index.html'
files { 'html/*', 'locales/*.json' }
dependencies { 'rsg-core', 'rsg-inventory' }
