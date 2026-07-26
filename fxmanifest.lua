fx_version 'cerulean'
games({ 'gta5' })

name 'Pulsar Chat'
description 'In-game chat with a message feed, command autocomplete, and dispatch styling'
author 'Artmines - maintained for Pulsar Framework'
url 'https://pulsarframe.work'
version 'v1.0.0'

version_check 'yes'
github 'https://github.com/PulsarFW/pulsar_chat'

client_script '@pulsar_core/components/cl_error.lua'
shared_script '@pulsar_core/core/sh_pulsar.lua'
client_script '@pulsar_pwnzor/client/check.lua'

client_scripts({
	'client/component.lua',
	'client/cl_chat.lua',
})

server_scripts({
	'server/component.lua',
	'server/sv_chat.lua',
	'server/utils.lua',
	'server/commands.lua',
})

ui_page 'ui/dist/index.html'
files({
	'ui/dist/index.html',
	'ui/dist/assets/*',
	'config/shared.lua',
})

lua54 'yes'
