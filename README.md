<div align="center">

# NekoUI

**A UI library for Roblox script hubs.**<br>
One file. Tabs, pages, sections and nine element types. Springy animations, a floating open/close icon,
accent colours, background images, snowfall, configs, notifications - and it works on phones too.

</div>

---

## Table of contents

1. [What is NekoUI](#what-is-nekoui)
2. [Requirements](#requirements)
3. [Installation](#installation)
4. [Tutorial: your first hub in 5 minutes](#tutorial-your-first-hub-in-5-minutes)
5. [How it is organised](#how-it-is-organised)
6. [Creating the menu - `Neko.new`](#creating-the-menu---nekonew)
7. [Tabs, pages and sections](#tabs-pages-and-sections)
8. [Elements](#elements)
9. [Reading and changing values](#reading-and-changing-values)
10. [Configs](#configs)
11. [Notifications](#notifications)
12. [Built-in tabs and features](#built-in-tabs-and-features)
13. [Recipes](#recipes)
14. [Files the library creates](#files-the-library-creates)
15. [Mobile](#mobile)
16. [Troubleshooting / FAQ](#troubleshooting--faq)
17. [Full API reference](#full-api-reference)
18. [Publishing your own copy on GitHub](#publishing-your-own-copy-on-github)
19. [Limits](#limits)
20. [Credits and licences](#credits-and-licences)

---

## What is NekoUI

NekoUI builds a complete menu window for you. You describe it in a few lines of Lua - *"a tab called Combat with a
toggle, a slider and a key"* - and the library draws it, animates it, saves the settings and handles touch and mouse input.

* **Own design** - rounded panels, pill buttons, spring animations, drop-down popups, tooltips, ui sounds.
* **Nine building blocks** - toggle, slider, dropdown, keybind, button, input, colour picker, label (paragraph).
* **Configs** - give elements a `flag` and users can save / load / autoload them.
* **Looks** - accent colour (presets + hue slider), background image from a Roblox id, custom logo and floating icon,
  Christmas snow, compact layout for phones, resizable window, watermark and keybind-list overlays.
* **No assets to host** - the font and icons are downloaded once and cached.

## Requirements

NekoUI is meant for script executors. For everything to work the executor should provide:

| function | used for |
|---|---|
| `loadstring`, `game:HttpGet` (or `request`) | loading the library and downloading font / icons |
| `writefile`, `readfile`, `isfile`, `isfolder`, `makefolder`, `listfiles`, `delfile` | configs, settings, cache |
| `getcustomasset` | loading the downloaded font |

If some of these are missing the menu **still opens**: it falls back to a built-in font, shows small dots instead of
icons and simply does not save anything.

## Installation

Put this at the top of your script:

```lua
local Neko = loadstring(game:HttpGet("https://raw.githubusercontent.com/pokemew-lol/NekoUI/main/NekoUI.lua"))()
```

* Replace `pokemew-lol` with the GitHub account that hosts the library.
* Want a fixed version that never changes under you? Use a release tag instead of `main`:
  `.../NekoUI/v1.0.0/NekoUI.lua`.
* Working offline / from a file: put `NekoUI.lua` in your executor's `workspace` folder and use
  `local Neko = loadstring(readfile("NekoUI.lua"))()`.

## Tutorial: your first hub in 5 minutes

Copy each step into one script and run it. Every step builds on the previous one.

### Step 1 - load the library and create the window

```lua
local Neko = loadstring(game:HttpGet("https://raw.githubusercontent.com/pokemew-lol/NekoUI/main/NekoUI.lua"))()

local menu = Neko.new({
    title    = "My Hub",
    subtitle = "v1.0",
    folder   = "MyHub",                      -- everything is saved in workspace/MyHub
    menuKey  = Enum.KeyCode.RightShift,      -- opens / closes the menu
})
```

Run it now - the window already appears (empty). Press **RightShift** or tap the **floating icon** to hide / show it.

### Step 2 - add a tab

```lua
local tab = menu:tab("Combat", "swords")     -- title, icon
```

The icon is the name of any [Lucide icon](https://lucide.dev/icons) (`"home"`, `"swords"`, `"eye"`, `"settings"` ...)
or a Roblox image id. The first time an icon is used it is downloaded and cached (you see a small dot for a moment).

### Step 3 - add a section and elements

```lua
local sec = tab:section("Aimbot")            -- a card with a header

sec:toggle("Enabled", {
    desc = "Masterswitch for the aimbot",
    default = false,
    callback = function(on) print("aimbot:", on) end,
})

sec:slider("Smoothness", {
    min = 0, max = 100, default = 35, step = 1, format = "%.0f%%",
    callback = function(value) print("smoothness:", value) end,
})

sec:dropdown("Hit part", {
    values = { "Head", "Torso", "Closest" },
    default = "Head",
    callback = function(choice) print("hit part:", choice) end,
})

sec:keybind("Aim key", {
    default = Enum.KeyCode.E,
    callback = function(key) print("pressed", key) end,       -- when the key is pressed
    onChange = function(key) print("rebound to", key) end,    -- when the user rebinds it
})
```

### Step 4 - more elements

```lua
local misc = tab:section("Misc")

misc:input("Target", { placeholder = "Player name", callback = function(text) print("target:", text) end })
misc:colorpicker("Box color", { default = Color3.fromRGB(255, 120, 160), callback = function(c) print(c) end })
misc:button("Say hello", { text = "Run", callback = function() menu:notify({ title = "Hello", text = "It works!" }) end })
misc:label("Tip", { desc = "Labels are just text" })
```

### Step 5 - settings, configs and `ready`

```lua
menu:addSettingsTab()     -- appearance, accent colour, background image, snow, sounds ...
menu:addConfigTab()       -- save / load / autoload configs
menu:ready()              -- always call this last
```

That is a complete hub. See [`examples/demo.lua`](examples/demo.lua) for every element in one file and
[`examples/neko-hub.lua`](examples/neko-hub.lua) for a full-size hub.

## How it is organised

```
menu ──┬── tab ──┬── page ──── section ──── element
       │         │             (card)       (toggle, slider, ...)
       │         └── section ── element           <- a tab without pages shows its sections directly
       └── tab ...
```

| piece | what it is on screen |
|---|---|
| **menu** | the whole window |
| **tab** | an icon + name in the sidebar (up to 6) |
| **page** | a pill in the top bar that splits one tab into several screens (optional) |
| **section** | a rounded card with a collapsible header |
| **element** | one row inside a card: title, description and a control on the right |

## Creating the menu - `Neko.new`

```lua
local menu = Neko.new({ ...options... })
```

| option | type | default | description |
|---|---|---|---|
| `title` | string | `"Neko UI"` | Text on the logo card. Also used in notifications and the watermark. |
| `subtitle` | string | today's date | Small line under the title. |
| `profileText` | string | `""` | Third line of the profile card (under your name and @username). |
| `folder` | string | `"NekoUI"` | Workspace folder for fonts, icons, configs and settings. **Use a different folder for every script** so settings do not mix. |
| `menuKey` | `Enum.KeyCode` | `Insert` | Opens / closes the menu. Users can change it in the settings tab. |
| `accent` | `Color3` | pink | Accent colour (users can recolour live). |
| `logo` | image id | neko sticker | Your own image on the logo card. `123456789` or `"rbxassetid://123456789"`. |
| `icon` | image id | neko icon | Image for the floating icon and the pop-ups. |
| `watermark` | boolean | `false` | Show the watermark: `title \| player \| fps \| ping`. |
| `toggleToast` | boolean | `true` | `false` hides the "Menu opened / closed" pop-up. |
| `coreGui` | boolean | `true` | The menu is placed in `gethui()` / CoreGui so it is drawn **above Roblox's pause menu**. `false` keeps it in PlayerGui. |

Only **one** menu can exist at a time. Calling `Neko.new` again removes the previous menu.

The profile card (round avatar, display name, `@username`) always shows the local player.

## Tabs, pages and sections

### Tabs

```lua
local tab = menu:tab("Combat", "swords")
```

The sidebar fits **6 tabs**. On phones (compact layout) only the icons are shown; on desktop, hovering an icon shows its name.

### Pages (optional)

Use pages when one tab has many options:

```lua
local aim  = tab:page("Aimbot")
local trig = tab:page("Triggerbot")

aim:section("Main"):toggle("Enabled", { ... })
trig:section("Main"):toggle("Enabled", { ... })
```

If a tab has **no** pages its sections are shown directly - no pills in the top bar.

### Sections

```lua
local sec = tab:section("Aimbot")                       -- or page:section(...)
local hidden = tab:section("Advanced", { collapsed = true })   -- starts collapsed
```

Click the header to collapse / expand a section. The search box in the top bar filters rows by title.

### Shortcuts

You can skip `section()`: calling an element function straight on a tab or page puts it into an automatic section
named like the tab / page.

```lua
tab:toggle("Quick toggle", { ... })
```

## Elements

Every element function is called as `section:kind(title, options)` and returns an **element object**
(see [Reading and changing values](#reading-and-changing-values)).

**Options every element understands**

| option | description |
|---|---|
| `desc` | Grey second line under the title. Keep it short (about 60 characters) so it does not run into the control. |
| `flag` | A unique name. Elements **with** a flag are stored in configs. |
| `callback` | Function called with the new value whenever it changes. Runs in its own thread, so it may yield. |
| `visible` | `false` creates the row hidden (show it later with `el:setVisible(true)`). |

The callback is **not** called when the element is created - only when the value changes later.

### Toggle

```lua
local t = sec:toggle("Auto farm", { desc = "Farms for you", default = false, flag = "farm",
    callback = function(on) end })
```
`default` boolean. Callback value: `true` / `false`.

### Slider

```lua
sec:slider("Speed", { min = 16, max = 100, default = 24, step = 1, format = "%.0f", flag = "speed",
    callback = function(n) end })
```
| option | description |
|---|---|
| `min`, `max` | range (default 0 - 100) |
| `default` | start value |
| `step` | snap size; `0` / omitted = continuous. `0.5` gives half steps. |
| `format` | `string.format` pattern for the number shown on the left: `"%.0f"`, `"%.2f"`, `"%.0f%%"`, `"%.1f h"`, `"%.0f ms"` ... |

Users can drag the knob or **click the number to type an exact value**. Callback value: a number.

### Dropdown

```lua
sec:dropdown("Mode", { values = { "Legit", "Rage" }, default = "Legit", width = 180, flag = "mode",
    callback = function(choice) end })
```
`values` is a list of strings, `default` a string (or an index), `width` the control width in pixels (default 180).
Callback value: the selected **string**. Single-select only.

Change the list later with `el:setValues({ "A", "B", "C" })`.

### Keybind

```lua
sec:keybind("Aim key", { default = Enum.KeyCode.E, flag = "aimkey",
    callback = function(key) end,        -- the key was PRESSED
    onChange = function(key) end })      -- the user REBOUND the key
```
* `default`: an `Enum.KeyCode` or a name: `"E"`, `"LeftShift"`, `"RightControl"`, `"1"`, `"Mouse 2"`, `"Mouse 3"`.
  Left mouse button cannot be bound.
* Click the pill, then press a key. **Esc** clears the key.
* `callback` does not fire while the user is typing in a text box or when Roblox itself consumed the key.
* Bound keys appear in the keybind-list overlay (toggle it in the settings tab).

### Button

```lua
sec:button("Teleport", { desc = "Go to spawn", text = "Go", callback = function() end })
```
`text` is the label on the button (default `"Run"`). The button has a ripple and jelly animation.

### Input

```lua
sec:input("Target", { placeholder = "Player name", default = "", flag = "target",
    callback = function(text) end })
```
The callback fires when the user presses **Enter** or taps away from the box. Callback value: a string.

### Colour picker

```lua
sec:colorpicker("Box color", { default = Color3.fromRGB(255, 120, 160), flag = "boxcolor",
    callback = function(color) end })
```
Click the swatch to open the picker (saturation / brightness pad + hue bar + hex). The callback receives a `Color3`
and runs continuously while the user drags, so keep it light.

### Label / paragraph

```lua
sec:label("Info", { desc = "Just some text. Alias: sec:paragraph(...)" })
```

## Reading and changing values

Every element function returns an object:

```lua
local farm = sec:toggle("Auto farm", { flag = "farm" })

print(farm:get())          -- current value
farm:set(true)             -- change it from code (the callback fires too)
farm:setTitle("Farm")      -- rename
farm:setDesc("New text")
farm:setVisible(false)     -- hide / show the row
farm:destroy()             -- remove it
```

What `get()` returns:

| element | value |
|---|---|
| toggle | boolean |
| slider | number |
| dropdown | string (the selected value) |
| keybind | key name string, or `nil` when unbound |
| input | string |
| colour picker | `Color3` |
| button, label | `nil` |

`set()` accepts the same kinds of value (a `Color3` for the colour picker, a string or index for a dropdown, ...).

### Keeping your own state table

A common pattern is to mirror all values into one table that the rest of your script reads:

```lua
local S = {}
local function toggle(sec, title, flag, default)
    S[flag] = default
    return sec:toggle(title, { default = default, flag = flag, callback = function(v) S[flag] = v end })
end

toggle(sec, "Auto farm", "farm", false)
toggle(sec, "Auto sell", "sell", true)

task.spawn(function()
    while task.wait(0.2) do
        if S.farm then --[[ do the farming ]] end
    end
end)
```

(`examples/neko-hub.lua` uses exactly this pattern.)

### Adding or removing elements later

You can add elements after the menu is visible - the page refreshes itself. This is how to build lists that depend
on the game (players, items, ...):

```lua
local list = sec:dropdown("Player", { values = {}, flag = "target_player" })
local function refresh()
    local names = {}
    for _, p in ipairs(game.Players:GetPlayers()) do names[#names + 1] = p.Name end
    list:setValues(names)
end
refresh()
game.Players.PlayerAdded:Connect(refresh)
game.Players.PlayerRemoving:Connect(refresh)
```

## Configs

A **config** is a saved snapshot of all elements that have a `flag`.

```lua
sec:toggle("Auto farm", { flag = "farm" })     -- saved
sec:toggle("Debug",     {})                    -- NOT saved (no flag)
```

* Add `menu:addConfigTab()` and users get a ready-made tab: pick a config, **Load**, **Save**, create a new one by typing a
  name and pressing Enter, **Delete**, **Refresh**, **Autoload**, **Autosave**.
* **Autoload** loads the selected config when your script runs (it is applied by `menu:ready()`).
* **Autosave** (on by default) saves the selected config about a second after the user changes something.
* Loading a config sets every flagged element; elements missing from the file go back to their default.

From code:

```lua
menu.configs:list()                -- { "default", "legit", ... }
menu.configs:save("legit")         -- save the current values
menu.configs:load("legit")
menu.configs:create("rage")        -- create + save a new config
menu.configs:delete("rage")
menu.configs:setAutoload("legit")  -- or setAutoload(false)
-- pass true as a second argument to save / load to skip the notification:  menu.configs:load("legit", true)
```

Config files are plain JSON in `workspace/<folder>/configs/<name>.json`.

> Flags must be **unique** and should stay the same between versions of your script, otherwise old configs lose
> those values.

## Notifications

```lua
menu:notify({ title = "Saved", text = "Config saved", duration = 3 })
menu:notify("Short form")
```
A pill drops in from the top (with your icon image if you set `icon`). Several notifications are queued (max 4 waiting).
`duration` is in seconds (default 1.9).

## Built-in tabs and features

### `menu:addSettingsTab(icon?)`

Ready-made tab with four sections:

| section | contains |
|---|---|
| **Menu** | menu key, watermark, keybind list, UI scale, window size, layout (auto / compact / full) |
| **Appearance** | accent colour presets, accent hue slider, background image + opacity, floating-icon image, snowfall mode + amount |
| **System** | ui sounds, reset position, unload |
| **About** | library version, player, executor, game |

These are *user preferences*. They are saved separately from configs (in `settings.json`), so loading a config never
changes the menu key or accent colour.

### `menu:addConfigTab(icon?)`

The config manager described in [Configs](#configs).

### Always on

| feature | how it works |
|---|---|
| Floating icon | Click to open / close, drag to move. Shows your `icon` image if set. |
| Drag the window | Press and drag any empty part of the window. |
| Resize | Drag the grip in the bottom-right corner (or the *Window Size* slider). |
| Minimise | The **-** button in the top bar sends the menu back to the floating icon. |
| Search | The top-bar search box filters rows by title. |
| Snowfall | Off / inside the menu / over the whole screen. On by default in December and January. |
| Tooltips & sounds | Hover hints; small click sounds (switch off in settings). |
| Overlays | Watermark and keybind list (settings tab, or `watermark = true` in `Neko.new`). |

### Background image and icons from Roblox ids

In the settings tab: **Background Image** and **Icon Image** accept
* a Roblox image id (`1234567890`),
* `rbxassetid://1234567890`,
* a roblox.com asset link,
* or the path of a `png` in your workspace folder.

If an id is a *decal* and does not load, the library falls back to the asset's thumbnail after a few seconds.
In code: `Neko.new({ logo = 123456789, icon = 123456789 })`.

## Recipes

**Show a hint when the menu opens / closes**
```lua
menu:onToggle(function(open) print(open and "opened" or "closed") end)
```

**Open the menu at the start**
```lua
menu:open()
```

**Jump to a tab**
```lua
menu:selectTab(tab)          -- tab object, number or title: menu:selectTab("Combat")
```

**Recolour the menu from code**
```lua
menu:setAccent(Color3.fromRGB(110, 176, 238))
```

**Hide a row until something is enabled**
```lua
local fov  = sec:slider("FOV", { min = 10, max = 500, default = 120, visible = false })
sec:toggle("Use FOV", { callback = function(on) fov:setVisible(on) end })
```

**Run code when a key is pressed (no toggle needed)**
```lua
sec:keybind("Panic", { default = Enum.KeyCode.Delete, callback = function() menu:destroy() end })
```

**Clean up when your script unloads**
```lua
menu:destroy()
```

**Your own icon and logo**
```lua
local menu = Neko.new({ title = "Acme", logo = 1234567890, icon = 1234567890 })
```

## Files the library creates

Everything lives in `workspace/<folder>/` (the `folder` you passed to `Neko.new`):

```
workspace/MyHub/
  fonts/      Comfortaa-*.ttf, NekoComfortaa.json    <- downloaded on first run, then cached
  icons/      home.svg, swords.svg, ...              <- Lucide icons you used, cached
  configs/    default.json, legit.json ...           <- saved configs
  settings.json                                      <- menu preferences (accent, key, background, scale ...)
```

Delete the folder to reset everything.

## Mobile

* On touch-only devices the **compact layout** is used automatically: smaller window, icon-only sidebar, no profile
  card. Change it in the settings tab (Layout: Auto / Compact / Full - applies the next time the script runs).
* The floating icon is the way to open / close the menu (there is no keyboard).
* The text boxes use your executor's on-screen keyboard. Some executors print harmless errors from their own keyboard
  script when a text box opens - those come from the executor, not from NekoUI.
* Scrolling works with a finger; sliders and the colour picker can be dragged.

## Troubleshooting / FAQ

**Nothing shows up.**
Check the console for lines starting with `[NekoUI]`. You should see `fonts: ...` and finally `ready (v...)`. The line
where it stops tells you where the problem is. Make sure your executor supports `loadstring` and `game:HttpGet`.

**Icons are small dots.**
The icon is being downloaded for the first time (needs `writefile` + an http function). It switches automatically
when ready. If it never does, the executor blocks http requests or the icon name does not exist on lucide.dev.

**The font looks different from the screenshots.**
Comfortaa is downloaded from Google Fonts in the background; until it arrives (or if downloads are blocked) a
similar built-in font is used.

**My callbacks run twice / at the start.**
Callbacks never run when an element is created. They run when the value changes - including when a config is loaded
or when you call `el:set()`.

**`menu:ready()` - do I need it?**
Yes, call it once after you created everything. It applies the autoload config. If you forget, it runs by itself after
about 1.5 seconds.

**Two scripts use NekoUI at once.**
Only one menu exists at a time; the newer one replaces the older. Use different `folder` names if your scripts should
not share settings.

**I cannot click anything in a first person / shift-lock game.**
While the menu is open NekoUI releases the mouse lock and shows the cursor again (a Modal button plus a render step
that keeps the mouse unlocked). Close the menu and the game takes the mouse back.

**The Esc / pause menu covers the menu.**
The menu is created inside `gethui()` or CoreGui with the highest display order, so it is drawn above the pause menu.
If your executor does not allow that it falls back to PlayerGui (below the pause menu) - use the floating icon or the
menu key instead of Esc in that case.

**A long description overlaps the control.**
Rows have one line for the title and one for the description. Shorten the text or use a `label` for long paragraphs.

**Can I use my own font?**
Not yet - the font is part of the library.

## Full API reference

### `Neko`
| member | description |
|---|---|
| `Neko.new(options)` | creates the menu, returns `menu` |
| `Neko.Version` | library version string |

### `menu`
| member | description |
|---|---|
| `menu:tab(title, icon)` | new sidebar tab -> `tab` |
| `menu:selectTab(tab \| index \| title)` | switch tab |
| `menu:notify({ title, text, duration })` / `menu:notify("text")` | pop-up notification |
| `menu:setAccent(Color3)` | change the accent colour |
| `menu:open()` / `:close()` / `:toggle()` / `:isOpen()` | open state |
| `menu:onToggle(fn(open))` | called when the menu opens or closes |
| `menu:addSettingsTab(icon?)` -> `tab` | ready-made settings tab |
| `menu:addConfigTab(icon?)` -> `tab` | ready-made config tab |
| `menu:ready()` | finish setup, apply autoload |
| `menu:destroy()` | remove the menu |
| `menu.configs:list()` | list of config names |
| `menu.configs:save(name?, silent?)` / `:load(name?, silent?)` | save / load (defaults to the selected config) |
| `menu.configs:create(name)` / `:delete(name?)` | create / delete |
| `menu.configs:setAutoload(name \| false)` | choose the autoload config |

### `tab`
| member | description |
|---|---|
| `tab:page(title)` | new page -> `page` |
| `tab:section(title, { collapsed })` | new section -> `section` |
| `tab:toggle / slider / dropdown / keybind / button / input / colorpicker / label / paragraph` | shortcuts, add to an automatic section |

### `page`
| member | description |
|---|---|
| `page:section(title, { collapsed })` | new section -> `section` |
| `page:toggle ...` | same shortcuts as `tab` |

### `section`
`section:toggle`, `:slider`, `:dropdown`, `:keybind`, `:button`, `:input`, `:colorpicker`, `:label` (`:paragraph`) - each
`(title, options)` -> `element`.

### `element`
`el:get()`, `el:set(v)`, `el:setTitle(text)`, `el:setDesc(text)`, `el:setVisible(bool)`, `el:setValues(list)`
(dropdown), `el:destroy()`.

### Element options at a glance

| element | options |
|---|---|
| all | `desc`, `flag`, `callback`, `visible` |
| toggle | `default` |
| slider | `min`, `max`, `default`, `step`, `format` |
| dropdown | `values`, `default`, `width` |
| keybind | `default`, `callback` (pressed), `onChange` (rebound) |
| button | `text` |
| input | `default`, `placeholder` |
| colorpicker | `default` |
| label | `desc` |

## Publishing your own copy on GitHub

```bash
git init
git add .
git commit -m "NekoUI 1.0.0"
git branch -M main
git remote add origin https://github.com/pokemew-lol/NekoUI.git
git push -u origin main
git tag v1.0.0 && git push origin v1.0.0       # lets people pin a version
```

Then replace `pokemew-lol` in this README, the examples and the `LICENSE`, and bump `Neko.Version` inside `NekoUI.lua`
for every release.

Repository layout:

```
NekoUI/
  NekoUI.lua            the library (the only file users load)
  README.md             this documentation
  LICENSE
  examples/
    demo.lua            every element type
    neko-hub.lua        a complete hub built on NekoUI
```

## Limits

* One menu at a time, up to **6 tabs** (the sidebar height), dropdowns are single-select.
* Rows are one title line + one description line.
* Needs an executor for fonts / icons / configs (see [Requirements](#requirements)).
* The window is a fixed design (1061 x 689, or 851 x 452 compact) that is scaled to fit the screen.

## Credits and licences

* NekoUI is released under the **MIT** licence (see `LICENSE`).
* The **Comfortaa** font is downloaded from Google Fonts at run time (SIL Open Font License). It is not bundled.
* **Lucide** icons are downloaded at run time from the `lucide-static` package (ISC licence). They are not bundled.
