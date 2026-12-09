-- NekoUI demo: every element type, pages, configs, notifications.
-- Replace pokemew-lol with your GitHub name (or paste NekoUI.lua next to this script and use loadfile).
local Neko = loadstring(game:HttpGet("https://raw.githubusercontent.com/pokemew-lol/NekoUI/main/NekoUI.lua"))()

local menu = Neko.new({
	title = "Neko Hub",
	subtitle = "v1.0 - demo",
	profileText = "Premium",
	folder = "NekoHub",                          -- workspace/NekoHub/... (fonts, icons, configs, settings)
	menuKey = Enum.KeyCode.RightShift,
	accent = Color3.fromRGB(228, 146, 192),
	watermark = true,
})

-- tab with two pages (the pages show as pills in the top bar) -------------------------------------
local combat = menu:tab("Combat", "swords")

local aim = combat:page("Aimbot")
local main = aim:section("Main")
main:toggle("Enabled", {
	desc = "Masterswitch for the aimbot",
	flag = "aim_enabled",                         -- flags are saved in configs
	callback = function(on) print("aimbot", on) end,
})
main:keybind("Aim key", {
	default = Enum.KeyCode.E,
	flag = "aim_key",
	callback = function(key) print("pressed", key) end,   -- fires when the key is pressed
	onChange = function(key) print("rebound to", key) end, -- fires when the key is rebound
})
main:dropdown("Hit part", {
	values = { "Head", "Torso", "Closest" },
	default = "Head",
	flag = "aim_part",
	callback = function(value) print("hit part", value) end,
})

local tune = aim:section("Tuning")
tune:slider("Smoothness", { min = 0, max = 100, default = 35, step = 1, format = "%.0f%%", flag = "aim_smooth" })
tune:slider("Prediction", { min = 0, max = 0.5, default = 0.135, step = 0.005, flag = "aim_pred" })
tune:input("Target name", { placeholder = "Player name", flag = "aim_target", callback = function(text) print("target:", text) end })

local trig = combat:page("Triggerbot")
trig:toggle("Enabled", { flag = "trig_enabled" })          -- elements can be added straight to a page
trig:slider("Delay", { min = 0, max = 300, default = 40, step = 5, format = "%.0f ms", flag = "trig_delay" })

-- tab without pages ---------------------------------------------------------------------------------
local visuals = menu:tab("Visuals", "eye")
local look = visuals:section("Colors")
local box = look:colorpicker("Box color", { default = Color3.fromRGB(255, 120, 160), flag = "box_color",
	callback = function(color) print("box color", color) end })
look:label("Tip", { desc = "Click the swatch to open the picker" })

local misc = visuals:section("Actions", { collapsed = true })   -- starts collapsed
misc:button("Notify", {
	desc = "Shows a notification",
	text = "Show",
	callback = function() menu:notify({ title = "Hello", text = "This is a NekoUI notification", duration = 3 }) end,
})
misc:button("Set toggle from code", {
	text = "Run",
	callback = function() print("current color:", box:get()) end,
})

-- ready-made tabs: settings (appearance, snow, background image ...) and config manager -----------
menu:addSettingsTab()
menu:addConfigTab()

menu:onToggle(function(open) print("menu is now", open and "open" or "closed") end)
menu:ready()   -- call once, after everything was created (applies the autoload config)
