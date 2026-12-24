# Mercury

A Roblox UI library for executors, with live themes, saved configs and more than twenty elements. It uses the same call style as Obsidian and LinoriaLib, so most scripts written for those only need a new loadstring.

Mercury only draws the interface. What a toggle or button does is up to your code.

## Try it

This opens a window with nearly every element. Press Right Ctrl to hide or show it.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/crypticww/mercury-lib/main/Example.lua"))()
```

## Quick start

This creates a window with one toggle, a theme editor and a config menu.

```lua
local Repo = "https://raw.githubusercontent.com/crypticww/mercury-lib/main/"
local Library, ThemeManager, SaveManager = loadstring(game:HttpGet(Repo .. "loader.lua"))(Repo)

local Window = Library:CreateWindow({
	Title = "My script",
	Footer = "version 1.0",
})

local Tabs = {
	Main = Window:AddTab("Main", "house"),
	Settings = Window:AddTab("Settings", "settings"),
}

local Box = Tabs.Main:AddLeftGroupbox("Interface")
Box:AddToggle("ShowNames", {
	Text = "Show names",
	Default = true,
	Callback = function(Value)
		print("Show names:", Value)
	end,
})

ThemeManager:SetFolder("MyScript")
SaveManager:SetFolder("MyScript/MyGame")
SaveManager:IgnoreThemeSettings()
ThemeManager:ApplyToTab(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:LoadDefault()
SaveManager:LoadAutoloadConfig()
```

Read values from anywhere with `Library.Toggles` and `Library.Options`:

```lua
print(Library.Toggles.ShowNames.Value)
```

## What is included

- **Elements:** labels, buttons, toggles, checkboxes, inputs, sliders, dropdowns, segmented controls, progress bars, key pickers, color pickers, dividers, images, videos and 3D viewports
- **Graphs:** a smooth curve that players bend by dragging its points
- **Gradient pickers:** several colors at once, each with its own transparency
- **Layout:** tabs, subtabs, groupboxes, tabboxes, dependency boxes, search and a resizable sidebar
- **Messages:** notifications, toasts, dialogs and a loading screen
- **Themes:** fourteen built in, plus an editor with adjustable glow and custom themes
- **Configs:** save, load and autoload what players have set

## Documentation

Download [docs.html](docs.html) and open it in your browser. It covers every element and option, with previews and code to copy.

Coming from Obsidian? The docs have a page that lists the differences.

## Files

| File | Purpose |
| --- | --- |
| `loader.lua` | Downloads the three files below and connects them |
| `Library.lua` | The library itself |
| `addons/ThemeManager.lua` | Themes and the theme editor |
| `addons/SaveManager.lua` | Saving and loading configs |
| `Example.lua` | A script that uses nearly every element |
| `docs.html` | The documentation |
| `test.lua` | Self-check to run in your executor. How to start it is written at the top of the file |

## Good to know

- Your executor needs `loadstring` and `game:HttpGet`.
- Configs and themes are saved in your executor's workspace folder. Without file functions, they last until you leave the game.
- To host your own copy, fork this repository and change the address in `Repo`. It has to end in `/`.
