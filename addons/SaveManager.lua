--[[ Mercury SaveManager: saves and loads the value of every element as JSON ]]

local HttpService = game:GetService("HttpService")

local SaveManager = {
	Folder = "MercurySettings",
	SubFolder = "",
	Ignore = {},
	Library = nil,
}

--// Dropdowns can hold instances (players, teams). Those are stored by name
local function ToJson(Value)
	return typeof(Value) == "Instance" and Value.Name or Value
end

local function FromJson(Element, Saved)
	for _, Value in Element.Values do
		if typeof(Value) == "Instance" and Value.Name == Saved then
			return Value
		end
	end
	return Saved
end

local ListParser = {
	Save = function(Element)
		if type(Element.Value) ~= "table" then
			return { value = ToJson(Element.Value) }
		end
		local Selected = {}
		for Value in Element.Value do
			table.insert(Selected, ToJson(Value))
		end
		return { value = Selected, multi = true }
	end,
	Load = function(Element, Data)
		if Data.multi then
			local Selected = {}
			for _, Saved in Data.value do
				table.insert(Selected, FromJson(Element, Saved))
			end
			Element:SetValue(Selected)
		else
			Element:SetValue(FromJson(Element, Data.value))
		end
	end,
}

local ValueParser = {
	Save = function(Element)
		return { value = Element.Value }
	end,
	Load = function(Element, Data)
		Element:SetValue(Data.value)
	end,
}

SaveManager.Parser = {
	Toggle = ValueParser,
	Slider = ValueParser,
	Input = ValueParser,
	Dropdown = ListParser,
	Segmented = ListParser,
	ColorPicker = {
		Save = function(Element)
			return { value = Element.Value:ToHex(), transparency = Element.Transparency }
		end,
		Load = function(Element, Data)
			Element:SetValueRGB(Color3.fromHex(Data.value), Data.transparency)
		end,
	},
	GradientPicker = {
		Save = function(Element)
			local Stops = {}
			for Index, Stop in Element.Stops do
				Stops[Index] = { Stop.Position, Stop.Color:ToHex(), Stop.Transparency }
			end
			return { stops = Stops }
		end,
		Load = function(Element, Data)
			local Stops = {}
			for Index, Stop in Data.stops do
				Stops[Index] = { Position = Stop[1], Color = Color3.fromHex(Stop[2]), Transparency = Stop[3] }
			end
			Element:SetStops(Stops)
		end,
	},
	Graph = {
		Save = function(Element)
			local Points = {}
			for Index, Point in Element.Value do
				Points[Index] = { Point.X, Point.Y }
			end
			return { points = Points }
		end,
		Load = function(Element, Data)
			Element:SetValue(Data.points)
		end,
	},
	KeyPicker = {
		Save = function(Element)
			return { key = Element.Value, mode = Element.Mode, modifiers = Element.Modifiers }
		end,
		Load = function(Element, Data)
			Element:SetValue({ Data.key, Data.mode, Data.modifiers })
		end,
	},
}

function SaveManager:SetLibrary(Library)
	self.Library = Library
	self.Files = Library.FileSystem
end

function SaveManager:SetFolder(Folder)
	self.Folder = Folder
end

function SaveManager:SetSubFolder(Folder)
	self.SubFolder = Folder or ""
end

function SaveManager:SetIgnoreIndexes(Indexes)
	for _, Index in Indexes do
		self.Ignore[Index] = true
	end
end

function SaveManager:IgnoreThemeSettings()
	self:SetIgnoreIndexes({
		"BackgroundColor",
		"MainColor",
		"OutlineColor",
		"AccentColor",
		"AccentColor2",
		"FontColor",
		"FontFace",
		"BackgroundImage",
		"GlowStrength",
		"ThemeManager_ThemeList",
		"ThemeManager_CustomThemeList",
		"ThemeManager_CustomThemeName",
	})
end

function SaveManager:SetLoadingOrder(Enabled, Order)
	self.LoadingOrder = Enabled and Order or nil
end

function SaveManager:GetFolder()
	return self.Folder .. "/settings" .. (self.SubFolder ~= "" and "/" .. self.SubFolder or "")
end

function SaveManager:ConfigPath(Name)
	return self:GetFolder() .. "/" .. Name .. ".json"
end

--// Every saveable element as { Idx, Element }
function SaveManager:Collect()
	local Found = {}
	for _, Store in { self.Library.Toggles, self.Library.Options } do
		for Idx, Element in Store do
			if self.Parser[Element.Type] and not self.Ignore[Idx] then
				table.insert(Found, { Idx, Element })
			end
		end
	end
	return Found
end

function SaveManager:Save(Name)
	local Files = self.Files
	local Clean, Problem = Files.CheckName(Name)
	if not Clean then
		return false, Problem
	end
	local Objects = {}
	for _, Pair in self:Collect() do
		local Data = self.Parser[Pair[2].Type].Save(Pair[2])
		Data.idx, Data.type = Pair[1], Pair[2].Type
		table.insert(Objects, Data)
	end
	local Success, Error = pcall(function()
		Files.EnsureFolder(self:GetFolder())
		Files.Write(self:ConfigPath(Clean), HttpService:JSONEncode({ objects = Objects }))
	end)
	return Success, not Success and tostring(Error) or nil
end

function SaveManager:Load(Name)
	local Files = self.Files
	if not Files.CheckName(Name) or not Files.IsFile(self:ConfigPath(Name)) then
		return false, "config does not exist"
	end
	local Success, Data = pcall(function()
		return HttpService:JSONDecode(Files.Read(self:ConfigPath(Name)))
	end)
	if not Success or type(Data) ~= "table" or type(Data.objects) ~= "table" then
		return false, "config file is damaged"
	end

	local Objects = Data.objects
	if self.LoadingOrder then
		local Rank = {}
		for Index, Type in self.LoadingOrder do
			Rank[Type] = Index
		end
		table.sort(Objects, function(A, B)
			return (Rank[A.type] or math.huge) < (Rank[B.type] or math.huge)
		end)
	end

	for _, Saved in Objects do
		local Element = self.Library.Toggles[Saved.idx] or self.Library.Options[Saved.idx]
		-- skip elements that were removed or changed type since the config was saved
		if Element and Element.Type == Saved.type and self.Parser[Saved.type] and not self.Ignore[Saved.idx] then
			-- own thread: a callback that yields must not hold up the other elements
			task.spawn(function()
				local Loaded, Error = pcall(self.Parser[Saved.type].Load, Element, Saved)
				if not Loaded then
					warn(`[Mercury] could not load "{Saved.idx}": {Error}`)
				end
			end)
		end
	end
	return true
end

function SaveManager:Delete(Name)
	local Files = self.Files
	if not Files.CheckName(Name) or not Files.IsFile(self:ConfigPath(Name)) then
		return false, "config does not exist"
	end
	local Success, Error = pcall(Files.Delete, self:ConfigPath(Name))
	return Success, not Success and tostring(Error) or nil
end

function SaveManager:RefreshConfigList()
	return self.Files.ListJson(self:GetFolder())
end

function SaveManager:AutoloadPath()
	return self:GetFolder() .. "/autoload.txt"
end

function SaveManager:GetAutoloadConfig()
	local Path = self:AutoloadPath()
	return self.Files.IsFile(Path) and self.Files.Read(Path) or "none"
end

function SaveManager:SaveAutoloadConfig(Name)
	if not self.Files.CheckName(Name) or not self.Files.IsFile(self:ConfigPath(Name)) then
		return false, "config does not exist"
	end
	local Success, Error = pcall(self.Files.Write, self:AutoloadPath(), Name)
	return Success, not Success and tostring(Error) or nil
end

function SaveManager:DeleteAutoLoadConfig()
	if self.Files.IsFile(self:AutoloadPath()) then
		local Success, Error = pcall(self.Files.Delete, self:AutoloadPath())
		return Success, not Success and tostring(Error) or nil
	end
	return true
end

function SaveManager:LoadAutoloadConfig()
	local Name = self:GetAutoloadConfig()
	if Name == "none" then
		return
	end
	local Success, Problem = self:Load(Name)
	if Success then
		self.Library:Toast("Loaded config " .. Name, "Success")
	else
		self.Library:Notify({ Title = "Autoload failed", Description = Name .. ": " .. Problem, Icon = "circle-x", IconColor = "RedColor" })
	end
end

function SaveManager:BuildConfigSection(Tab, Icon)
	local Library = self.Library
	assert(Library, "SaveManager: call SetLibrary first")
	local Options = Library.Options
	local Section = Tab:AddRightGroupbox("Configuration", Icon or "save")

	local AutoloadLabel
	local function Refresh()
		Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
		AutoloadLabel:SetText("Autoload: " .. self:GetAutoloadConfig())
	end
	local function Report(Success, Problem, Message)
		if Success then
			Library:Toast(Message, "Success")
		else
			Library:Toast("Config: " .. tostring(Problem), "Error")
		end
		Refresh()
	end
	local function WithSelected(Action, Verb)
		return function()
			local Name = Options.SaveManager_ConfigList.Value
			if Name then
				local Success, Problem = Action(self, Name)
				Report(Success, Problem, Verb .. " " .. Name)
			else
				Library:Toast("Select a config first", "Warning")
			end
		end
	end

	Section:AddInput("SaveManager_ConfigName", { Text = "Name", Placeholder = "My config" })
	Section:AddButton("Create config", function()
		local Name = Options.SaveManager_ConfigName.Value
		local Success, Problem = self:Save(Name)
		Report(Success, Problem, "Created " .. Name)
	end)
	Section:AddDivider()
	Section:AddDropdown("SaveManager_ConfigList", { Text = "Configs", Values = self:RefreshConfigList(), AllowNull = true })
	Section:AddButton("Load", WithSelected(self.Load, "Loaded")):AddButton("Overwrite", WithSelected(self.Save, "Saved"))
	Section:AddButton("Refresh", Refresh):AddButton({ Text = "Delete", DoubleClick = true, Risky = true, Func = WithSelected(self.Delete, "Deleted") })
	Section:AddDivider()
	AutoloadLabel = Section:AddLabel("Autoload: " .. self:GetAutoloadConfig())
	Section:AddButton("Autoload selected", WithSelected(self.SaveAutoloadConfig, "Autoload set to")):AddButton("Clear", function()
		local Success, Problem = self:DeleteAutoLoadConfig()
		Report(Success, Problem, "Autoload cleared")
	end)
	if not self.Files.Persistent then
		Section:AddLabel("No file access here: configs last until you leave.", true)
	end
	self:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName" })
end

return SaveManager
