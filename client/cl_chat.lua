local config = load(LoadResourceFile(GetCurrentResourceName(), "config/shared.lua"))()

local chatInputActive = false
local chatInputActivating = false
local chatHidden = true
local chatLoaded = false

RegisterNetEvent("chatMessage")
RegisterNetEvent("chat:addTemplate")
RegisterNetEvent("chat:addMessage")
RegisterNetEvent("chat:addSuggestion")
RegisterNetEvent("chat:addSuggestions")
RegisterNetEvent("chat:removeSuggestion")
RegisterNetEvent("chat:removeSuggestions")
RegisterNetEvent("chat:clearChat")

-- internal events
RegisterNetEvent("__cfx_internal:serverPrint")

RegisterNetEvent("_chat:messageEntered")

AddEventHandler("Characters:Client:Spawn", function()
	CreateThread(function()
		SetTextChatEnabled(false)
		SetNuiFocus(false)

		while plsr.State.flags.loggedIn do
			Wait(1)

			if not chatInputActive then
				if IsControlPressed(0, config.ChatOpenControl) then
					chatInputActive = true
					chatInputActivating = true
					SendNUIMessage({
						type = "ON_OPEN",
					})
				end
			end

			if chatInputActivating then
				if not IsControlPressed(0, config.ChatOpenControl) then
					SetNuiFocus(true)
					chatInputActivating = false
				end
			end
		end
	end)
end)

CreateThread(function()
	plsr.Chat.Refresh:Commands()
	plsr.Chat.Refresh:Themes()
end)

RegisterNetEvent("Characters:Client:Logout", function()
	SendNUIMessage({
		type = "ON_SCREEN_STATE_CHANGE",
		data = {
			shouldHide = true,
			inputting = false,
		},
	})
end)

RegisterNetEvent("UI:Client:Reset", function(apps)
	SendNUIMessage({
		type = "ON_SCREEN_STATE_CHANGE",
		data = {
			shouldHide = true,
			inputting = false,
		},
	})
	SendNUIMessage({
		type = "ON_CLEAR",
	})
end)

CHAT = {
	Open = function(self) end,
	Close = function(self) end,
	Refresh = {
		Commands = function(self)
			if GetRegisteredCommands then
				TriggerEvent("chat:resetSuggestions")

				local registeredCommands = GetRegisteredCommands()

				local suggestions = {}

				for _, command in ipairs(registeredCommands) do
					if IsAceAllowed(("command.%s"):format(command.name)) then
						table.insert(suggestions, {
							name = "/" .. command.name,
							help = "",
						})
					end
				end

				TriggerEvent("chat:addSuggestions", suggestions)
			end
		end,
		Themes = function(self)
			local themes = {}

			for resIdx = 0, GetNumResources() - 1 do
				local resource = GetResourceByFindIndex(resIdx)

				if GetResourceState(resource) == "started" then
					local numThemes = GetNumResourceMetadata(resource, "chat_theme")

					if numThemes > 0 then
						local themeName = GetResourceMetadata(resource, "chat_theme")
						local themeData = json.decode(GetResourceMetadata(resource, "chat_theme_extra") or "null")

						if themeName and themeData then
							themeData.baseUrl = "nui://" .. resource .. "/"
							themes[themeName] = themeData
						end
					end
				end
			end
		end,
	},
}

AddEventHandler("Proxy:Shared:RegisterReady", function()
	exports["pulsar_core"]:RegisterComponent("Chat", CHAT)
end)

--deprecated, use chat:addMessage
AddEventHandler("chatMessage", function(author, color, text)
	local args = { text }
	if author ~= "" then
		table.insert(args, 1, author)
	end
	SendNUIMessage({
		type = "ON_MESSAGE",
		data = {
			message = {
				color = color,
				args = args,
			},
		},
	})
end)

AddEventHandler("__cfx_internal:serverPrint", function(msg)
	if msg == "" then
		return
	end
	SendNUIMessage({
		type = "ON_MESSAGE",
		data = {
			message = {
				args = { msg },
			},
		},
	})
end)

AddEventHandler("chat:addMessage", function(message)
	SendNUIMessage({
		type = "ON_MESSAGE",
		data = {
			message = message,
		},
	})
end)

AddEventHandler("chat:addSuggestion", function(name, help, params)
	SendNUIMessage({
		type = "ON_SUGGESTION_ADD",
		data = {
			suggestion = {
				name = name,
				help = help,
				params = params or nil,
			},
		},
	})
end)

AddEventHandler("chat:addSuggestions", function(suggestions)
	for _, suggestion in ipairs(suggestions) do
		SendNUIMessage({
			type = "ON_SUGGESTION_ADD",
			data = {
				suggestion = suggestion,
			},
		})
	end
end)

AddEventHandler("chat:removeSuggestion", function(name)
	SendNUIMessage({
		type = "ON_SUGGESTION_REMOVE",
		data = {
			name = name,
		},
	})
end)

-- server/component.lua's CHAT.Refresh.Commands fires this (plural, a list)
-- when a player loses permission for one or more commands; the client only
-- ever handled the singular event, so removals were never actually
-- communicated to the UI. Forward each name through the same singular path.
AddEventHandler("chat:removeSuggestions", function(names)
	for _, name in ipairs(names) do
		SendNUIMessage({
			type = "ON_SUGGESTION_REMOVE",
			data = {
				name = name,
			},
		})
	end
end)

RegisterNetEvent("chat:resetSuggestions")
AddEventHandler("chat:resetSuggestions", function()
	SendNUIMessage({
		type = "ON_COMMANDS_RESET",
	})
end)

AddEventHandler("chat:addTemplate", function(id, html)
	SendNUIMessage({
		type = "ON_TEMPLATE_ADD",
		data = {
			template = {
				id = id,
				html = html,
			},
		},
	})
end)

AddEventHandler("chat:clearChat", function()
	SendNUIMessage({
		type = "ON_CLEAR",
	})
end)

local function stringSplit(inputstr, sep)
  if sep == nil then
    sep = "%s"
  end
  local t={}
  for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
    table.insert(t, str)
  end
  return t
end

local function stringJoin(tbl)
  local str = tbl[1]
  for k, v in pairs(tbl) do
    if k ~= 1 then
      str = str .. " " .. v
    end
  end
  return str
end

RegisterNUICallback("chatResult", function(data, cb)
	chatInputActive = false
	SetNuiFocus(false)

	if not data.cancelled then
		local id = PlayerId()

		local r, g, b = config.DefaultMessageColor.r, config.DefaultMessageColor.g, config.DefaultMessageColor.b

	    local message = data.message
	    if string.sub(message, 1, 1) ~= "/" then
			message = "/" .. message
	    end
	    local args = stringSplit(message, " ")
	    local cmd = args[1]
	    cmd = string.lower(cmd)
	    local registeredCommands = GetRegisteredCommands()

	    for _, command in ipairs(registeredCommands) do
			if command.name == cmd then
				args[1] = command.name
				break
			end
	    end
	    message = stringJoin(args)

		if message:sub(1, 1) == '/' then
			ExecuteCommand(message:sub(2))
		else
			TriggerServerEvent('_chat:messageEntered', GetPlayerName(id), { r, g, b }, message, data.mode)
		end
	end

	cb("ok")
end)

AddEventHandler("onClientResourceStart", function(resName)
	Wait(500)

	plsr.Chat.Refresh:Commands()
	plsr.Chat.Refresh:Themes()
end)

AddEventHandler("onClientResourceStop", function(resName)
	Wait(500)

	plsr.Chat.Refresh:Commands()
	plsr.Chat.Refresh:Themes()
end)

RegisterNUICallback("loaded", function(data, cb)
	TriggerServerEvent("chat:init")

	plsr.Chat.Refresh:Commands()
	plsr.Chat.Refresh:Themes()

	cb("ok")

	SetTimeout(5000, function()
		chatLoaded = true
	end)
end)
