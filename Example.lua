--[[ Mercury example: shows every element ]]

local Repo = "https://raw.githubusercontent.com/crypticww/mercury-lib/main/"
local Library, ThemeManager, SaveManager = loadstring(game:HttpGet(Repo .. "loader.lua"))(Repo)

local Options, Toggles = Library.Options, Library.Toggles

local Window = Library:CreateWindow({
	Title = "Mercury",
	Footer = "Example, version " .. Library.Version,
	ToggleKeybind = Enum.KeyCode.RightControl,
	EnableSidebarResize = true,
	Snapping = true,
})

local Tabs = {
	Elements = Window:AddTab({ Name = "Elements", Description = "Toggles, sliders, inputs", Icon = "sliders-horizontal" }),
	Curves = Window:AddTab({ Name = "Curves", Description = "Graphs and gradients", Icon = "chart-line" }),
	Media = Window:AddTab({ Name = "Media", Description = "Images and 3D", Icon = "image" }),
	Layout = Window:AddTab({ Name = "Layout", Description = "Tabboxes and subtabs", Icon = "layout-dashboard", SubTabs = true }),
	Feedback = Window:AddTab({ Name = "Feedback", Description = "Messages and dialogs", Icon = "bell" }),
	Key = Window:AddKeyTab({ Name = "Key system", Description = "Ask for a key", Icon = "key" }),
	Settings = Window:AddTab({ Name = "Settings", Description = "Theme and configs", Icon = "settings" }),
}

--// Elements \\--
local Basics = Tabs.Elements:AddLeftGroupbox("Basics", "boxes")

Basics:AddToggle("Shadows", {
	Text = "Shadows",
	Default = true,
	Tooltip = "Draws shadows under objects",
	Callback = function(Value)
		print("Shadows:", Value)
	end,
}):AddColorPicker("ShadowColor", { Default = Color3.fromRGB(112, 146, 255), Title = "Shadow color", Transparency = 0.2 })

local Minimap = Basics:AddToggle("Minimap", { Text = "Minimap" })
Minimap:AddKeyPicker("MinimapKey", { Default = "M", Text = "Minimap", Mode = "Toggle", SyncToggleState = true })
Minimap:AddSettings():AddSlider("MinimapSize", { Text = "Size", Default = 180, Min = 100, Max = 400, Suffix = "px" })

Basics:AddCheckbox("ShowNames", { Text = "Show names", Default = true })
Basics:AddToggle("Locked", { Text = "Unavailable option", Disabled = true, DisabledTooltip = "This option is turned off" })
Basics:AddToggle("Reset", { Text = "Reset on leave", Risky = true })

Basics:AddDivider("Dependencies")
Basics:AddToggle("Music", { Text = "Music", Default = true })
local MusicBox = Basics:AddDependencyBox()
MusicBox:AddSlider("Volume", { Text = "Volume", Default = 60, Min = 0, Max = 100, Suffix = "%", HideMax = true })
MusicBox:AddDropdown("Track", { Text = "Track", Values = { "Tide", "Orbit", "Ember" }, Default = "Tide" })
MusicBox:SetupDependencies({ { Toggles.Music, true } })

local Buttons = Tabs.Elements:AddLeftGroupbox("Buttons", "cursor")
Buttons:AddButton({
	Text = "Primary action",
	Icon = "play",
	Tooltip = "Runs the action",
	Func = function()
		Library:Toast("Action started", "Success")
	end,
}):AddButton("Second", function()
	Library:Toast("Second button")
end)
Buttons:AddButton({
	Text = "Clear data",
	Risky = true,
	DoubleClick = true,
	Func = function()
		Library:Toast("Data cleared", "Warning")
	end,
})
Buttons:AddLabel("Labels support <b>rich</b> <font color='#7092ff'>text</font> and wrap when you ask them to.", true)

local Values = Tabs.Elements:AddRightGroupbox("Values", "sliders")
Values:AddSlider("FieldOfView", { Text = "Field of view", Default = 70, Min = 40, Max = 120, Suffix = "°" })
Values:AddSlider("Speed", { Text = "Speed", Default = 1.5, Min = 0, Max = 4, Rounding = 1, Suffix = "x", Compact = true })
Values:AddInput("DisplayName", { Text = "Display name", Placeholder = "Type a name", MaxLength = 20 })
Values:AddInput("Amount", { Text = "Amount", Default = "100", Numeric = true, Finished = true, Tooltip = "Press Enter to apply" })
Values:AddSegmented("Quality", { Text = "Quality", Values = { "Low", "Medium", "High" }, Default = "High" })
Values:AddProgressBar("Progress", { Text = "Progress", Default = 64 })

local Lists = Tabs.Elements:AddRightGroupbox("Dropdowns", "list")
Lists:AddDropdown("Weather", { Text = "Weather", Values = { "Clear", "Rain", "Fog", "Snow" }, Default = 1 })
Lists:AddDropdown("Layers", {
	Text = "Visible layers",
	Values = { "Terrain", "Buildings", Library:DropdownDivider("Characters"), "Players", "Pets", "Vehicles" },
	Default = { "Terrain", "Players" },
	Multi = true,
	Searchable = true,
	DisabledValues = { "Pets" },
})
Lists:AddDropdown("Spectate", { Text = "Player", SpecialType = "Player", EnablePlayerImages = true, AllowNull = true })

--// Curves and gradients \\--
local Smoothing = Tabs.Curves:AddLeftGroupbox("Smoothing", "chart-line")
local Summary
local function Describe()
	Summary:SetText(string.format("At half distance, the camera moves at %.0f%% speed.", Options.SmoothingCurve:GetValueAt(50)))
end
Smoothing:AddGraph("SmoothingCurve", {
	Text = "Camera smoothing",
	Tooltip = "Drag points. Click to add one, right click to remove it",
	MaxX = 100,
	MaxY = 100,
	Rounding = 0,
	Default = { { 0, 15 }, { 25, 25 }, { 50, 61 }, { 75, 50 }, { 100, 95 } },
	Callback = Describe,
})
Summary = Smoothing:AddLabel("", true)
Describe()

local Colors = Tabs.Curves:AddRightGroupbox("Gradients", "palette")
local Sample = Instance.new("Frame")
Sample.Size = UDim2.fromScale(1, 1)
Sample.BackgroundColor3 = Color3.new(1, 1, 1)
Sample.BorderSizePixel = 0
Instance.new("UICorner").Parent = Sample
local Look = Instance.new("UIGradient")
Look.Parent = Sample
Colors:AddUIPassthrough("GradientSample", { Instance = Sample, Height = 70 })
Colors:AddToggle("Outline", { Text = "Outline", Default = true }):AddGradientPicker("OutlineGradient", {
	Title = "Outline gradient",
	Default = { Color3.fromHex("ff5f8f"), Color3.fromHex("8f6bff"), Color3.fromHex("4fd8ff") },
	Callback = function(Colors, Transparency)
		Look.Color, Look.Transparency = Colors, Transparency
	end,
})
Look.Color = Options.OutlineGradient.Value
Colors:AddLabel("Fill"):AddColorPicker("FillColor", { Default = Color3.fromHex("8f6bff"), Transparency = 0.4 })

--// Media \\--
local Pictures = Tabs.Media:AddLeftGroupbox("Image", "image")
Pictures:AddImage("Picture", { Image = "rbxthumb://type=AvatarHeadShot&id=1&w=150&h=150", Height = 150 })

local Model = Instance.new("Part")
Model.Size = Vector3.new(4, 4, 4)
Model.Color = Color3.fromRGB(112, 146, 255)
Model.Material = Enum.Material.Metal
local Preview = Tabs.Media:AddRightGroupbox("3D preview", "cube")
Preview:AddViewport("ModelView", { Object = Model, Interactive = true, Height = 150 })
Preview:AddLabel("Drag to rotate, scroll to zoom.", true)
Preview:AddButton("Rotate", function()
	Options.ModelView:Rotate(45)
end):AddButton("Reset view", function()
	Options.ModelView:Focus()
end)

local Custom = Instance.new("TextLabel")
Custom.Size = UDim2.fromScale(1, 1)
Custom.BackgroundTransparency = 1
Custom.Text = "Your own GUI object"
Custom.TextSize = 15
Custom.FontFace = Library.Scheme.Font
Custom.TextColor3 = Library.Scheme.FontColor
Tabs.Media:AddLeftGroupbox("UI passthrough", "layout-grid"):AddUIPassthrough("OwnGui", { Instance = Custom, Height = 40 })

--// Layout \\--
local Boxes = Tabs.Layout:AddSubTab("Tabboxes", "layers")
local Panels = Tabs.Layout:AddSubTab("Groupboxes", "box")

local Tabbox = Boxes:AddLeftTabbox()
local Camera = Tabbox:AddTab("Camera", "camera")
Camera:AddSlider("Sensitivity", { Text = "Sensitivity", Default = 50, Min = 1, Max = 100 })
Camera:AddToggle("InvertY", { Text = "Invert Y axis" })
local Audio = Tabbox:AddTab("Audio", "volume-2")
Audio:AddSlider("Master", { Text = "Master volume", Default = 80, Min = 0, Max = 100, Suffix = "%" })
local Nested = Boxes:AddRightGroupbox("Nested tabbox", "layers"):AddTabbox()
Nested:AddTab(nil, "sun"):AddLabel("Day settings")
Nested:AddTab(nil, "moon"):AddLabel("Night settings")

Panels:AddGroupbox({ Side = "Left", Name = "Pop out", Description = "Use the icon to undock this panel", IconName = "external-link", PopOut = true, PopOutWidth = 260 })
	:AddToggle("KeepOpen", { Text = "Stays open with the window hidden", Default = true })
local Long = Panels:AddGroupbox({ Side = "Right", Name = "Limited height", MaxHeight = 160 })
for Index = 1, 12 do
	Long:AddLabel("Row " .. Index)
end

--// Feedback \\--
local Messages = Tabs.Feedback:AddLeftGroupbox("Messages", "bell")
Messages:AddButton("Notification", function()
	Library:Notify({ Title = "Update ready", Description = "Restart to use the new version.", Icon = "info", Time = 5 })
end):AddButton("Progress", function()
	local Notification = Library:Notify({ Title = "Downloading", Description = "0 of 10 files", Steps = 10 })
	for Step = 1, 10 do
		task.wait(0.2)
		Notification:ChangeStep(Step)
		Notification:ChangeDescription(Step .. " of 10 files")
	end
	Notification:Destroy()
end)
for _, Kind in { "Info", "Success", "Warning", "Error" } do
	Messages:AddButton(Kind .. " toast", function()
		Library:Toast("This is a toast: " .. Kind:lower(), Kind)
	end)
end

local Dialogs = Tabs.Feedback:AddRightGroupbox("Dialogs and overlays", "message-square")
Dialogs:AddButton("Open dialog", function()
	local Dialog = Window:AddDialog("DeleteSave", {
		Title = "Delete this save?",
		Description = "You cannot undo this.",
		Icon = "trash",
		OutsideClickDismiss = true,
		FooterButtons = {
			Cancel = { Title = "Cancel", Variant = "Ghost", Order = 1 },
			Delete = {
				Title = "Delete",
				Variant = "Destructive",
				WaitTime = 2,
				Order = 2,
				Callback = function()
					Library:Toast("Save deleted", "Success")
				end,
			},
		},
	})
	Dialog:AddCheckbox("DeleteBackups", { Text = "Also delete backups" })
end)
Dialogs:AddButton("Loading screen", function()
	local Loading = Library:CreateLoading({ Title = "Mercury", TotalSteps = 3 })
	for Step, Text in { "Checking version", "Loading assets", "Preparing interface" } do
		Loading:SetMessage(Text)
		Loading:SetCurrentStep(Step)
		task.wait(0.8)
	end
	Loading:Continue()
end)
Tabs.Feedback:UpdateWarningBox({ Title = "Warning box", Text = "A tab can show a notice above its groupboxes.", IsNormal = true, Visible = true })

--// Key system \\--
Tabs.Key:AddLabel({ Text = "Enter your key to continue. In this example, the key is <b>quicksilver</b>.", DoesWrap = true })
Tabs.Key:AddKeyBox(function(Key)
	if Key == "quicksilver" then
		Library:Toast("Key accepted", "Success")
	else
		Library:Toast("That key is not valid", "Error")
	end
end)

--// Settings \\--
local Menu = Tabs.Settings:AddRightGroupbox("Menu", "wrench")
Menu:AddLabel("Menu key"):AddKeyPicker("MenuKeybind", { Default = "RightControl", NoUI = true, Text = "Menu key" })
Library.ToggleKeybind = Options.MenuKeybind
Menu:AddToggle("KeybindMenuOpen", {
	Text = "Keybind menu",
	Callback = function(Value)
		Library.KeybindFrame.Visible = Value
	end,
})
Menu:AddToggle("CustomCursor", {
	Text = "Custom cursor",
	Callback = function(Value)
		Library.ShowCustomCursor = Value
	end,
})
Menu:AddDropdown("DPIScale", {
	Text = "Interface scale",
	Values = { "75%", "100%", "125%", "150%" },
	Default = "100%",
	Callback = function(Value)
		Library:SetDPIScale(tonumber((Value:gsub("%%", ""))))
	end,
})
local Messages = Tabs.Settings:AddRightGroupbox("Message position", "bell")
Messages:AddSlider("NotifyX", {
	Text = "Notifications, left to right",
	Default = 100,
	Min = 0,
	Max = 100,
	Suffix = "%",
	HideMax = true,
	Callback = function(Value)
		Library:SetNotifyPosition(Value, nil)
	end,
})
Messages:AddSlider("NotifyY", {
	Text = "Notifications, top to bottom",
	Default = 0,
	Min = 0,
	Max = 100,
	Suffix = "%",
	HideMax = true,
	Callback = function(Value)
		Library:SetNotifyPosition(nil, Value)
	end,
})
Messages:AddSlider("ToastX", {
	Text = "Toasts, left to right",
	Default = 50,
	Min = 0,
	Max = 100,
	Suffix = "%",
	HideMax = true,
	Callback = function(Value)
		Library:SetToastPosition(Value, nil)
	end,
})
Messages:AddSlider("ToastY", {
	Text = "Toasts, top to bottom",
	Default = 98,
	Min = 0,
	Max = 100,
	Suffix = "%",
	HideMax = true,
	Callback = function(Value)
		Library:SetToastPosition(nil, Value)
	end,
})
Messages:AddButton({
	Text = "Show both",
	Func = function()
		Library:Notify({ Title = "Notification", Description = "Move the sliders while this is open.", Icon = "bell", Time = 10 })
		Library:Toast("Toast", "Success", 10)
	end,
})
Menu:AddButton({
	Text = "Unload",
	Risky = true,
	DoubleClick = true,
	Func = function()
		Library:Unload()
	end,
})

ThemeManager:SetFolder("MercuryExample")
SaveManager:SetFolder("MercuryExample")
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)
ThemeManager:LoadDefault()
SaveManager:LoadAutoloadConfig()
