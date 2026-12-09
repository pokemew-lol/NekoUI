-- Neko Hub - the original neko menu rebuilt with NekoUI.
-- Same tabs, pages and options as before. The options only fill the `S` table (S.aim_enabled, S.aim_fov ...):
-- read from it in your own code, or replace the helpers' callbacks to hook features directly.
-- Replace pokemew-lol with your GitHub name (or use loadfile("NekoUI.lua")() if the file is next to this script).
local Neko = loadstring(game:HttpGet("https://raw.githubusercontent.com/pokemew-lol/NekoUI/main/NekoUI.lua"))()

local menu = Neko.new({
	title = "Neko for Roblox!",
	subtitle = "09/06/2026",
	profileText = "7 days remaining",
	folder = "NekoHub",
	menuKey = Enum.KeyCode.Insert,
	accent = Color3.fromRGB(228, 146, 192),
})

-- current value of every option, by flag --------------------------------------------------------------
local S = {}

local function toggle(sec, title, flag, default, desc)
	S[flag] = default == true
	return sec:toggle(title, { desc = desc, default = default == true, flag = flag, callback = function(v) S[flag] = v end })
end

local function slider(sec, title, flag, min, max, default, format, desc, step)
	S[flag] = default
	return sec:slider(title, { desc = desc, min = min, max = max, default = default, format = format, step = step, flag = flag,
		callback = function(v) S[flag] = v end })
end

local function dropdown(sec, title, flag, values, desc, width)
	S[flag] = values[1]
	return sec:dropdown(title, { desc = desc, values = values, default = values[1], width = width or 143, flag = flag,
		callback = function(v) S[flag] = v end })
end

local function keybind(sec, title, flag, desc)
	return sec:keybind(title, { desc = desc, flag = flag,
		onChange = function(key) S[flag] = key end })
end

local KEY_MODES = { "Hold", "Toggle", "Always" }
local HIT_PARTS = { "Head", "Torso", "Closest" }

-- Aiming ---------------------------------------------------------------------------------------------
local aiming = menu:tab("Aiming", "locate-fixed")

local main = aiming:page("Main")
local s = main:section("Main")
toggle(s, "Enabled", "aim_enabled", false, "Masterswitch for the aimbot")
dropdown(s, "Targeting Mode", "aim_targeting", { "Default", "Closest", "Distance", "Health" }, "How the aimbot selects targets", 180)
keybind(s, "Aimbot Key", "aim_key", "Activates the aimbot")
dropdown(s, "Key Mode", "aim_keymode", KEY_MODES, "How the aimbot key behaves")
toggle(s, "Sticky", "aim_sticky", false, "Locks onto the current target until it dies")
dropdown(s, "Aim Mode", "aim_mode", { "Camera", "Mouse" }, "How the aimbot moves your aim")
toggle(s, "No Sleep", "aim_nosleep", false, "Runs the aimbot at full speed with no delays for maximum precision")

s = main:section("Smoothing")
slider(s, "Smoothness", "aim_smooth", 0, 100, 35, "%.0f%%", "Higher values move your aim more gently", 1)
slider(s, "Field of View", "aim_fov", 10, 500, 120, "%.0f", "Radius around the crosshair to search", 1)
toggle(s, "Show FOV", "aim_showfov", true, "Draws the field of view circle")

s = main:section("Targeting")
dropdown(s, "Hit Part", "aim_hitpart", HIT_PARTS, "Which body part to aim at")
toggle(s, "Prediction", "aim_pred", false, "Leads moving targets")
slider(s, "Prediction Amount", "aim_predamount", 0, 0.5, 0.135, "%.3f", "How far ahead to lead targets", 0.005)
toggle(s, "Team Check", "aim_team", true, "Ignores players on your team")
toggle(s, "Wall Check", "aim_wall", false, "Ignores targets behind walls")
toggle(s, "Alive Check", "aim_alive", true, "Ignores knocked or dead players")

local silent = aiming:page("Silent")
s = silent:section("Silent")
toggle(s, "Enabled", "silent_enabled", false, "Masterswitch for silent aim")
keybind(s, "Silent Key", "silent_key", "Activates silent aim")
slider(s, "Hit Chance", "silent_chance", 0, 100, 100, "%.0f%%", "Chance for a shot to be redirected", 1)
dropdown(s, "Hit Part", "silent_hitpart", HIT_PARTS, "Which body part to redirect to")
slider(s, "Field of View", "silent_fov", 10, 500, 90, "%.0f", "Radius around the crosshair to search", 1)
toggle(s, "Show FOV", "silent_showfov", false, "Draws the field of view circle")

local trigger = aiming:page("Triggerbot")
s = trigger:section("Triggerbot")
toggle(s, "Enabled", "trig_enabled", false, "Masterswitch for the triggerbot")
keybind(s, "Trigger Key", "trig_key", "Activates the triggerbot")
dropdown(s, "Key Mode", "trig_keymode", KEY_MODES, "How the trigger key behaves")
slider(s, "Delay", "trig_delay", 0, 300, 40, "%.0f ms", "Milliseconds to wait before shooting", 5)
toggle(s, "Team Check", "trig_team", true, "Ignores players on your team")

-- Visuals --------------------------------------------------------------------------------------------
local visuals = menu:tab("Visuals", "eye-off")

local players = visuals:page("Players")
s = players:section("Players")
toggle(s, "Enabled", "esp_enabled", false, "Masterswitch for player visuals")
toggle(s, "Boxes", "esp_boxes", true, "Draws a box around players")
dropdown(s, "Box Style", "esp_boxstyle", { "Full", "Corners", "3D" }, "How boxes are drawn")
toggle(s, "Names", "esp_names", true, "Shows player names")
toggle(s, "Health Bars", "esp_health", true, "Shows player health")
toggle(s, "Tracers", "esp_tracers", false, "Draws lines to players")
toggle(s, "Chams", "esp_chams", false, "Highlights players through walls")
slider(s, "Max Distance", "esp_dist", 100, 5000, 1500, "%.0f", "Hides players further than this", 50)

local world = visuals:page("World")
s = world:section("World")
toggle(s, "Fullbright", "world_fullbright", false, "Lights up the whole map")
toggle(s, "No Fog", "world_nofog", false, "Removes distance fog")
toggle(s, "Custom Time", "world_customtime", false, "Overrides the time of day")
slider(s, "Time of Day", "world_time", 0, 24, 14, "%.1f h", "Clock time used when overriding", 0.5)

local crosshair = visuals:page("Crosshair")
s = crosshair:section("Crosshair")
toggle(s, "Enabled", "xhair_enabled", false, "Draws a custom crosshair")
dropdown(s, "Style", "xhair_style", { "Cross", "Dot", "Circle" }, "Shape of the crosshair")
slider(s, "Size", "xhair_size", 2, 40, 10, "%.0f px", "Crosshair size in pixels", 1)
toggle(s, "Spin", "xhair_spin", false, "Slowly rotates the crosshair")
s:colorpicker("Color", { default = Color3.fromRGB(255, 255, 255), flag = "xhair_color", desc = "Colour of the crosshair",
	callback = function(c) S.xhair_color = c end })

-- Miscellaneous ---------------------------------------------------------------------------------------
local misc = menu:tab("Miscellaneous", "menu")

local movement = misc:page("Movement")
s = movement:section("Movement")
toggle(s, "Walkspeed", "move_walkspeed", false, "Overrides your walk speed")
slider(s, "Speed", "move_speed", 16, 100, 24, "%.0f", "Walk speed while enabled", 1)
toggle(s, "Infinite Jump", "move_infjump", false, "Jump again while in the air")
toggle(s, "Noclip", "move_noclip", false, "Walk through walls")
keybind(s, "Noclip Key", "move_noclipkey", "Toggles noclip")

local character = misc:page("Character")
s = character:section("Character")
toggle(s, "Anti AFK", "char_antiafk", true, "Prevents being kicked for idling")
toggle(s, "Auto Respawn", "char_respawn", false, "Respawns instantly after dying")
slider(s, "Camera FOV", "char_fov", 50, 120, 70, "%.0f", "Your camera's field of view", 1)

-- Games (the sidebar fits 6 tabs: 4 here + Settings + Configs) --------------------------------------------------------------------------------------------------
local games = menu:tab("Games", "gamepad-2")

local supported = games:page("Supported")
s = supported:section("Supported")
for _, name in ipairs({ "Universal", "Arsenal", "Da Hood", "Rivals" }) do
	s:button(name, { desc = name == "Universal" and "Works in every experience" or "Game specific features and checks",
		text = name == "Universal" and "Active" or "View",
		callback = function() menu:notify({ title = name, text = "Selected " .. name }) end })
end

local scripts = games:page("Scripts")
s = scripts:section("Scripts")
s:button("Browse", { desc = "Community scripts shared through the cloud", text = "Open",
	callback = function() menu:notify({ title = "Scripts", text = "Script browser is not part of this example" }) end })
s:button("Refresh", { desc = "Fetches the latest script list", text = "Refresh",
	callback = function() menu:notify({ title = "Scripts", text = "Script list is up to date" }) end })

local gsettings = games:page("Settings")
s = gsettings:section("Settings")
toggle(s, "Game Overrides", "games_overrides", true, "Uses game specific settings when available")
dropdown(s, "Profile", "games_profile", { "Auto", "Universal" }, "Which settings profile to use")

-- built-in tabs: Settings (menu key, accent colour, background image, snow ...) and Configs ------------
menu:addSettingsTab()
menu:addConfigTab()

menu:ready()

-- `S` now always holds the current value of every option, for example:
--   task.spawn(function() while task.wait(0.1) do if S.aim_enabled then --[[ your aimbot ]] end end end)
