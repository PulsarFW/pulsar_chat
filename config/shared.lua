return {
	MeAction = {
		visibleRange = 15.0, -- distance (game units) + clear line of sight needed to see someone else's /me text
		fadeRange = 25.0, -- distance the text keeps rendering out to before the display thread ends early
		displayTicks = 350, -- how many 5ms ticks the floating /me text stays on screen (~1.75s)
		textColor = { r = 250, g = 250, b = 250, a = 255 },
	},
	ChatOpenControl = 245, -- GTA control ID that opens the chat box (245 = INPUT_MP_TEXT_CHAT_ALL)
	DefaultMessageColor = { r = 0, g = 0x99, b = 255 }, -- color sent with chat messages submitted via the NUI input box
}
