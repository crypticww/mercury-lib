--[[ Mercury ThemeManager: built-in themes, custom themes on disk, and the theme editor UI ]]

local HttpService = game:GetService("HttpService")

local ColorKeys = { "BackgroundColor", "MainColor", "OutlineColor", "AccentColor", "AccentColor2", "FontColor" }
local ColorNames = {
	BackgroundColor = "Background",
	MainColor = "Panels",
	OutlineColor = "Outlines",
	AccentColor = "Accent",
	AccentColor2 = "Accent, gradient end",
	FontColor = "Text",
}

local function Theme(Background, Main, Outline, Accent, Accent2, Text)
	return {
		BackgroundColor = Background,
		MainColor = Main,
		OutlineColor = Outline,
		AccentColor = Accent,
		AccentColor2 = Accent2,
		FontColor = Text,
	}
end

local ThemeManager = {
	Folder = "MercurySettings",
	Library = nil,
	BuiltInThemes = {
		["Mercury"] = Theme("0c0d11", "13151b", "242832", "7092ff", "d6e0fa", "eaedf4"),
		["Afterglow"] = Theme("0d0a0d", "161016", "2c1f2b", "ff6f91", "8f4bd8", "f5ecf2"),
		["Cobalt"] = Theme("0b0b0d", "121317", "23262e", "2b5cff", "4c8dff", "f2f4f8"),
		["Ultraviolet"] = Theme("09070d", "120e19", "281f38", "a12bff", "d86bff", "f1ebf8"),
		["Ember"] = Theme("100b09", "19120f", "33241d", "ff6a3d", "ffc06a", "f7ede8"),
		["Verdigris"] = Theme("080e0d", "0f1817", "1d302d", "2fbfa0", "a4ecc9", "e6f2ee"),
		["Paper"] = Theme("eceef2", "ffffff", "d3d8e1", "3d63e0", "7c9cff", "1b1f29"),
		["Dracula"] = Theme("1e1f29", "282a36", "44475a", "bd93f9", "ff79c6", "f8f8f2"),
		["Nord"] = Theme("2e3440", "3b4252", "4c566a", "88c0d0", "8fbcbb", "eceff4"),
		["Catppuccin"] = Theme("181825", "1e1e2e", "313244", "cba6f7", "f5c2e7", "cdd6f4"),
		["Tokyo Night"] = Theme("16161e", "1a1b26", "2f334d", "7aa2f7", "bb9af7", "c0caf5"),
		["Gruvbox"] = Theme("1d2021", "282828", "3c3836", "fe8019", "fabd2f", "ebdbb2"),
		["Rose Pine"] = Theme("191724", "1f1d2e", "312e45", "ebbcba", "c4a7e7", "e0def4"),
		["Monokai"] = Theme("1e1f1c", "272822", "3e3d32", "f92672", "fd971f", "f8f8f2"),
	},
	DefaultTheme = "Mercury",
	Fonts = {
		"BuilderSansMedium",
		"Gotham",
		"GothamMedium",
		"Roboto",
		"SourceSansSemibold",
		"Ubuntu",
		"Nunito",
		"TitilliumWeb",
		"Jura",
		"Code",
		"RobotoMono",
		"Michroma",
	},
}

function ThemeManager:SetLibrary(Library)
	self.Library = Library
	self.Files = Library.FileSystem
end

function ThemeManager:SetFolder(Folder)
	self.Folder = Folder
end

function ThemeManager:ThemePath(Name)
	return self.Folder .. "/themes/" .. Name .. ".json"
end

--// Colors may be Color3 or hex. Unknown or broken entries are skipped
function ThemeManager:ApplyData(Data)
	local Library = self.Library
	local Options = Library.Options
	for _, Key in ColorKeys do
		local Value = Data[Key]
		if Value == nil and Key == "AccentColor2" then
			Value = Data.AccentColor
		end
		if type(Value) == "string" then
			local Success, Color = pcall(Color3.fromHex, Value)
			Value = Success and Color or nil
		end
		if typeof(Value) == "Color3" then
			Library.Scheme[Key] = Value
		end
	end

	local FontName = Data.FontFace
	if typeof(FontName) == "EnumItem" then
		FontName = FontName.Name
	end
	if type(FontName) == "string" and pcall(function()
		return Enum.Font[FontName]
	end) then
		Library:SetFont(Enum.Font[FontName])
		self.FontName = FontName
	end
	if type(Data.BackgroundImage) == "string" and Library.Window then
		self.BackgroundImage = Data.BackgroundImage
		Library.Window:SetBackgroundImage(Data.BackgroundImage)
	end
	if type(Data.Glow) == "number" then
		Library:SetGlow(Data.Glow)
	end
	Library:UpdateColorsUsingRegistry()

	-- show the new values in the editor without applying them a second time
	self.Loading = true
	for _, Key in ColorKeys do
		if Options[Key] then
			Options[Key]:SetValueRGB(Library.Scheme[Key])
		end
	end
	if Options.GlowStrength then
		Options.GlowStrength:SetValue(Library.Glow * 100)
	end
	if Options.FontFace and self.FontName then
		Options.FontFace:SetValue(self.FontName)
	end
	if Options.BackgroundImage then
		Options.BackgroundImage:SetValue(self.BackgroundImage or "")
	end
	self.Loading = false
end

function ThemeManager:ApplyTheme(Name)
	local Data = self:GetCustomTheme(Name) or self.BuiltInThemes[Name]
	if not Data then
		return false, "theme does not exist"
	end
	self:ApplyData(Data)
	return true
end

function ThemeManager:ThemeUpdate()
	if self.Loading then
		return
	end
	local Library = self.Library
	for _, Key in ColorKeys do
		if Library.Options[Key] then
			Library.Scheme[Key] = Library.Options[Key].Value
		end
	end
	Library:UpdateColorsUsingRegistry()
end

function ThemeManager:GetCustomTheme(Name)
	local Files = self.Files
	if not Files.CheckName(Name) or not Files.IsFile(self:ThemePath(Name)) then
		return nil
	end
	local Success, Data = pcall(function()
		return HttpService:JSONDecode(Files.Read(self:ThemePath(Name)))
	end)
	return Success and type(Data) == "table" and Data or nil
end

function ThemeManager:SaveCustomTheme(Name)
	local Files = self.Files
	local Clean, Problem = Files.CheckName(Name)
	if not Clean then
		return false, Problem
	end
	local Data = { FontFace = self.FontName, BackgroundImage = self.BackgroundImage, Glow = self.Library.Glow }
	for _, Key in ColorKeys do
		Data[Key] = self.Library.Scheme[Key]:ToHex()
	end
	local Success, Error = pcall(function()
		Files.EnsureFolder(self.Folder .. "/themes")
		Files.Write(self:ThemePath(Clean), HttpService:JSONEncode(Data))
	end)
	return Success, not Success and tostring(Error) or nil
end

function ThemeManager:Delete(Name)
	local Files = self.Files
	if not Files.CheckName(Name) or not Files.IsFile(self:ThemePath(Name)) then
		return false, "theme does not exist"
	end
	local Success, Error = pcall(Files.Delete, self:ThemePath(Name))
	return Success, not Success and tostring(Error) or nil
end

function ThemeManager:ReloadCustomThemes()
	return self.Files.ListJson(self.Folder .. "/themes")
end

function ThemeManager:SaveDefault(Name)
	self.Files.EnsureFolder(self.Folder .. "/themes")
	self.Files.Write(self.Folder .. "/themes/default.txt", Name)
end

function ThemeManager:LoadDefault()
	local Path = self.Folder .. "/themes/default.txt"
	local Name = self.Files.IsFile(Path) and self.Files.Read(Path) or self.DefaultTheme
	if not self:ApplyTheme(Name) then
		self:ApplyTheme(self.DefaultTheme)
		return
	end
	local List = self.Library.Options.ThemeManager_ThemeList
	if List and self.BuiltInThemes[Name] then
		List:SetValue(Name)
	end
end

function ThemeManager:SetDefaultTheme(Data)
	local Merged = table.clone(self.BuiltInThemes[self.DefaultTheme])
	for Key, Value in Data do
		Merged[Key] = Value
	end
	self.BuiltInThemes["Default"] = Merged
	self.DefaultTheme = "Default"
end

function ThemeManager:CreateThemeManager(Groupbox)
	local Library = self.Library
	local Options = Library.Options
	assert(Library, "ThemeManager: call SetLibrary first")

	local function Report(Success, Problem, Message)
		if Success then
			Library:Toast(Message, "Success")
		else
			Library:Toast("Theme: " .. tostring(Problem), "Error")
		end
	end

	for _, Key in ColorKeys do
		Groupbox:AddLabel(ColorNames[Key]):AddColorPicker(Key, {
			Default = Library.Scheme[Key],
			Title = ColorNames[Key],
			Transparency = false,
			Callback = function()
				self:ThemeUpdate()
			end,
		})
	end
	Groupbox:AddSlider("GlowStrength", {
		Text = "Glow",
		Default = Library.Glow * 100,
		Min = 0,
		Max = 100,
		Suffix = "%",
		HideMax = true,
		Callback = function(Value)
			if not self.Loading then
				Library:SetGlow(Value / 100)
			end
		end,
	})
	Groupbox:AddDropdown("FontFace", {
		Text = "Font",
		Values = self.Fonts,
		Default = self.FontName or "BuilderSansMedium",
		Callback = function(Name)
			if not self.Loading then
				self.FontName = Name
				Library:SetFont(Enum.Font[Name])
			end
		end,
	})
	Groupbox:AddInput("BackgroundImage", {
		Text = "Background image",
		Placeholder = "rbxassetid://",
		Finished = true,
		Callback = function(Source)
			if not self.Loading and Library.Window then
				self.BackgroundImage = Source
				Library.Window:SetBackgroundImage(Source)
			end
		end,
	})

	local Names = {}
	for Name in self.BuiltInThemes do
		if Name ~= self.DefaultTheme then
			table.insert(Names, Name)
		end
	end
	table.sort(Names)
	table.insert(Names, 1, self.DefaultTheme)

	Groupbox:AddDivider()
	Groupbox:AddDropdown("ThemeManager_ThemeList", {
		Text = "Theme",
		Values = Names,
		Default = 1,
		Searchable = true,
		Callback = function(Name)
			self:ApplyData(self.BuiltInThemes[Name])
		end,
	})
	Groupbox:AddButton("Set as default", function()
		self:SaveDefault(Options.ThemeManager_ThemeList.Value)
		Library:Toast(Options.ThemeManager_ThemeList.Value .. " loads on start", "Success")
	end)

	Groupbox:AddDivider("Custom themes")
	Groupbox:AddInput("ThemeManager_CustomThemeName", { Text = "Name", Placeholder = "My theme" })
	Groupbox:AddDropdown("ThemeManager_CustomThemeList", { Text = "Saved themes", Values = self:ReloadCustomThemes(), AllowNull = true })
	local function Refresh()
		Options.ThemeManager_CustomThemeList:SetValues(self:ReloadCustomThemes())
	end
	local function WithSelected(Action)
		return function()
			local Name = Options.ThemeManager_CustomThemeList.Value
			if Name then
				Action(Name)
			else
				Library:Toast("Select a saved theme first", "Warning")
			end
		end
	end

	Groupbox:AddButton("Save", function()
		local Name = Options.ThemeManager_CustomThemeName.Value
		local Success, Problem = self:SaveCustomTheme(Name)
		Report(Success, Problem, "Saved " .. Name)
		Refresh()
	end):AddButton("Load", WithSelected(function(Name)
		local Success, Problem = self:ApplyTheme(Name)
		Report(Success, Problem, "Loaded " .. Name)
	end))
	Groupbox:AddButton("Overwrite", WithSelected(function(Name)
		local Success, Problem = self:SaveCustomTheme(Name)
		Report(Success, Problem, "Saved " .. Name)
	end)):AddButton({ Text = "Delete", DoubleClick = true, Risky = true, Func = WithSelected(function(Name)
		local Success, Problem = self:Delete(Name)
		Report(Success, Problem, "Deleted " .. Name)
		Refresh()
	end) })
	Groupbox:AddButton("Default from saved", WithSelected(function(Name)
		self:SaveDefault(Name)
		Library:Toast(Name .. " loads on start", "Success")
	end)):AddButton("Refresh", Refresh)
end

function ThemeManager:CreateGroupBox(Tab, Icon)
	return Tab:AddLeftGroupbox("Themes", Icon or "palette")
end

function ThemeManager:ApplyToTab(Tab, Icon)
	self:CreateThemeManager(self:CreateGroupBox(Tab, Icon))
end

function ThemeManager:ApplyToGroupbox(Groupbox)
	self:CreateThemeManager(Groupbox)
end

return ThemeManager
