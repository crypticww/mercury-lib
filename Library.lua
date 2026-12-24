--[[
	Mercury - a Roblox UI library
	Runs in executors. Load it with loader.lua.
	Documentation: docs.html
]]

local cloneref = cloneref or function(Instance)
	return Instance
end
local function Service(Name)
	return cloneref(game:GetService(Name))
end

local CoreGui = Service("CoreGui")
local GuiService = Service("GuiService")
local Players = Service("Players")
local RunService = Service("RunService")
local SoundService = Service("SoundService")
local Teams = Service("Teams")
local TextService = Service("TextService")
local TweenService = Service("TweenService")
local UserInputService = Service("UserInputService")

local LocalPlayer = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() or Players.LocalPlayer

local ICON_FONT = "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local Library = {
	Version = "1.0.0",

	Options = {},
	Toggles = {},
	Labels = {},
	Buttons = {},
	Dialogs = {},
	Tabs = {},
	KeyPickers = {},

	Registry = {},
	Signals = {},
	UnloadCallbacks = {},
	Containers = {},
	Scales = {},

	Toggled = false,
	Unloaded = false,
	ForceCheckbox = false,
	NotifyOnError = false,
	CantDragForced = false,
	NotifyPosition = Vector2.new(100, 0),
	ToastPosition = Vector2.new(50, 98),
	ShowCustomCursor = false,
	UnlockMouse = true,
	ShowToggleFrameInKeybinds = true,
	ToggleKeybind = Enum.KeyCode.RightControl,
	IsMobile = UserInputService.PreferredInput == Enum.PreferredInput.Touch,

	DPIScale = 1,
	CornerRadius = 8,
	Glow = 0.3,
	Glows = {},
	SearchText = "",

	Animations = {
		ToggleWindow = true,
		TabSwitch = true,
		Groupbox = true,
		Dropdown = true,
		KeyPicker = true,
		ColorPicker = true,
	},
	TabTransitionTime = 0.22,
	TabSwipeOffset = 14,
	TabSwipeFrom = "bottom",

	Scheme = {
		BackgroundColor = Color3.fromRGB(12, 13, 17),
		MainColor = Color3.fromRGB(19, 21, 27),
		OutlineColor = Color3.fromRGB(36, 40, 50),
		AccentColor = Color3.fromRGB(112, 146, 255),
		AccentColor2 = Color3.fromRGB(214, 224, 250),
		FontColor = Color3.fromRGB(234, 237, 244),
		RedColor = Color3.fromRGB(255, 96, 112),
		GreenColor = Color3.fromRGB(84, 214, 156),
		YellowColor = Color3.fromRGB(255, 196, 84),
		Font = Font.fromEnum(Enum.Font.BuilderSansMedium),
	},
}

local Options, Toggles = Library.Options, Library.Toggles

--// Theme values that are computed from the scheme, usable anywhere a scheme key is \\--
local Derived = {
	MutedColor = function(Scheme)
		return Scheme.FontColor:Lerp(Scheme.BackgroundColor, 0.4)
	end,
	FaintColor = function(Scheme)
		return Scheme.FontColor:Lerp(Scheme.BackgroundColor, 0.66)
	end,
	FieldColor = function(Scheme)
		return Scheme.MainColor:Lerp(Scheme.FontColor, 0.05)
	end,
	HoverColor = function(Scheme)
		return Scheme.MainColor:Lerp(Scheme.FontColor, 0.11)
	end,
	AccentGradient = function(Scheme)
		return ColorSequence.new(Scheme.AccentColor, Scheme.AccentColor2 or Scheme.AccentColor)
	end,
	-- panel outlines: lit by the accent at the top, plain further down
	EdgeGradient = function(Scheme)
		local Lit = Scheme.OutlineColor:Lerp(Scheme.AccentColor, 0.65 * Library.Glow)
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, Lit),
			ColorSequenceKeypoint.new(0.45, Scheme.OutlineColor),
			ColorSequenceKeypoint.new(1, Scheme.OutlineColor),
		})
	end,
	OnAccentColor = function(Scheme)
		local Mid = Scheme.AccentColor:Lerp(Scheme.AccentColor2 or Scheme.AccentColor, 0.5)
		return (Mid.R * 0.299 + Mid.G * 0.587 + Mid.B * 0.114) > 0.55 and Scheme.BackgroundColor or WHITE
	end,
	BoldFont = function(Scheme)
		return Font.new(Scheme.Font.Family, Enum.FontWeight.Bold)
	end,
	Corner = function()
		return UDim.new(0, Library.CornerRadius)
	end,
	SmallCorner = function()
		return UDim.new(0, math.max(Library.CornerRadius - 2, 0))
	end,
}

local ThemedProperties = {
	BackgroundColor3 = true,
	TextColor3 = true,
	ImageColor3 = true,
	PlaceholderColor3 = true,
	ScrollBarImageColor3 = true,
	Color = true,
	FontFace = true,
	CornerRadius = true,
}

local ClassDefaults = {
	Frame = { BorderSizePixel = 0 },
	CanvasGroup = { BorderSizePixel = 0 },
	ScrollingFrame = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = "OutlineColor",
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
	},
	TextLabel = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		FontFace = "Font",
		TextColor3 = "FontColor",
		TextSize = 15,
		RichText = true,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
	},
	TextButton = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		FontFace = "Font",
		TextColor3 = "FontColor",
		TextSize = 15,
		RichText = true,
		Text = "",
	},
	TextBox = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		FontFace = "Font",
		TextColor3 = "FontColor",
		PlaceholderColor3 = "FaintColor",
		TextSize = 15,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
	},
	ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
	ImageButton = { BorderSizePixel = 0, BackgroundTransparency = 1, AutoButtonColor = false },
	UIListLayout = { SortOrder = Enum.SortOrder.LayoutOrder },
	UIStroke = { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = "OutlineColor" },
	UICorner = { CornerRadius = "Corner" },
}

--// Instance helpers \\--
local function ThemeValue(Key)
	if type(Key) == "function" then
		return Key(Library.Scheme)
	elseif type(Key) ~= "string" then
		return Key
	end
	local Compute = Derived[Key]
	if Compute then
		return Compute(Library.Scheme)
	end
	return Library.Scheme[Key]
end

local function Tween(Inst, Goal, Time, Style, Direction)
	if GuiService.ReducedMotionEnabled then
		Time = 0
	end
	local Info = TweenInfo.new(Time or 0.15, Style or Enum.EasingStyle.Quint, Direction or Enum.EasingDirection.Out)
	local Playing = TweenService:Create(Inst, Info, Goal)
	Playing:Play()
	return Playing
end

--// Sets properties and remembers the theme keys, so a theme change repaints them
local function Paint(Inst, Properties, Time)
	local Entry = Library.Registry[Inst]
	if not Entry then
		Entry = {}
		Library.Registry[Inst] = Entry
		Inst.Destroying:Once(function()
			Library.Registry[Inst] = nil
		end)
	end

	local Goal, Changed = {}, not Time
	for Property, Key in Properties do
		local Themed = (type(Key) == "string" or type(Key) == "function") and Key or nil
		Changed = Changed or Themed == nil or Entry[Property] ~= Themed
		Entry[Property] = Themed
		Goal[Property] = ThemeValue(Key)
	end

	if not Changed then
		return -- already there, or on its way
	elseif Time then
		Tween(Inst, Goal, Time).Completed:Once(function(State)
			-- the theme can change while the tween runs
			if State == Enum.PlaybackState.Completed then
				for Property in Goal do
					if Entry[Property] then
						Inst[Property] = ThemeValue(Entry[Property])
					end
				end
			end
		end)
	else
		for Property, Value in Goal do
			Inst[Property] = Value
		end
	end
end

local function New(Class, Properties)
	local Inst = Instance.new(Class)
	local Themed

	local function Apply(Source)
		for Property, Value in Source do
			if Property == "Parent" then
				continue
			elseif ThemedProperties[Property] and (type(Value) == "string" or type(Value) == "function") then
				Themed = Themed or {}
				Themed[Property] = Value
			else
				if Themed then
					Themed[Property] = nil
				end
				Inst[Property] = Value
			end
		end
	end

	if ClassDefaults[Class] then
		Apply(ClassDefaults[Class])
	end
	Apply(Properties)
	if Themed then
		Paint(Inst, Themed)
	end
	Inst.Parent = Properties.Parent
	return Inst
end

--// A panel. It is a button because only buttons stop clicks from reaching what is behind them
local function Surface(Properties)
	Properties.BackgroundTransparency = 0
	Properties.Selectable = false
	return New("TextButton", Properties)
end

--// AutomaticSize goes stale in deep trees, so tall containers follow their layout directly
local function Follow(Layout, GetScale, Apply)
	local function Update()
		Apply(math.ceil(Layout.AbsoluteContentSize.Y / GetScale() - 0.05))
	end
	Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(Update)
	Update()
	return Update
end

local function WindowScale()
	return Library.WindowScale and Library.WindowScale.Scale or Library.DPIScale
end

local function Corner(Parent, Radius)
	return New("UICorner", { CornerRadius = Radius or "Corner", Parent = Parent })
end

local function Stroke(Parent, Color)
	return New("UIStroke", { Color = Color or "OutlineColor", Parent = Parent })
end

local function Pad(Parent, Left, Top, Right, Bottom)
	return New("UIPadding", {
		PaddingLeft = UDim.new(0, Left),
		PaddingTop = UDim.new(0, Top or Left),
		PaddingRight = UDim.new(0, Right or Left),
		PaddingBottom = UDim.new(0, Bottom or Top or Left),
		Parent = Parent,
	})
end

local function List(Parent, Gap, Horizontal, Extra)
	local Layout = New("UIListLayout", {
		Padding = UDim.new(0, Gap or 0),
		FillDirection = Horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		VerticalAlignment = Horizontal and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top,
	})
	for Property, Value in Extra or {} do
		Layout[Property] = Value
	end
	Layout.Parent = Parent
	return Layout
end

local function Fill(Parent)
	return New("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill, Parent = Parent })
end

local function Gradient(Parent, Rotation)
	return New("UIGradient", { Color = "AccentGradient", Rotation = Rotation or 0, Parent = Parent })
end

--// Outline of a panel
local function Edge(Parent)
	return New("UIGradient", { Color = "EdgeGradient", Rotation = 90, Parent = Stroke(Parent, WHITE) })
end

--// Applies the strength of a light. Its instance is only created once it is visible
local function ShowLight(Light, Time)
	local Hidden = 1 - Light.Strength * Library.Glow
	if not Light.Inst then
		if Hidden >= 1 then
			return
		end
		Light.Inst = Light.Create()
	end
	if Light.Playing then
		Light.Playing:Cancel()
		Light.Playing = nil
	end
	if Light.Inst:IsA("UIGradient") then
		Light.Inst.Transparency = NumberSequence.new(Hidden)
	elseif Time then
		Light.Playing = Tween(Light.Inst, { Transparency = Hidden }, Time)
	else
		Light.Inst.Transparency = Hidden
	end
end

--// Strength goes from 0 to 1 and is scaled by Library:SetGlow
local function SetLight(Light, Strength, Time)
	if Light.Strength == Strength then
		return
	end
	Light.Strength = Strength
	if not Library.Glows[Light] then
		Library.Glows[Light] = true
		Light.Parent.Destroying:Once(function()
			Library.Glows[Light] = nil
		end)
	end
	ShowLight(Light, Time)
end

--// Light around an element. Without a color it uses the accent gradient. Dress can add to the shadow
local function Glow(Parent, Radius, Strength, Color, Properties, Dress)
	local Light = { Parent = Parent, Strength = 0 }
	function Light.Create()
		local Shadow = New("UIShadow", { BlurRadius = UDim.new(0, Radius), Color = Light.Color or Color or WHITE, Transparency = 1 })
		for Property, Value in Properties or {} do
			Shadow[Property] = Value
		end
		if not Color then
			Gradient(Shadow)
		end
		if Dress then
			Dress(Shadow)
		end
		Shadow.Parent = Parent
		return Shadow
	end
	SetLight(Light, Strength)
	return Light
end

--// Thin bars need a wider light to be seen
local function BarGlow(Bar)
	return Glow(Bar, 14, 0.75, nil, { Spread = UDim2.fromOffset(4, 6) })
end

local function TextGlow(Label, Strength, Color)
	return Glow(Label, 12, Strength, Color or "AccentColor", { Mode = Enum.ApplyShadowMode.Text })
end

local function OnHover(Inst, Callback)
	Inst.MouseEnter:Connect(function()
		Callback(true)
	end)
	Inst.MouseLeave:Connect(function()
		Callback(false)
	end)
end

local function Round(Number, Places)
	local Factor = 10 ^ (Places or 0)
	return math.round(Number * Factor) / Factor
end

local function StripTags(Text)
	return (tostring(Text):gsub("<[^>]+>", ""))
end

local function IsPress(Input)
	return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
end

local function Contains(Inst, Position)
	local Corner1, Size = Inst.AbsolutePosition, Inst.AbsoluteSize
	return Position.X >= Corner1.X
		and Position.X <= Corner1.X + Size.X
		and Position.Y >= Corner1.Y
		and Position.Y <= Corner1.Y + Size.Y
end

--// ScreenGui \\--
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Mercury"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do
	pcall(function()
		ScreenGui.Parent = gethui and gethui() or CoreGui
	end)
	-- without permission for CoreGui this either errors or silently does nothing
	if not ScreenGui.Parent then
		ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end
Library.ScreenGui = ScreenGui

--// AbsolutePosition to a position offset inside the ScreenGui
local function ToScreen(Position)
	return Vector2.new(Position.X, Position.Y) - ScreenGui.AbsolutePosition
end

local function AddScale(Parent)
	local Scale = New("UIScale", { Scale = Library.DPIScale, Parent = Parent })
	Library.Scales[Scale] = true
	Scale.Destroying:Once(function()
		Library.Scales[Scale] = nil
	end)
	return Scale
end

function Library:GiveSignal(Connection)
	table.insert(self.Signals, Connection)
	return Connection
end

--// Runs Move for as long as the press that started on Handle is held
local function OnDrag(Handle, Start, Move, Stop)
	Handle.InputBegan:Connect(function(Input)
		if not IsPress(Input) or Library.Unloaded then
			return
		end
		if Start and Start(Input.Position) == false then
			return
		end

		local Moved, Ended
		Moved = UserInputService.InputChanged:Connect(function(Changed)
			local IsMouse = Input.UserInputType == Enum.UserInputType.MouseButton1
				and Changed.UserInputType == Enum.UserInputType.MouseMovement
			if IsMouse or Changed == Input then
				Move(Changed.Position)
			end
		end)
		Ended = Input.Changed:Connect(function()
			if Input.UserInputState == Enum.UserInputState.End or Input.UserInputState == Enum.UserInputState.Cancel then
				Moved:Disconnect()
				Ended:Disconnect()
				if Stop then
					Stop()
				end
			end
		end)
		Move(Input.Position)
	end)
end

local function SnapAxis(Value, Size, Screen, Snap)
	for _, Target in { Snap.Margin, (Screen - Size) / 2, Screen - Size - Snap.Margin } do
		if math.abs(Value - Target) <= Snap.Distance then
			return Target
		end
	end
	return Value
end

function Library:MakeDraggable(Frame, Handle, CanDrag, Snap)
	local From, Origin
	OnDrag(Handle, function(Position)
		if Library.CantDragForced or (CanDrag and not CanDrag()) then
			return false
		end
		From = Position
		Origin = ToScreen(Frame.AbsolutePosition)
	end, function(Position)
		local Delta = Position - From
		if Delta.Magnitude < 3 then
			return
		end
		local Size, Screen = Frame.AbsoluteSize, ScreenGui.AbsoluteSize
		local X, Y = Origin.X + Delta.X, Origin.Y + Delta.Y
		if Snap and Snap.Enabled then
			X, Y = SnapAxis(X, Size.X, Screen.X, Snap), SnapAxis(Y, Size.Y, Screen.Y, Snap)
		end
		-- keep part of the handle reachable
		X = math.clamp(X, 60 - Size.X, math.max(Screen.X - 60, 0))
		Y = math.clamp(Y, 0, math.max(Screen.Y - 30, 0))
		Frame.Position = UDim2.fromOffset(
			math.round(X + Size.X * Frame.AnchorPoint.X),
			math.round(Y + Size.Y * Frame.AnchorPoint.Y)
		)
	end)
end

--// Callbacks, theme and registry \\--
function Library:SafeCallback(Callback, ...)
	if type(Callback) ~= "function" then
		return
	end
	local Result = table.pack(xpcall(Callback, function(Error)
		local Message = tostring(Error)
		warn("[Mercury] callback error: " .. debug.traceback(Message, 2))
		if Library.NotifyOnError then
			task.defer(Library.Notify, Library, { Title = "Callback error", Description = Message, Icon = "circle-x", IconColor = "RedColor" })
		end
	end, ...))
	if Result[1] then
		return table.unpack(Result, 2, Result.n)
	end
end

function Library:AddToRegistry(Inst, Properties)
	Paint(Inst, Properties)
end

function Library:RemoveFromRegistry(Inst)
	self.Registry[Inst] = nil
end

function Library:UpdateColorsUsingRegistry()
	local Values = {}
	for Inst, Properties in self.Registry do
		for Property, Key in Properties do
			local Value = Values[Key]
			if Value == nil then
				Value = ThemeValue(Key)
				Values[Key] = Value
			end
			if Value ~= nil then
				Inst[Property] = Value
			end
		end
	end
end

function Library:SetFont(NewFont)
	self.Scheme.Font = typeof(NewFont) == "EnumItem" and Font.fromEnum(NewFont) or NewFont
	self:UpdateColorsUsingRegistry()
end

function Library:SetCornerRadius(Radius)
	self.CornerRadius = Radius
	self:UpdateColorsUsingRegistry()
end

function Library:SetGlow(Strength)
	self.Glow = math.clamp(tonumber(Strength) or self.Glow, 0, 1)
	for Light in self.Glows do
		ShowLight(Light)
	end
	self:UpdateColorsUsingRegistry()
end

function Library:SetDPIScale(Percent)
	self.DPIScale = math.clamp(Percent / 100, 0.5, 2)
	for Scale in self.Scales do
		Tween(Scale, { Scale = self.DPIScale }, 0) -- a tween also cancels an opening animation
	end
	if self.Window then
		self.Window:FitScreen()
	end
end

function Library:GetBetterColor(Color, Amount)
	local H, S, V = Color:ToHSV()
	return Color3.fromHSV(H, S, math.clamp(V + Amount, 0, 1))
end

function Library:GetLighterColor(Color)
	return self:GetBetterColor(Color, 0.1)
end

function Library:GetDarkerColor(Color)
	return self:GetBetterColor(Color, -0.1)
end

function Library:GetTextBounds(Text, FontFace, Size, Width)
	local Params = Instance.new("GetTextBoundsParams")
	Params.Text = Text
	Params.Font = FontFace or self.Scheme.Font
	Params.Size = Size or 15
	Params.Width = Width or 10000
	Params.RichText = true
	local Bounds = TextService:GetTextBoundsAsync(Params)
	return Bounds.X, Bounds.Y
end

--// Files: the executor's file functions, or memory only when it has none \\--
do
	local Files, Folders = {}, {}
	local FileSystem = {
		Persistent = (writefile and readfile and isfile and isfolder and makefolder and listfiles and delfile) ~= nil,
	}
	if FileSystem.Persistent then
		FileSystem.Write, FileSystem.Read, FileSystem.IsFile = writefile, readfile, isfile
		FileSystem.IsFolder, FileSystem.MakeFolder = isfolder, makefolder
		FileSystem.List, FileSystem.Delete = listfiles, delfile
	else
		function FileSystem.Write(Path, Content)
			Files[Path] = Content
		end
		function FileSystem.Read(Path)
			return Files[Path]
		end
		function FileSystem.IsFile(Path)
			return Files[Path] ~= nil
		end
		function FileSystem.IsFolder(Path)
			return Folders[Path] == true
		end
		function FileSystem.MakeFolder(Path)
			Folders[Path] = true
		end
		function FileSystem.List(Folder)
			local Found = {}
			for Path in Files do
				if Path:match("^(.*)/[^/]+$") == Folder then
					table.insert(Found, Path)
				end
			end
			return Found
		end
		function FileSystem.Delete(Path)
			Files[Path] = nil
		end
	end

	function FileSystem.EnsureFolder(Path)
		local Current
		for Part in Path:gmatch("[^/]+") do
			Current = Current and (Current .. "/" .. Part) or Part
			if not FileSystem.IsFolder(Current) then
				FileSystem.MakeFolder(Current)
			end
		end
	end

	--// File names in Folder that end in .json, without the extension
	function FileSystem.ListJson(Folder)
		local Names = {}
		if FileSystem.IsFolder(Folder) then
			for _, Path in FileSystem.List(Folder) do
				local Name = Path:match("([^/\\]+)%.json$")
				if Name then
					table.insert(Names, Name)
				end
			end
		end
		table.sort(Names)
		return Names
	end

	--// Names come from a text box, so they must not be able to leave the folder
	function FileSystem.CheckName(Name)
		Name = type(Name) == "string" and Name:match("^%s*(.-)%s*$") or ""
		if Name == "" then
			return nil, "name is empty"
		elseif Name:find('[%c/\\:%*%?"<>|]') or Name:find("^%.") then
			return nil, "name contains characters that are not allowed"
		end
		return Name
	end

	Library.FileSystem = FileSystem
end

--// Images hosted outside Roblox, with an asset id as fallback \\--
do
	local Assets = {}
	local ImageManager = {}

	function ImageManager.DownloadAsset(Name, Force)
		local Asset = Assets[Name]
		if not (Asset and Asset.Url and getcustomasset and Library.FileSystem.Persistent) then
			return false
		end
		if Force or not isfile(Asset.Path) then
			local Success, Content = pcall(game.HttpGet, game, Asset.Url)
			-- executors return a site's error page like a normal download, so check for PNG or JPEG
			if not Success or not (Content:find("^\137PNG") or Content:find("^\255\216")) then
				return false
			end
			Library.FileSystem.EnsureFolder("Mercury/assets")
			writefile(Asset.Path, Content)
		end
		return true
	end

	function ImageManager.AddAsset(Name, AssetId, Url, Force)
		local Safe = Name:gsub("[^%w_%-]", "_")
		Assets[Name] = { Id = AssetId, Url = Url, Path = "Mercury/assets/" .. Safe .. ".png" }
		ImageManager.DownloadAsset(Name, Force)
	end

	function ImageManager.GetAsset(Name)
		local Asset = Assets[Name]
		if not Asset then
			return nil
		end
		if getcustomasset and Library.FileSystem.Persistent and isfile(Asset.Path) then
			local Success, Id = pcall(getcustomasset, Asset.Path)
			if Success then
				return Id
			end
		end
		return Asset.Id and "rbxassetid://" .. tostring(Asset.Id)
	end

	Library.ImageManager = ImageManager
end

--// Icons: Roblox's built-in icon font, addressed by its own names or common Lucide names \\--
local IconAliases = {
	["activity"] = "chart-line",
	["align-left"] = "three-bars-x-aligned-left",
	["app-window"] = "rectangle-window-cursor",
	["arrow-down"] = "arrow-large-down",
	["arrow-left"] = "arrow-large-left",
	["arrow-right"] = "arrow-large-right",
	["arrow-up"] = "arrow-large-up",
	["badge-check"] = "verified-check",
	["bar-chart"] = "chart-three-vertical-bars",
	["bell-off"] = "bell-slash",
	["book"] = "book-closed",
	["bot"] = "studio",
	["box"] = "cube",
	["boxes"] = "three-stacked-squares-tilted",
	["brush"] = "paint-brush",
	["camera"] = "photo-camera",
	["check-circle"] = "circle-check",
	["check-square"] = "square-check",
	["chevron-down"] = "chevron-large-down",
	["chevron-left"] = "chevron-large-left",
	["chevron-right"] = "chevron-large-right",
	["chevron-up"] = "chevron-large-up",
	["circle-alert"] = "triangle-exclamation",
	["circle-help"] = "circle-question",
	["cog"] = "gear",
	["copy"] = "two-stacked-squares",
	["cpu"] = "memory-card",
	["crosshair"] = "crosshairs",
	["dollar-sign"] = "circle-dollar-sign",
	["download"] = "arrow-down-to-line",
	["edit"] = "pencil",
	["ellipsis"] = "three-dots-horizontal",
	["expand"] = "dual-arrows-to-corners",
	["external-link"] = "arrow-up-right-from-square",
	["eye-off"] = "eye-slash",
	["file"] = "document",
	["file-text"] = "document-two-horizontal-lines",
	["filter"] = "three-bars-horizontal-narrowing",
	["gamepad"] = "controller",
	["gamepad-2"] = "controller",
	["gauge"] = "speedometer",
	["gift"] = "gift-box",
	["globe"] = "globe-simplified",
	["hammer"] = "hammer-code",
	["hash"] = "hashtag",
	["headset"] = "headphones",
	["help-circle"] = "circle-question",
	["home"] = "house",
	["info"] = "circle-i",
	["layers"] = "three-stacked-squares-tilted",
	["layout-dashboard"] = "four-rectangles-mason-grid",
	["layout-grid"] = "four-squares-grid",
	["link"] = "chain-link",
	["loader"] = "arrow-spin-clockwise",
	["lock"] = "lock-closed",
	["log-out"] = "arrow-right-from-portrait-rectangle",
	["mail"] = "envelope",
	["map"] = "location-pin-map",
	["map-pin"] = "location-pin",
	["menu"] = "three-bars-horizontal",
	["message-circle"] = "speech-bubble-round",
	["message-square"] = "speech-bubble-align-left",
	["mic"] = "microphone",
	["monitor"] = "computer-monitor",
	["mouse-pointer"] = "cursor",
	["mouse-pointer-click"] = "cursor",
	["move"] = "arrows-small-directional",
	["move-diagonal-2"] = "dual-arrows-to-corners",
	["music"] = "music-note",
	["package"] = "file-box",
	["palette"] = "paint-bucket",
	["pause"] = "pause-large",
	["pin-off"] = "pin-slash",
	["pipette"] = "eyedropper",
	["play"] = "play-large",
	["plus"] = "plus-large",
	["power"] = "lightning-bolt",
	["refresh-cw"] = "two-arrows-spin-clockwise",
	["rotate-ccw"] = "arrow-rotate-left",
	["rotate-cw"] = "arrow-rotate-right",
	["save"] = "floppy-disk",
	["search"] = "magnifying-glass",
	["send"] = "paper-airplane",
	["settings"] = "gear",
	["settings-2"] = "two-sliders-horizontal",
	["share"] = "arrow-up-from-line",
	["shield"] = "shield-check",
	["skull"] = "ninja",
	["sliders"] = "two-sliders-vertical",
	["sliders-horizontal"] = "three-sliders-horizontal",
	["smartphone"] = "smartphone-portrait",
	["sparkles"] = "moon-with-stars",
	["square-arrow-down-left"] = "stacked-squares-arrow-down-left",
	["stop"] = "stop-large",
	["store"] = "building-store",
	["swords"] = "sword",
	["target"] = "circle-line-target-cursor",
	["terminal"] = "square-code",
	["timer"] = "clock",
	["toggle-left"] = "toggle-left",
	["trash"] = "trash-can",
	["trash-2"] = "trash-can",
	["triangle-alert"] = "triangle-exclamation",
	["type"] = "text-t-serif",
	["upload"] = "arrow-up-from-line",
	["user"] = "person",
	["user-check"] = "person-check",
	["user-plus"] = "person-plus",
	["users"] = "two-people",
	["video"] = "video-camera",
	["volume"] = "speaker",
	["volume-2"] = "speaker",
	["volume-x"] = "speaker-x",
	["wifi"] = "wifi-signal-good",
	["wrench"] = "hammer-code",
	["zap"] = "lightning-bolt",
}

function Library:SetIconModule(Module)
	self.IconModule = Module
end

function Library:GetIcon(Name)
	if type(Name) ~= "string" or Name == "" then
		return nil
	end
	if self.IconModule then
		local Success, Icon = pcall(self.IconModule.GetAsset, Name)
		if Success and Icon then
			return Icon
		end
	end
	return { IconName = Name, FontFace = Font.new(ICON_FONT), Text = IconAliases[Name] or Name }
end

function Library:GetCustomIcon(Icon)
	if type(Icon) == "number" or (type(Icon) == "string" and Icon:match("^%d+$")) then
		return { Url = "rbxassetid://" .. Icon }
	elseif type(Icon) == "string" and Icon:find("://", 1, true) then
		return { Url = Icon }
	end
	return self:GetIcon(Icon)
end

local IconPropertyMap = { ImageColor3 = "TextColor3", ImageTransparency = "TextTransparency" }

function Library:ApplyIcon(Target, Icon)
	Icon = Icon or { Url = "" }
	local IsFont = Icon.FontFace ~= nil
	local WasFont = Target:IsA("TextLabel") or Target:IsA("TextButton")

	if IsFont ~= WasFont then
		local IsButton = Target:IsA("GuiButton")
		local Registered = Library.Registry[Target] or {}
		local Color = WasFont and "TextColor3" or "ImageColor3"
		local Transparency = WasFont and "TextTransparency" or "ImageTransparency"
		local Replacement = Library:CreateIcon(Icon, {
			Name = Target.Name,
			AnchorPoint = Target.AnchorPoint,
			Position = Target.Position,
			Size = Target.Size,
			LayoutOrder = Target.LayoutOrder,
			ZIndex = Target.ZIndex,
			Visible = Target.Visible,
			Rotation = Target.Rotation,
			ImageColor3 = Registered[Color] or Target[Color],
			ImageTransparency = Target[Transparency],
			Parent = Target.Parent,
		}, IsButton)
		Target:Destroy()
		return Replacement
	end

	if IsFont then
		Library.Registry[Target].FontFace = nil
		Target.FontFace = Icon.FontFace
		Target.Text = Icon.Text
	else
		Target.Image = Icon.Url
		Target.ImageRectOffset = Icon.ImageRectOffset or Vector2.zero
		Target.ImageRectSize = Icon.ImageRectSize or Vector2.zero
	end
	return Target
end

function Library:CreateIcon(Icon, Properties, IsButton)
	Icon = Icon or { Url = "" }
	Properties = table.clone(Properties or {})
	if Icon.FontFace then
		for From, To in IconPropertyMap do
			Properties[To], Properties[From] = Properties[From], nil
		end
		Properties.TextSize = Properties.TextSize or (Properties.Size and Properties.Size.Y.Offset > 0 and Properties.Size.Y.Offset) or 16
		Properties.FontFace = Icon.FontFace
		Properties.TextXAlignment = Enum.TextXAlignment.Center
		Properties.Text = Icon.Text
		Properties.RichText = false
		return New(IsButton and "TextButton" or "TextLabel", Properties)
	end
	Properties.Image = Icon.Url
	Properties.ImageRectOffset = Icon.ImageRectOffset
	Properties.ImageRectSize = Icon.ImageRectSize
	Properties.ScaleType = Enum.ScaleType.Fit
	return New(IsButton and "ImageButton" or "ImageLabel", Properties)
end

local function PaintIcon(Icon, Color, Time)
	Paint(Icon, { [Icon:IsA("TextLabel") and "TextColor3" or Icon:IsA("TextButton") and "TextColor3" or "ImageColor3"] = Color }, Time)
end

local function MakeIcon(Icon, Size, Parent, Properties)
	local Final = { Size = UDim2.fromOffset(Size, Size), ImageColor3 = "MutedColor", Parent = Parent }
	for Property, Value in Properties or {} do
		Final[Property] = Value
	end
	-- pictures keep their own colors unless the caller tints them
	local Data = Library:GetCustomIcon(Icon)
	if Data and not Data.FontFace and not Data.IconName and not (Properties and Properties.ImageColor3) then
		Final.ImageColor3 = WHITE
	end
	return Library:CreateIcon(Data, Final)
end

local function IconButton(Icon, Size, Parent, Callback, Properties)
	local Button = New("TextButton", { Size = UDim2.fromOffset(Size, Size), Parent = Parent })
	for Property, Value in Properties or {} do
		Button[Property] = Value
	end
	local Image = MakeIcon(Icon, Size - 6, Button, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = "FaintColor" })
	OnHover(Button, function(Hovering)
		PaintIcon(Image, Hovering and "FontColor" or "FaintColor", 0.12)
	end)
	Button.MouseButton1Click:Connect(Callback)
	return Button, Image
end

local function LightIcon(Icon, Strength, Color)
	if Icon:IsA("TextLabel") then -- pictures have no outline the light could follow
		TextGlow(Icon, Strength, Color)
	end
	return Icon
end

--// Light around and inside a window
local function LightWindow(Frame)
	Glow(Frame, 80, 0.55, WHITE, nil, function(Shadow)
		Gradient(Shadow, 25)
	end)
	Glow(Frame, 150, 0.2, "AccentColor", { Inset = true, Offset = UDim2.fromOffset(0, 50) })
end

--// The Mercury mark: a bead of quicksilver and the drop that split off
local function MakeMark(Parent, Size)
	local Mark = New("Frame", { Size = UDim2.fromOffset(Size, Size), BackgroundTransparency = 1, Parent = Parent })
	for _, Bead in { { 0, 0, 0.78 }, { 0.68, 0.68, 0.32 } } do
		local Drop = New("Frame", {
			Position = UDim2.fromScale(Bead[1], Bead[2]),
			Size = UDim2.fromScale(Bead[3], Bead[3]),
			BackgroundColor3 = WHITE,
			Parent = Mark,
		})
		Corner(Drop, UDim.new(1, 0))
		Gradient(Drop, -60)
		Glow(Drop, 14, 0.55, "AccentColor")
	end
	return Mark
end

--// Tooltip \\--
local Tooltip = New("TextLabel", {
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 0,
	BackgroundColor3 = "BackgroundColor",
	TextSize = 14,
	TextWrapped = true,
	Visible = false,
	ZIndex = 200,
	Parent = ScreenGui,
})
Corner(Tooltip, "SmallCorner")
Stroke(Tooltip)
Pad(Tooltip, 8, 5)
AddScale(Tooltip)
New("UISizeConstraint", { MaxSize = Vector2.new(280, math.huge), Parent = Tooltip })

local TooltipOwner
local Popups = {}

local function Hint(Inst, GetText)
	Inst.MouseEnter:Connect(function()
		local Top = Popups[#Popups]
		if Top and not Inst:IsDescendantOf(Top.Frame) then
			return
		end
		TooltipOwner = Inst
		local Text = GetText()
		while TooltipOwner == Inst and Text and Inst:IsDescendantOf(ScreenGui) and not Library.Unloaded do
			local Mouse, Screen = UserInputService:GetMouseLocation(), ScreenGui.AbsoluteSize
			Tooltip.Text = Text
			Tooltip.Visible = true
			Tooltip.Position = UDim2.fromOffset(
				math.clamp(Mouse.X + 14, 4, math.max(Screen.X - Tooltip.AbsoluteSize.X - 4, 4)),
				math.clamp(Mouse.Y + 16, 4, math.max(Screen.Y - Tooltip.AbsoluteSize.Y - 4, 4))
			)
			RunService.RenderStepped:Wait()
			Text = GetText()
			if not Contains(Inst, Mouse + ScreenGui.AbsolutePosition) then
				break
			end
		end
		if TooltipOwner == Inst then
			TooltipOwner = nil
			Tooltip.Visible = false
		end
	end)
	Inst.MouseLeave:Connect(function()
		if TooltipOwner == Inst then
			TooltipOwner = nil
			Tooltip.Visible = false
		end
	end)
end

function Library:AddTooltip(Text, DisabledText, HoverInstance)
	local Table = { Disabled = false }
	Hint(HoverInstance, function()
		if Table.Disabled then
			return DisabledText
		end
		return Text
	end)
	return Table
end

--// Popups (dropdown lists, color pickers, key modes, settings boxes) \\--
local Popup = {}
Popup.__index = Popup

--// Most popups are never opened, so the frame and what Build puts in it wait for the first time
local function CreatePopup(Anchor, Info, Build)
	return setmetatable({ Anchor = Anchor, Info = Info, Build = Build, IsOpen = false }, Popup)
end

function Popup:GetFrame()
	if not self.Frame then
		local Frame = Surface({
			Size = UDim2.fromOffset(self.Info.Width or 200, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = "BackgroundColor",
			Visible = false,
			Parent = ScreenGui,
		})
		Corner(Frame)
		Edge(Frame)
		Glow(Frame, 28, 0.3, "AccentColor")
		self.Frame, self.Scale = Frame, AddScale(Frame)
		if self.Build then
			self.Build(Frame)
		end
	end
	return self.Frame
end

function Popup:Place()
	local Anchor, Frame = self.Anchor, self.Frame
	local Position, Size = ToScreen(Anchor.AbsolutePosition), Anchor.AbsoluteSize
	if self.Info.MatchWidth then
		local Width = math.max(Size.X / Library.DPIScale, self.Info.Width or 0)
		Frame.Size = UDim2.fromOffset(Width, 0)
	end
	local Screen, Own = ScreenGui.AbsoluteSize, Frame.AbsoluteSize
	local Y = Position.Y + Size.Y + 4
	if Y + Own.Y > Screen.Y - 4 and Position.Y - Own.Y - 4 >= 4 then
		Y = Position.Y - Own.Y - 4
	end
	Frame.Position = UDim2.fromOffset(
		math.clamp(Position.X, 4, math.max(Screen.X - Own.X - 4, 4)),
		math.clamp(Y, 4, math.max(Screen.Y - Own.Y - 4, 4))
	)
end

function Popup:AnchorVisible()
	local Current = self.Anchor
	if not Current:IsDescendantOf(ScreenGui) then
		return false
	end
	while Current ~= ScreenGui do
		if Current:IsA("GuiObject") and not Current.Visible then
			return false
		end
		Current = Current.Parent
	end
	local Scroll = self.Anchor:FindFirstAncestorWhichIsA("ScrollingFrame")
	return not Scroll or Contains(Scroll, self.Anchor.AbsolutePosition + self.Anchor.AbsoluteSize / 2)
end

--// Keeps open popups at their anchors. Only runs while there are any
local Following
local function FollowAnchors()
	if #Popups == 0 then
		Following:Disconnect()
		Following = nil
		return
	end
	for _, Open in table.clone(Popups) do
		if Open.IsOpen then
			if Open:AnchorVisible() then
				Open:Place()
			else
				Open:Close()
			end
		end
	end
end

function Popup:Open()
	if self.IsOpen or not self:AnchorVisible() then
		return
	end
	self:GetFrame()
	Following = Following or RunService.RenderStepped:Connect(FollowAnchors)
	while #Popups > 0 and not self.Anchor:IsDescendantOf(Popups[#Popups].Frame) do
		Popups[#Popups]:Close()
	end
	table.insert(Popups, self)
	TooltipOwner = nil
	Tooltip.Visible = false
	self.IsOpen = true
	self.Frame.ZIndex = 50 + #Popups
	if self.Info.OnOpen then
		self.Info.OnOpen()
	end
	self.Frame.Visible = true
	if Library.Animations[self.Info.Animation or "Dropdown"] then
		self.Scale.Scale = Library.DPIScale * 0.95
		Tween(self.Scale, { Scale = Library.DPIScale }, 0.14)
	end
	self:Place()
end

function Popup:Close()
	if not self.IsOpen then
		return
	end
	while Popups[#Popups] ~= self do
		Popups[#Popups]:Close()
	end
	table.remove(Popups)
	self.IsOpen = false
	self.Frame.Visible = false
	if self.Info.OnClose then
		self.Info.OnClose()
	end
end

function Popup:Toggle()
	if self.IsOpen then
		self:Close()
	else
		self:Open()
	end
end

function Popup:Destroy()
	self:Close()
	if self.Frame then
		self.Frame:Destroy()
	end
end

function Library:ClosePopups()
	while #Popups > 0 do
		Popups[#Popups]:Close()
	end
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input)
	if not IsPress(Input) and Input.UserInputType ~= Enum.UserInputType.MouseButton2 then
		return
	end
	while #Popups > 0 do
		local Top = Popups[#Popups]
		if Contains(Top.Frame, Input.Position) or Contains(Top.Anchor, Input.Position) then
			break
		end
		Top:Close()
	end
end))

--// Classes \\--
local function Class(Type, Base)
	local New = setmetatable({ Type = Type }, { __index = Base })
	New.__index = New
	return New
end

local Container = Class("Container") -- anything elements can be added to
local Element = Class("Element")

--// Search. Every item has Holder and Visible; containers also have Items \\--
local function ApplyFilter(Item, Query, Force)
	-- a popped-out panel is its own window: a search neither hides it nor counts it
	Force = Force or Item.PoppedOut
	local Match = Force or Query == ""
	if not Match and Item.Text then
		Match = StripTags(Item.Text):lower():find(Query, 1, true) ~= nil
	end
	if Item.Items then
		local ShowAll = Force or (Match and Query ~= "")
		for _, Child in Item.Items do
			if ApplyFilter(Child, Query, ShowAll) then
				Match = true
			end
		end
	end
	if Item.SetShown then
		Item:SetShown(Match)
	else
		Item.Holder.Visible = Item.Visible and Match
	end
	return Item.Visible and Match and (Query == "" or not Item.PoppedOut)
end

function Library:Search(Text)
	self.SearchText = Text or ""
	local Query = self.SearchText:lower():match("^%s*(.-)%s*$")
	local First
	for _, Tab in self.Tabs do
		if ApplyFilter(Tab, Query) and Query ~= "" and not First and #Tab.Items > 0 then
			First = Tab
		end
	end
	if self.GlobalSearch and First and self.ActiveTab and not self.ActiveTab.Matched then
		First:Show()
	end
end

--// Visibility of one item, respecting a search that is in progress
local function RefreshVisible(Item)
	if Library.SearchText ~= "" then
		Library:Search(Library.SearchText)
	else
		Item.Holder.Visible = Item.Visible
	end
end

--// Dependencies \\--
local Dependent = {}

local function DependencyMet(Rule)
	local Source, Expected = Rule[1], Rule[2]
	if type(Source.Value) == "table" then
		return Source.Value[Expected] == true
	end
	return Source.Value == Expected
end

function Library:UpdateDependencies()
	for Box, Rules in Dependent do
		local Met = true
		for _, Rule in Rules do
			if not DependencyMet(Rule) then
				Met = false
				break
			end
		end
		if Box.Visible ~= Met then
			Box.Visible = Met
			RefreshVisible(Box)
		end
	end
end

function Container:SetupDependencies(Rules)
	for _, Rule in Rules do
		assert(type(Rule) == "table" and type(Rule[1]) == "table", "SetupDependencies: every rule must be { Element, ExpectedValue }")
	end
	Dependent[self] = Rules
	Library:UpdateDependencies()
	return self
end

--// Element base \\--
local function NextOrder(Parent)
	local Order = (Parent:GetAttribute("Order") or 0) + 1
	Parent:SetAttribute("Order", Order)
	return Order
end

local function CreateElement(ElementClass, Parent, Idx, Info, HolderInfo, HolderClass)
	local Holder = { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }
	for Property, Value in HolderInfo or {} do
		Holder[Property] = Value
	end
	Holder.LayoutOrder = NextOrder(Parent.Container)
	Holder.Visible = Info.Visible ~= false
	Holder.Parent = Parent.Container

	local Self = setmetatable({
		Idx = Idx,
		Text = Info.Text,
		Visible = Info.Visible ~= false,
		Disabled = Info.Disabled == true,
		Risky = Info.Risky == true,
		Tooltip = Info.Tooltip,
		DisabledTooltip = Info.DisabledTooltip,
		Callback = Info.Callback,
		Listeners = {},
		Attached = {},
		Parent = Parent,
		Holder = New(HolderClass or "Frame", Holder),
	}, ElementClass)

	table.insert(Parent.Items, Self)
	if ElementClass.Store and Idx ~= nil then
		Library[ElementClass.Store][Idx] = Self
	end
	Hint(Self.Holder, function()
		return Self.Disabled and Self.DisabledTooltip or Self.Tooltip
	end)
	return Self
end

--// Label on the left of a row, 8 pixels away from the right side
local function MakeRowLabel(Row, Text)
	return New("TextLabel", {
		Size = UDim2.new(1, -8, 1, 0),
		LayoutOrder = 1,
		Text = Text or "",
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = Row,
	})
end

local function MakeRow(Parent, Text, Height, Properties)
	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, Height), BackgroundTransparency = 1, Parent = Parent })
	for Property, Value in Properties or {} do
		Row[Property] = Value
	end
	return Row, MakeRowLabel(Row, Text)
end

--// Right side of a row, for addons (switch, key, color, gear). Rows without any do not need a layout
local function MakeAddons(Row, Label)
	List(Row, 8, true)
	Label.Size = UDim2.new(0, 0, 1, 0)
	Fill(Label)
	local Addons = New("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Parent = Row,
	})
	List(Addons, 6, true)
	return Addons
end

--// Returns nil for elements that cannot hold addons
function Element:GetAddons()
	if not self.Addons and self.Row then
		self.Addons = MakeAddons(self.Row, self.Label)
		if self.Row ~= self.Holder then
			self.Row.Visible = true -- hidden while the element has no text
		end
	end
	return self.Addons
end

function Element:TextColor()
	return self.Disabled and "FaintColor" or self.Risky and "RedColor" or "FontColor"
end

function Element:Render()
	if self.Label then
		Paint(self.Label, { TextColor3 = self:TextColor() }, 0.12)
	end
end

function Element:Fire(...)
	Library:UpdateDependencies()
	Library:SafeCallback(self.Callback, ...)
	for _, Listener in self.Listeners do
		Library:SafeCallback(Listener, ...)
	end
end

function Element:OnChanged(Callback)
	table.insert(self.Listeners, Callback)
	return self
end

function Element:SetText(Text)
	self.Text = Text
	if self.Label then
		self.Label.Text = Text
	end
end

function Element:SetVisible(Visible)
	self.Visible = Visible
	RefreshVisible(self)
end

function Element:SetDisabled(Disabled)
	self.Disabled = Disabled
	if Disabled and self.Popup then
		self.Popup:Close()
	end
	self:Render()
end

function Element:SetTooltip(Text)
	self.Tooltip = Text
end

function Element:Destroy()
	for _, Attached in table.clone(self.Attached) do
		Attached:Destroy()
	end
	if self.Cleanup then
		self:Cleanup()
	end
	if self.Popup then
		self.Popup:Destroy()
	end
	self.Holder:Destroy()
	local Siblings = self.Parent.Items
	local Index = Siblings and table.find(Siblings, self)
	if Index then
		table.remove(Siblings, Index)
	end
	if self.Store and self.Idx ~= nil and Library[self.Store][self.Idx] == self then
		Library[self.Store][self.Idx] = nil
	end
end

--// Destroys everything inside a container, including the entries in Options and Toggles
local function DestroyItems(Box)
	Dependent[Box] = nil
	for _, Item in table.clone(Box.Items) do
		Item:Destroy()
	end
end

--// Addon base: a small control inside another element's row \\--
local Addon = Class("Addon", Element)

local function CreateAddon(AddonClass, Host, Idx, Info, Button)
	Host = Host.Host or Host -- allows Toggle:AddKeyPicker(...):AddColorPicker(...)
	local Addons = assert(Host:GetAddons(), Host.Type .. " does not support addons")
	Button.LayoutOrder = NextOrder(Addons)
	Button.Parent = Addons
	local Self = setmetatable({
		Idx = Idx,
		Host = Host,
		Parent = Host,
		Text = Info.Text or Info.Title or Host.Text,
		Visible = true,
		Callback = Info.Callback,
		Listeners = {},
		Attached = {},
		Holder = Button,
	}, AddonClass)
	table.insert(Host.Attached, Self)
	if AddonClass.Store and Idx ~= nil then
		Library[AddonClass.Store][Idx] = Self
	end
	return Self
end

function Addon:SetVisible(Visible)
	self.Visible = Visible
	self.Holder.Visible = Visible
end

function Addon:Destroy()
	local Index = table.find(self.Host.Attached, self)
	if Index then
		table.remove(self.Host.Attached, Index)
	end
	Element.Destroy(self)
end

--// Key picker \\--
local KeyPicker = Class("KeyPicker", Addon)
KeyPicker.Store = "Options"

local Modifiers = { "LeftControl", "RightControl", "LeftShift", "RightShift", "LeftAlt", "RightAlt" }
local ShortKeys = {
	LeftControl = "LCtrl",
	RightControl = "RCtrl",
	LeftShift = "LShift",
	RightShift = "RShift",
	LeftAlt = "LAlt",
	RightAlt = "RAlt",
	Backspace = "Back",
	Return = "Enter",
	Escape = "Esc",
	Insert = "Ins",
	Delete = "Del",
	PageUp = "PgUp",
	PageDown = "PgDn",
	Zero = "0",
	One = "1",
	Two = "2",
	Three = "3",
	Four = "4",
	Five = "5",
	Six = "6",
	Seven = "7",
	Eight = "8",
	Nine = "9",
}
local MouseKeys = { MouseButton1 = "MB1", MouseButton2 = "MB2", MouseButton3 = "MB3" }

local function KeyName(Input)
	local Mouse = MouseKeys[Input.UserInputType.Name]
	if Mouse then
		return Mouse
	end
	return Input.KeyCode ~= Enum.KeyCode.Unknown and Input.KeyCode.Name or nil
end

local function HeldModifiers(Except)
	local Held = {}
	for _, Name in Modifiers do
		if Name ~= Except and UserInputService:IsKeyDown(Enum.KeyCode[Name]) then
			table.insert(Held, Name)
		end
	end
	return Held
end

local function KeyAllowed(Name, Whitelist, Blacklist)
	if Whitelist and #Whitelist > 0 and not table.find(Whitelist, Name) then
		return false
	end
	return not (Blacklist and table.find(Blacklist, Name))
end

function KeyPicker:Matches(Input)
	if self.Value == "None" or KeyName(Input) ~= self.Value then
		return false
	end
	for _, Name in self.Modifiers do
		if not UserInputService:IsKeyDown(Enum.KeyCode[Name]) then
			return false
		end
	end
	return true
end

function KeyPicker:GetState()
	if self.Mode == "Always" then
		return true
	elseif self.Mode == "Hold" then
		return self.Held
	end
	return self.Toggled
end

function KeyPicker:Activate(State)
	Library:SafeCallback(self.Callback, State)
	Library:SafeCallback(self.Clicked, State)
	for _, Listener in self.ClickListeners do
		Library:SafeCallback(Listener, State)
	end
end

function KeyPicker:Press()
	local Host = self.Host
	if Host.Disabled then
		return
	end
	if self.Mode == "Toggle" then
		self.Toggled = not self.Toggled
		if self.SyncToggleState then
			Host:SetValue(self.Toggled)
		end
		self:Activate(self.Toggled)
	elseif self.Mode == "Hold" then
		self.Held = true
		if self.SyncToggleState then
			Host:SetValue(true)
		end
		self:Activate(true)
	elseif self.Mode == "Press" and not (self.WaitForCallback and self.Busy) then
		self.Busy = true
		if Host.Type == "Button" then
			Host:Click(true)
		end
		self:Activate(true)
		self.Busy = false
	end
	self:Update()
end

function KeyPicker:Release()
	if self.Held then
		self.Held = false
		if self.SyncToggleState then
			self.Host:SetValue(false)
		end
		self:Activate(false)
		self:Update()
	end
end

function KeyPicker:Update()
	local Parts = {}
	for _, Name in self.Modifiers do
		table.insert(Parts, ShortKeys[Name] or Name)
	end
	table.insert(Parts, ShortKeys[self.Value] or self.Value)
	self.DisplayValue = table.concat(Parts, " + ")
	self.Holder.Text = self.Picking and "..." or self.DisplayValue
	Paint(self.Holder, { TextColor3 = self.Picking and "AccentColor" or self:GetState() and "FontColor" or "MutedColor" })
	if self.MenuRow then
		self.MenuRow:Update()
	end
end

function KeyPicker:SetValue(Data)
	if type(Data) ~= "table" then
		Data = { Data }
	end
	local Key, Mode, Held = Data[1], Data[2], Data[3]
	self.Value = typeof(Key) == "EnumItem" and Key.Name or Key or "None"
	self.Mode = table.find(self.Modes, Mode) and Mode or self.Mode
	self.Modifiers = Held or {}
	self.Held = false
	self:Update()
	Library:SafeCallback(self.ChangedCallback, self.Value, self.Modifiers)
	for _, Listener in self.Listeners do
		Library:SafeCallback(Listener, self.Value, self.Modifiers)
	end
end

function KeyPicker:SetText(Text)
	self.Text = Text
	self:Update()
end

function KeyPicker:SetMenuVisibility(Visible)
	self.ShowInMenu = Visible
	self:Update()
end

function KeyPicker:OnClick(Callback)
	table.insert(self.ClickListeners, Callback)
	return self
end

function KeyPicker:Pick()
	if Library.Picking then
		return
	end
	Library.Picking, self.Picking = true, true
	self:Update()

	local function Finish(Key, Held)
		self.Picking = false
		if Key then
			self:SetValue({ Key, self.Mode, Held })
		else
			self:Update()
		end
	end

	task.wait() -- skip the click that started this
	while self.Picking and not Library.Unloaded and self.Holder.Parent do
		local Input = UserInputService.InputBegan:Wait()
		local Name = KeyName(Input)
		if Name == "Escape" then
			Finish(nil)
		elseif Name == "Backspace" then
			Finish("None")
		elseif Name and table.find(Modifiers, Name) then
			-- a modifier alone is only the key if it is let go before another key is pressed
			local Alone = true
			local Watch = UserInputService.InputBegan:Connect(function()
				Alone = false
			end)
			while Alone and Input.UserInputState ~= Enum.UserInputState.End do
				task.wait()
			end
			Watch:Disconnect()
			if Alone and KeyAllowed(Name, self.Whitelisted, self.Blacklist) then
				Finish(Name, HeldModifiers(Name))
			elseif not Alone then
				-- the other key's InputBegan already fired, so read it from the keyboard state
				for _, Pressed in UserInputService:GetKeysPressed() do
					local Other = Pressed.KeyCode.Name
					if not table.find(Modifiers, Other) and KeyAllowed(Other, self.Whitelisted, self.Blacklist) then
						Finish(Other, self:FilterModifiers(HeldModifiers()))
						break
					end
				end
			end
		elseif Name and KeyAllowed(Name, self.Whitelisted, self.Blacklist) then
			Finish(Name, self:FilterModifiers(HeldModifiers()))
		end
	end
	self.Picking = false
	task.wait() -- the picked key must not trigger its own bind
	Library.Picking = false
end

function KeyPicker:FilterModifiers(Held)
	local Kept = {}
	for _, Name in Held do
		if KeyAllowed(Name, self.WhitelistedModifiers, self.BlacklistModifiers) then
			table.insert(Kept, Name)
		end
	end
	return Kept
end

function KeyPicker:Cleanup()
	local Index = table.find(Library.KeyPickers, self)
	if Index then
		table.remove(Library.KeyPickers, Index)
	end
	if self.MenuRow then
		self.MenuRow:Destroy()
	end
end

local function MenuItem(Parent, Text, Color, Callback)
	local Item = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = NextOrder(Parent),
		BackgroundColor3 = "HoverColor",
		Text = Text,
		TextColor3 = Color or "FontColor",
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Parent,
	})
	Corner(Item, "SmallCorner")
	Pad(Item, 8, 0)
	OnHover(Item, function(Hovering)
		Item.BackgroundTransparency = Hovering and 0 or 1
	end)
	Item.MouseButton1Click:Connect(Callback)
	return Item
end

function Element:AddKeyPicker(Idx, Info)
	Info = Info or {}
	local Button = New("TextButton", {
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0,
		BackgroundColor3 = "FieldColor",
		TextColor3 = "MutedColor",
		TextSize = 13,
	})
	Corner(Button, "SmallCorner")
	Stroke(Button)
	Pad(Button, 6, 0)

	local Self = CreateAddon(KeyPicker, self, Idx, Info, Button)
	Self.SyncToggleState = Info.SyncToggleState == true and Self.Host.Type == "Toggle"
	Self.Modes = Info.Modes or (Self.Host.Type == "Button" and { "Press" }) or { "Always", "Toggle", "Hold", "Press" }
	Self.Mode = table.find(Self.Modes, Info.Mode or "Toggle") and (Info.Mode or "Toggle") or Self.Modes[1]
	Self.Value = Info.Default or "None"
	Self.Modifiers = Info.DefaultModifiers or {}
	Self.Toggled = Self.SyncToggleState and Self.Host.Value or false
	Self.Held = false
	Self.NoUI = Info.NoUI == true
	Self.ShowInMenu = true
	Self.WaitForCallback = Info.WaitForCallback == true
	Self.Clicked, Self.ChangedCallback = Info.Clicked, Info.ChangedCallback
	Self.ClickListeners = {}
	Self.Whitelisted, Self.Blacklist = Info.Whitelisted, Info.Blacklist
	Self.WhitelistedModifiers, Self.BlacklistModifiers = Info.WhitelistedModifiers, Info.BlacklistModifiers

	local ModeItems = {}
	local function PaintModes()
		for Mode, Item in ModeItems do
			Paint(Item, { TextColor3 = Mode == Self.Mode and "AccentColor" or "FontColor" })
		end
	end
	Self.Popup = CreatePopup(Button, { Width = 110, Animation = "KeyPicker", OnOpen = PaintModes }, function(Frame)
		Pad(Frame, 4)
		List(Frame, 2)
		for _, Mode in Self.Modes do
			ModeItems[Mode] = MenuItem(Frame, Mode, nil, function()
				Self:SetValue({ Self.Value, Mode, Self.Modifiers })
				Self.Popup:Close()
			end)
		end
		MenuItem(Frame, "Remove", "RedColor", function()
			Self:SetValue({ "None", Self.Mode })
			Self.Popup:Close()
		end)
	end)

	Button.MouseButton1Click:Connect(function()
		Self:Pick()
	end)
	Button.MouseButton2Click:Connect(function()
		Self.Popup:Toggle()
	end)

	table.insert(Library.KeyPickers, Self)
	if not Self.NoUI and Library.KeybindMenu then
		Library.KeybindMenu:AddRow(Self)
	end
	Self:Update()
	return Self
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input, Processed)
	if Library.Picking or UserInputService:GetFocusedTextBox() then
		return
	end
	if Processed and MouseKeys[Input.UserInputType.Name] then
		return
	end
	local Bind = Library.ToggleKeybind
	if (type(Bind) == "table" and Bind:Matches(Input)) or (typeof(Bind) == "EnumItem" and Input.KeyCode == Bind) then
		Library:Toggle()
	end
	for _, Picker in table.clone(Library.KeyPickers) do
		if Picker ~= Bind and Picker:Matches(Input) then
			task.spawn(Picker.Press, Picker)
		end
	end
end))

Library:GiveSignal(UserInputService.InputEnded:Connect(function(Input)
	local Name = KeyName(Input)
	for _, Picker in table.clone(Library.KeyPickers) do
		if Picker.Held and Picker.Value == Name then
			task.spawn(Picker.Release, Picker)
		end
	end
end))

--// Color picker \\--
local ColorPicker = Class("ColorPicker", Addon)
ColorPicker.Store = "Options"

--// Light and dark stripes, visible through transparent colors
local function Stripes(Parent, Count, Rotation)
	local Keys = {}
	for Index = 1, Count do
		local Shade = Color3.new(1, 1, 1):Lerp(BLACK, Index % 2 == 0 and 0.35 or 0.65)
		table.insert(Keys, ColorSequenceKeypoint.new((Index - 1) / Count, Shade))
		table.insert(Keys, ColorSequenceKeypoint.new(Index / Count, Shade))
	end
	New("UIGradient", { Color = ColorSequence.new(Keys), Rotation = Rotation or 0, Parent = Parent })
end

function ColorPicker:Render()
	self.Swatch.BackgroundColor3 = self.Value
	self.Swatch.BackgroundTransparency = self.Transparency
	self.Light.Color = self.Value
	SetLight(self.Light, 0.6 * (1 - self.Transparency))
	if self.Light.Inst then
		self.Light.Inst.Color = self.Value
	end
	if self.Popup.IsOpen then
		self:RenderEditor(self.Value, self.Transparency)
	end
end

--// The map and the bars show one color
function ColorPicker:RenderEditor(Color, Transparency)
	self.Map.BackgroundColor3 = Color3.fromHSV(self.Hue, 1, 1)
	self.MapCursor.Position = UDim2.fromScale(self.Sat, 1 - self.Vib)
	self.HueCursor.Position = UDim2.fromScale(self.Hue, 0.5)
	if self.AlphaFill then
		self.AlphaFill.BackgroundColor3 = Color
		self.AlphaCursor.Position = UDim2.fromScale(Transparency, 0.5)
		self.AlphaLabel.Text = Round(Transparency * 100) .. "%"
	end
	self.HexBox.Text = "#" .. Color:ToHex():upper()
	self.RGBBox.Text = string.format("%d, %d, %d", Round(Color.R * 255), Round(Color.G * 255), Round(Color.B * 255))
end

function ColorPicker:Commit(Hue, Sat, Vib, Transparency)
	self.Hue, self.Sat, self.Vib = math.clamp(Hue, 0, 1), math.clamp(Sat, 0, 1), math.clamp(Vib, 0, 1)
	self:Edit(Color3.fromHSV(self.Hue, self.Sat, self.Vib), Transparency and math.clamp(Transparency, 0, 1))
end

function ColorPicker:Edit(Color, Transparency)
	self.Value = Color
	self.Transparency = Transparency or self.Transparency
	self:Publish()
end

function ColorPicker:Publish()
	self:Render()
	Library:SafeCallback(self.ChangedCallback, self.Value, self.Transparency)
	self:Fire(self.Value, self.Transparency)
end

function ColorPicker:Copy()
	Library.CopiedColor = { self.Value, self.Transparency }
end

function ColorPicker:Paste()
	local Copied = Library.CopiedColor
	if Copied then
		self:SetValueRGB(Copied[1], self.HasAlpha and Copied[2] or nil)
	end
end

function ColorPicker:SetValue(HSV, Transparency)
	if typeof(HSV) == "Color3" then
		return self:SetValueRGB(HSV, Transparency)
	end
	self:Commit(HSV.H or HSV[1], HSV.S or HSV[2], HSV.V or HSV[3], Transparency)
end

function ColorPicker:SetValueRGB(Color, Transparency)
	local H, S, V = Color:ToHSV()
	self:Commit(H, S, V, Transparency)
end

local function Dot(Parent, Size)
	local Cursor = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(Size, Size),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = Parent,
	})
	Corner(Cursor, UDim.new(1, 0))
	New("UIStroke", { Color = WHITE, Thickness = 2, Parent = Cursor })
	return Cursor
end

local function TextField(Parent, Properties)
	local Box = New("TextBox", { BackgroundTransparency = 0, BackgroundColor3 = "FieldColor", Parent = Parent })
	for Property, Value in Properties or {} do
		Box[Property] = Value
	end
	Corner(Box, "SmallCorner")
	Pad(Box, 8, 0)
	local Border = Stroke(Box)
	local Light = Glow(Box, 14, 0, "AccentColor")
	Box.Focused:Connect(function()
		Paint(Border, { Color = "AccentColor" }, 0.12)
		SetLight(Light, 0.5, 0.15)
	end)
	Box.FocusLost:Connect(function()
		Paint(Border, { Color = "OutlineColor" }, 0.12)
		SetLight(Light, 0, 0.15)
	end)
	return Box, Border
end

function ColorPicker:BuildPopup(Frame, Info)
	local Self = self
	Pad(Frame, 10)
	List(Frame, 8)

	local TitleRow, Title = MakeRow(Frame, Info.Title or Self.Host.Text or "Color", 16, { LayoutOrder = -2 })
	Paint(Title, { FontFace = "BoldFont" })

	Self.Map = New("Frame", { Size = UDim2.new(1, 0, 0, 140), LayoutOrder = 2, Active = true, Parent = Frame })
	Corner(Self.Map, "SmallCorner")
	for _, Layer in {
		{ WHITE, NumberSequence.new(0, 1), 0 },
		{ BLACK, NumberSequence.new(1, 0), 90 },
	} do
		local Shade = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Layer[1], Parent = Self.Map })
		New("UIGradient", { Transparency = Layer[2], Rotation = Layer[3], Parent = Shade })
		Corner(Shade, "SmallCorner")
	end
	Self.MapCursor = Dot(Self.Map, 10)

	local function Bar(Order)
		local Track = New("Frame", { Size = UDim2.new(1, 0, 0, 12), LayoutOrder = Order, Active = true, BackgroundColor3 = WHITE, Parent = Frame })
		Corner(Track, UDim.new(1, 0))
		return Track, Dot(Track, 14)
	end
	local function Percent(Track, Position, Axis)
		return math.clamp((Position[Axis] - Track.AbsolutePosition[Axis]) / Track.AbsoluteSize[Axis], 0, 1)
	end

	local HueBar
	HueBar, Self.HueCursor = Bar(3)
	local Keys = {}
	for Step = 0, 6 do
		table.insert(Keys, ColorSequenceKeypoint.new(Step / 6, Color3.fromHSV(Step / 6 % 1, 1, 1)))
	end
	New("UIGradient", { Color = ColorSequence.new(Keys), Parent = HueBar })

	OnDrag(Self.Map, nil, function(Position)
		Self:Commit(Self.Hue, Percent(Self.Map, Position, "X"), 1 - Percent(Self.Map, Position, "Y"))
	end)
	OnDrag(HueBar, nil, function(Position)
		-- a hue of exactly 1 converts back to 0 and would make the cursor jump
		Self:Commit(math.min(Percent(HueBar, Position, "X"), 0.999), Self.Sat, Self.Vib)
	end)

	if Self.HasAlpha then
		local AlphaBar
		AlphaBar, Self.AlphaCursor = Bar(4)
		Stripes(AlphaBar, 10)
		Self.AlphaFill = New("Frame", { Size = UDim2.fromScale(1, 1), Parent = AlphaBar })
		New("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = Self.AlphaFill })
		Corner(Self.AlphaFill, UDim.new(1, 0))
		Self.AlphaLabel = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, TextSize = 13, TextColor3 = "MutedColor", Parent = MakeAddons(TitleRow, Title) })
		Hint(AlphaBar, function()
			return "Transparency"
		end)
		OnDrag(AlphaBar, nil, function(Position)
			Self:Commit(Self.Hue, Self.Sat, Self.Vib, Percent(AlphaBar, Position, "X"))
		end)
	end

	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = 5, Parent = Frame })
	Self.HexBox = TextField(Row, { Size = UDim2.new(0.42, -3, 1, 0), TextSize = 13 })
	Self.RGBBox = TextField(Row, { Size = UDim2.new(0.58, -3, 1, 0), Position = UDim2.new(0.42, 3, 0, 0), TextSize = 13 })
	Self.HexBox.FocusLost:Connect(function()
		local Success, Color = pcall(Color3.fromHex, Self.HexBox.Text)
		if Success then
			Self:SetValueRGB(Color)
		else
			Self:Render()
		end
	end)
	Self.RGBBox.FocusLost:Connect(function()
		local R, G, B = Self.RGBBox.Text:match("(%d+)%D+(%d+)%D+(%d+)")
		if R then
			Self:SetValueRGB(Color3.fromRGB(math.min(tonumber(R), 255), math.min(tonumber(G), 255), math.min(tonumber(B), 255)))
		else
			Self:Render()
		end
	end)

	if Info.Resizable then
		local Grip = New("TextButton", { Size = UDim2.new(1, 0, 0, 8), LayoutOrder = 6, Parent = Frame })
		local Line = New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(28, 3),
			BackgroundColor3 = "OutlineColor",
			Parent = Grip,
		})
		Corner(Line, UDim.new(1, 0))
		local From, Width, Height
		OnDrag(Grip, function(Position)
			From, Width, Height = Position, Frame.Size.X.Offset, Self.Map.Size.Y.Offset
		end, function(Position)
			local Delta = (Position - From) / Library.DPIScale
			Frame.Size = UDim2.fromOffset(math.clamp(Width + Delta.X, 190, 420), 0)
			Self.Map.Size = UDim2.new(1, 0, 0, math.clamp(Height + Delta.Y, 100, 320))
		end)
	end
end

--// The swatch, its popup and the right-click menu
local function CreateColorPicker(PickerClass, Host, Idx, Info, Width, Noun)
	local Button = New("TextButton", { Size = UDim2.fromOffset(Width, 20), BackgroundTransparency = 0, BackgroundColor3 = WHITE })
	Corner(Button, "SmallCorner")
	Stroke(Button)
	Stripes(Button, 2, 45)
	local Swatch = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Parent = Button })
	Corner(Swatch, "SmallCorner")

	local Self = CreateAddon(PickerClass, Host, Idx, Info, Button)
	Self.Swatch = Swatch
	Self.Light = Glow(Button, 14, 0, WHITE, nil, Self.DressLight and function(Shadow)
		Self:DressLight(Shadow)
	end)
	Self.HasAlpha = Info.Transparency ~= false
	Self.ChangedCallback = Info.Changed
	-- the editor shows the current color when it opens, and follows it only while it is open
	Self.Popup = CreatePopup(Button, { Width = 220, Animation = "ColorPicker", OnOpen = function()
		Self:Render()
	end }, function(Frame)
		Self:BuildPopup(Frame, Info)
	end)

	Self.Menu = CreatePopup(Button, { Width = 130, Animation = "ColorPicker" }, function(Frame)
		Pad(Frame, 4)
		List(Frame, 2)
		MenuItem(Frame, "Copy " .. Noun, nil, function()
			Self:Copy()
			Self.Menu:Close()
		end)
		MenuItem(Frame, "Paste " .. Noun, nil, function()
			Self:Paste()
			Self.Menu:Close()
		end)
		if PickerClass == ColorPicker and setclipboard then
			MenuItem(Frame, "Copy hex", nil, function()
				setclipboard("#" .. Self.Value:ToHex():upper())
				Self.Menu:Close()
			end)
		end
	end)

	Button.MouseButton1Click:Connect(function()
		if not Self.Host.Disabled then
			Self.Menu:Close()
			Self.Popup:Toggle()
		end
	end)
	Button.MouseButton2Click:Connect(function()
		Self.Popup:Close()
		Self.Menu:Toggle()
	end)
	return Self
end

function ColorPicker:Cleanup()
	self.Menu:Destroy()
end

function Element:AddColorPicker(Idx, Info)
	Info = Info or {}
	local Self = CreateColorPicker(ColorPicker, self, Idx, Info, 20, "color")
	Self.Value = Info.Default or WHITE
	Self.Transparency = Info.Transparency or 0
	Self.Hue, Self.Sat, Self.Vib = Self.Value:ToHSV()
	Self:Render()
	return Self
end

--// Gradient picker: several colors on a bar. The map and the other bars edit the selected one \\--
local GradientPicker = Class("GradientPicker", ColorPicker)
local MAX_STOPS = 18 -- a ColorSequence holds 20 keypoints and the two ends may need one each

--// Value of a ColorSequence or NumberSequence at a position between 0 and 1
local function Sample(Sequence, Position)
	local Keys = Sequence.Keypoints
	for Index = 2, #Keys do
		local From, To = Keys[Index - 1], Keys[Index]
		if Position <= To.Time then
			local Alpha = To.Time > From.Time and math.max((Position - From.Time) / (To.Time - From.Time), 0) or 1
			if type(To.Value) == "number" then
				return From.Value + (To.Value - From.Value) * Alpha
			end
			return From.Value:Lerp(To.Value, Alpha)
		end
	end
	return Keys[#Keys].Value
end

--// Colors: ColorSequence or list of Color3. Transparency: NumberSequence, list or one number
local function ToStops(Colors, Transparency)
	local Stops = {}
	if typeof(Colors) == "ColorSequence" then
		for _, Key in Colors.Keypoints do
			table.insert(Stops, { Position = Key.Time, Color = Key.Value })
		end
	else
		for Index, Color in Colors do
			table.insert(Stops, { Position = (Index - 1) / math.max(#Colors - 1, 1), Color = Color })
		end
	end
	for Index, Stop in Stops do
		if typeof(Transparency) == "NumberSequence" then
			Stop.Transparency = Sample(Transparency, Stop.Position)
		elseif type(Transparency) == "table" then
			Stop.Transparency = Transparency[Index] or 0
		else
			Stop.Transparency = Transparency or 0
		end
	end
	return Stops
end

function GradientPicker:Rebuild()
	table.sort(self.Stops, function(A, B)
		return A.Position < B.Position
	end)
	local Colors, Alphas = {}, {}
	local function Key(Time, Stop)
		table.insert(Colors, ColorSequenceKeypoint.new(Time, Stop.Color))
		table.insert(Alphas, NumberSequenceKeypoint.new(Time, Stop.Transparency))
	end
	local First, Last = self.Stops[1], self.Stops[#self.Stops]
	if First.Position > 0 then
		Key(0, First)
	end
	for _, Stop in self.Stops do
		Key(Stop.Position, Stop)
	end
	if Last.Position < 1 then
		Key(1, Last)
	end
	self.Value, self.Transparency = ColorSequence.new(Colors), NumberSequence.new(Alphas)
end

function GradientPicker:LoadStops(Stops)
	assert(#Stops >= 2 and #Stops <= MAX_STOPS, "GradientPicker: a gradient needs 2 to " .. MAX_STOPS .. " colors")
	for _, Old in self.Stops or {} do
		self:DropHandle(Old)
	end
	self.Stops = {}
	for _, Stop in Stops do
		self:NewStop(math.clamp(Stop.Position, 0, 1), Stop.Color, math.clamp(Stop.Transparency or 0, 0, 1))
	end
	self:Rebuild()
	self:Select(self.Stops[1])
end

function GradientPicker:NewStop(Position, Color, Transparency)
	local Stop = { Position = Position, Color = Color, Transparency = Transparency }
	table.insert(self.Stops, Stop)
	return Stop
end

function GradientPicker:DropHandle(Stop)
	if Stop.Handle then
		Stop.Handle:Destroy()
	end
end

function GradientPicker:Select(Stop)
	self.Selected = Stop
	self.Hue, self.Sat, self.Vib = Stop.Color:ToHSV()
end

function GradientPicker:Render()
	self.SwatchLook.Color, self.SwatchLook.Transparency = self.Value, self.Transparency
	SetLight(self.Light, 0.6 * (1 - self.Selected.Transparency))
	if self.LightLook then
		self.LightLook.Color = self.Value
	end
	if not self.Popup.IsOpen then
		return
	end
	self.BarLook.Color, self.BarLook.Transparency = self.Value, self.Transparency
	for Index, Stop in self.Stops do
		if not Stop.Handle then
			Stop.Handle = Dot(self.Bar, 12)
			Stop.Handle.BackgroundTransparency = 0
		end
		local Active = Stop == self.Selected
		Stop.Handle.Position = UDim2.fromScale(Stop.Position, 0.5)
		Stop.Handle.Size = UDim2.fromOffset(Active and 18 or 12, Active and 18 or 12)
		Stop.Handle.ZIndex = Active and 7 or 6
		Stop.Handle.BackgroundColor3 = Stop.Color
		if Active then
			self.StopLabel.Text = "Color " .. Index .. " of " .. #self.Stops
		end
	end
	self:RenderEditor(self.Selected.Color, self.Selected.Transparency)
end

function GradientPicker:Edit(Color, Transparency)
	self.Selected.Color = Color
	self.Selected.Transparency = Transparency or self.Selected.Transparency
	self:Rebuild()
	self:Publish()
end

function GradientPicker:SetValue(Colors, Transparency)
	self:SetStops(ToStops(Colors, Transparency))
end

--// Stops: list of { Position = 0..1, Color = Color3, Transparency = 0..1 }
function GradientPicker:SetStops(Stops)
	self:LoadStops(Stops)
	self:Publish()
end

--// Reads the stops, because a sequence creates a new table every time its keypoints are read
function GradientPicker:GetColorAt(Position)
	local From = self.Stops[1]
	if Position <= From.Position then
		return From.Color, From.Transparency
	end
	for Index = 2, #self.Stops do
		local To = self.Stops[Index]
		if Position <= To.Position then
			local Alpha = (Position - From.Position) / (To.Position - From.Position)
			return From.Color:Lerp(To.Color, Alpha), From.Transparency + (To.Transparency - From.Transparency) * Alpha
		end
		From = To
	end
	return From.Color, From.Transparency
end

function GradientPicker:AddStop(Position)
	if #self.Stops >= self.MaxColors then
		return nil
	end
	local Color, Transparency = self:GetColorAt(Position)
	local Stop = self:NewStop(Position, Color, Transparency)
	self:Rebuild()
	self:Select(Stop)
	self:Publish()
	return Stop
end

function GradientPicker:RemoveStop(Stop)
	if #self.Stops <= 2 then
		return
	end
	local Index = table.find(self.Stops, Stop)
	table.remove(self.Stops, Index)
	self:DropHandle(Stop)
	self:Rebuild()
	if self.Selected == Stop then
		self:Select(self.Stops[math.min(Index, #self.Stops)])
	end
	self:Publish()
end

function GradientPicker:Copy()
	Library.CopiedGradient = { self.Value, self.Transparency }
end

function GradientPicker:Paste()
	local Copied = Library.CopiedGradient
	if Copied then
		self:SetValue(Copied[1], self.HasAlpha and Copied[2] or nil)
	end
end

function Element:AddGradientPicker(Idx, Info)
	Info = Info or {}
	local Self = CreateColorPicker(GradientPicker, self, Idx, Info, 44, "gradient")
	Self.MaxColors = math.clamp(Info.MaxColors or 8, 2, MAX_STOPS)
	Self.SwatchLook = New("UIGradient", { Parent = Self.Swatch })

	local Default = Info.Default or ColorSequence.new(Library.Scheme.AccentColor, Library.Scheme.AccentColor2)
	Self:LoadStops(ToStops(Default, Info.Transparency))
	Self:Render()
	return Self
end

function GradientPicker:DressLight(Shadow)
	self.LightLook = New("UIGradient", { Color = self.Value, Parent = Shadow })
end

function GradientPicker:BuildPopup(Frame, Info)
	local Self = self
	ColorPicker.BuildPopup(Self, Frame, Info)
	Self.Bar = New("Frame", { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = -1, Active = true, BackgroundColor3 = WHITE, Parent = Frame })
	Corner(Self.Bar, "SmallCorner")
	Stripes(Self.Bar, 10)
	local BarFill = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Parent = Self.Bar })
	Corner(BarFill, "SmallCorner")
	Self.BarLook = New("UIGradient", { Parent = BarFill })

	local StopRow
	StopRow, Self.StopLabel = MakeRow(Frame, "", 20, { LayoutOrder = 0 })
	local Buttons = MakeAddons(StopRow, Self.StopLabel)
	Paint(Self.StopLabel, { TextColor3 = "MutedColor" })
	Self.StopLabel.TextSize = 13
	local AddButton = IconButton("plus", 20, Buttons, function()
		-- halfway to the next color, or to the one before the last
		local Index = math.min(table.find(Self.Stops, Self.Selected), #Self.Stops - 1)
		Self:AddStop((Self.Stops[Index].Position + Self.Stops[Index + 1].Position) / 2)
	end, { LayoutOrder = 1 })
	local RemoveButton = IconButton("trash", 20, Buttons, function()
		Self:RemoveStop(Self.Selected)
	end, { LayoutOrder = 2 })
	Hint(AddButton, function()
		return #Self.Stops >= Self.MaxColors and "This gradient is full" or "Add a color"
	end)
	Hint(RemoveButton, function()
		return #Self.Stops <= 2 and "A gradient needs two colors" or "Remove this color"
	end)

	local function At(Position)
		return math.clamp((Position.X - Self.Bar.AbsolutePosition.X) / Self.Bar.AbsoluteSize.X, 0, 1)
	end
	local function Nearest(Position)
		local Best, Distance = nil, 11 * Library.DPIScale
		for _, Stop in Self.Stops do
			local Away = math.abs(Stop.Position - At(Position)) * Self.Bar.AbsoluteSize.X
			if Away <= Distance then
				Best, Distance = Stop, Away
			end
		end
		return Best
	end
	local Grab
	OnDrag(Self.Bar, function(Position)
		local Stop = Nearest(Position)
		if Stop then
			Self:Select(Stop)
			Self:Render()
		elseif not Self:AddStop(At(Position)) then
			return false
		end
		Grab = Self.Selected.Position - At(Position)
	end, function(Position)
		local Wanted = math.clamp(At(Position) + Grab, 0, 1)
		if Wanted ~= Self.Selected.Position then
			Self.Selected.Position = Wanted
			Self:Rebuild()
			Self:Publish()
		end
	end)
	Self.Bar.InputBegan:Connect(function(Input)
		local Stop = Input.UserInputType == Enum.UserInputType.MouseButton2 and Nearest(Input.Position)
		if Stop then
			Self:RemoveStop(Stop)
		end
	end)
end

--// Settings box: a gear that opens more elements \\--
local Settings = Class("Settings", Container)

function Element:AddSettings(Info)
	local Host = self.Host or self
	if Host.Settings then
		return Host.Settings
	end
	local Addons = assert(Host:GetAddons(), Host.Type .. " does not support settings")
	Info = Info or {}

	local Self = setmetatable({ Host = Host, Items = {}, Visible = true }, Settings)
	Self.Button = IconButton("settings", 20, Addons, function()
		Self:Toggle()
	end, { LayoutOrder = 900 })
	Self.Popup = CreatePopup(Self.Button, { Width = Info.Width or 230 })
	Self.Container = Self.Popup:GetFrame() -- its elements can be added right away
	Self.Holder = Self.Container
	Pad(Self.Container, 10)
	List(Self.Container, 8)

	Host.Settings = Self
	table.insert(Host.Attached, Self)
	return Self
end

function Settings:Open()
	if not self.Host.Disabled then
		self.Popup:Open()
	end
end

function Settings:Close()
	self.Popup:Close()
end

function Settings:Toggle()
	if self.Popup.IsOpen then
		self:Close()
	else
		self:Open()
	end
end

function Settings:SetWidth(Width)
	self.Container.Size = UDim2.fromOffset(Width or 230, 0)
end

function Settings:Destroy()
	DestroyItems(self)
	self.Popup:Destroy()
	self.Button:Destroy()
	self.Host.Settings = nil
	local Index = table.find(self.Host.Attached, self)
	if Index then
		table.remove(self.Host.Attached, Index)
	end
end

--// Label \\--
local Label = Class("Label", Element)
Label.Store = "Labels"

function Container:AddLabel(First, Second, Third)
	local Idx, Info
	if type(First) == "table" then
		Info = First
	elseif type(Second) == "table" then
		Idx, Info = First, Second
	else
		Idx, Info = Third, { Text = First, DoesWrap = Second }
	end

	local Size = Info.Size or 15
	local Self = CreateElement(Label, self, Idx, Info, { Size = UDim2.new(1, 0, 0, math.max(Size + 6, 20)) })
	if Info.DoesWrap then
		Self.Holder.AutomaticSize = Enum.AutomaticSize.Y
		Self.Holder.Size = UDim2.fromScale(1, 0)
		Self.Label = New("TextLabel", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = Info.Text,
			TextSize = Size,
			TextWrapped = true,
			TextColor3 = "MutedColor",
			TextXAlignment = Info.TextXAlignment or (self.Centered and Enum.TextXAlignment.Center) or Enum.TextXAlignment.Left,
			Parent = Self.Holder,
		})
	else
		Self.Row, Self.Label = Self.Holder, MakeRowLabel(Self.Holder, Info.Text)
		Self.Label.TextSize = Size
	end
	return Self
end

function Label:SetSize(Size)
	self.Label.TextSize = Size
	if self.Row then
		self.Holder.Size = UDim2.new(1, 0, 0, math.max(Size + 6, 20))
	end
end

--// Button \\--
local Button = Class("Button", Element)
Button.Store = "Buttons"

--// The look shared by groupbox buttons, dialog buttons and the key box
local Variants = {
	Primary = { "AccentColor", "OnAccentColor" },
	Secondary = { "FieldColor", "FontColor" },
	Destructive = { "RedColor", "BackgroundColor" },
	Ghost = { "MainColor", "MutedColor" },
}

local function MakeButton(Parent, Text, Variant, Icon)
	local Colors = Variants[Variant] or Variants.Secondary
	local Self = {
		Colors = Colors,
		Frame = New("TextButton", {
			Size = UDim2.new(0, 0, 0, 30),
			BackgroundTransparency = Variant == "Ghost" and 1 or 0,
			BackgroundColor3 = Variant == "Primary" and WHITE or Colors[1],
			ClipsDescendants = true,
			Parent = Parent,
		}),
	}
	Corner(Self.Frame, "SmallCorner")
	if Variant == "Primary" then
		Gradient(Self.Frame)
		Glow(Self.Frame, 18, 0.55)
	elseif Variant == "Destructive" then
		Glow(Self.Frame, 18, 0.45, "RedColor")
	elseif Variant ~= "Ghost" then
		Self.Stroke = Stroke(Self.Frame)
		Self.Light = Glow(Self.Frame, 16, 0, "AccentColor")
	end
	local Inner = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = Self.Frame })
	List(Inner, 6, true, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	Pad(Inner, 8, 0)
	Self.Inner = Inner
	Self.Label = New("TextLabel", {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		Text = Text,
		TextColor3 = Colors[2],
		Parent = Inner,
	})
	New("UIFlexItem", { FlexMode = Enum.UIFlexMode.Shrink, Parent = Self.Label })
	Self.Label.TextTruncate = Enum.TextTruncate.AtEnd
	if Icon then
		Self.Icon = MakeIcon(Icon, 16, Inner, { LayoutOrder = 1, ImageColor3 = Colors[2] })
	end
	OnHover(Self.Frame, function(Hovering)
		if Self.Disabled then
			return
		elseif Colors == Variants.Secondary then
			Paint(Self.Frame, { BackgroundColor3 = Hovering and "HoverColor" or "FieldColor" }, 0.12)
			SetLight(Self.Light, Hovering and 0.45 or 0, 0.15)
		elseif Variant == "Ghost" then
			Paint(Self.Label, { TextColor3 = Hovering and "FontColor" or "MutedColor" }, 0.12)
		else
			Tween(Self.Frame, { BackgroundTransparency = Hovering and 0.15 or 0 }, 0.12)
		end
	end)
	return Self
end

local function ParseButton(First, Second)
	if type(First) == "table" then
		return First
	end
	if type(Second) == "table" then -- (Idx, Info)
		local Info = table.clone(Second)
		Info.Idx = First
		return Info
	end
	return { Text = First, Func = Second }
end

local function CreateButton(Box, Row, Info, Main)
	local Self = setmetatable({
		Idx = Info.Idx or Info.Text,
		Text = Info.Text,
		Func = Info.Func or Info.Callback,
		DoubleClick = Info.DoubleClick == true,
		Visible = Info.Visible ~= false,
		Disabled = Info.Disabled == true,
		Risky = Info.Risky == true,
		Tooltip = Info.Tooltip,
		DisabledTooltip = Info.DisabledTooltip,
		Listeners = {},
		Attached = {},
		Parent = Box,
		Row = Row,
		Main = Main,
	}, Button)

	Self.Holder = New("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundTransparency = 1,
		LayoutOrder = NextOrder(Row),
		Visible = Self.Visible,
		Parent = Row,
	})
	Fill(Self.Holder)
	List(Self.Holder, 0, true)
	Self.Visual = MakeButton(Self.Holder, Info.Text, "Secondary", Info.Icon)
	Fill(Self.Visual.Frame)
	Self.Label = Self.Visual.Label

	Self.Visual.Frame.MouseButton1Click:Connect(function()
		if Self.Disabled then
			return
		end
		if Self.DoubleClick and not Self.Confirming then
			Self.Confirming = true
			Self.Label.Text = "Are you sure?"
			Paint(Self.Label, { TextColor3 = "AccentColor" })
			task.delay(1.5, function()
				Self.Confirming = false
				Self.Label.Text = Self.Text
				Self:Render()
			end)
			return
		end
		Self.Confirming = false
		Self:Click()
	end)
	Hint(Self.Holder, function()
		return Self.Disabled and Self.DisabledTooltip or Self.Tooltip
	end)

	table.insert(Box.Items, Self)
	if Self.Idx ~= nil then
		Library.Buttons[Self.Idx] = Self
	end
	Self:Render()
	return Self
end

function Button:GetAddons()
	if not self.Addons then
		self.Addons = New("Frame", {
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			Parent = self.Holder,
		})
		List(self.Addons, 6, true)
		New("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = self.Addons })
	end
	return self.Addons
end

function Button:Click(FromKeyPicker)
	Library:SafeCallback(self.Func, FromKeyPicker or false)
end

function Button:Render()
	self.Visual.Disabled = self.Disabled
	Paint(self.Label, { TextColor3 = self:TextColor() })
	Paint(self.Visual.Frame, { BackgroundColor3 = self.Disabled and "MainColor" or "FieldColor" })
	if self.Visual.Icon then
		PaintIcon(self.Visual.Icon, self.Disabled and "FaintColor" or self.Risky and "RedColor" or "MutedColor")
	end
end

function Button:SetIcon(Icon)
	if self.Visual.Icon then
		self.Visual.Icon:Destroy()
		self.Visual.Icon = nil
	end
	if Icon then
		self.Visual.Icon = MakeIcon(Icon, 16, self.Visual.Inner, { LayoutOrder = 1 })
	end
end

function Button:AddButton(...)
	return CreateButton(self.Parent, self.Row, ParseButton(...), self.Main or self)
end

function Button:Destroy()
	Element.Destroy(self)
	if not self.Row:FindFirstChildWhichIsA("GuiObject") then
		self.Row:Destroy()
	end
end

function Container:AddButton(...)
	local Info = ParseButton(...)
	local Row = New("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = NextOrder(self.Container),
		Parent = self.Container,
	})
	List(Row, 6, true)
	-- the row must disappear with its buttons, or it leaves a gap
	local Self = CreateButton(self, Row, Info)
	local function Update()
		local Any = false
		for _, Child in Row:GetChildren() do
			Any = Any or (Child:IsA("GuiObject") and Child.Visible)
		end
		Row.Visible = Any
	end
	local function Watch(Child)
		if Child:IsA("GuiObject") then
			Child:GetPropertyChangedSignal("Visible"):Connect(Update)
			Update()
		end
	end
	Row.ChildAdded:Connect(Watch)
	Watch(Self.Holder)
	return Self
end

--// Toggle and checkbox \\--
local Toggle = Class("Toggle", Element)
Toggle.Store = "Toggles"

local function CreateToggle(Box, Idx, Info, IsCheckbox)
	local Self = CreateElement(Toggle, Box, Idx, Info, nil, "TextButton")
	Self.Value = Info.Default == true
	local Row = Self.Holder
	Self.Row, Self.Label = Row, MakeRowLabel(Row, Info.Text)

	local Size = IsCheckbox and UDim2.fromOffset(18, 18) or UDim2.fromOffset(34, 18)
	local Track = New("TextButton", {
		Size = Size,
		LayoutOrder = IsCheckbox and 0 or 1000,
		BackgroundTransparency = 0,
		BackgroundColor3 = "FieldColor",
		Parent = IsCheckbox and Row or Self:GetAddons(),
	})
	Self:GetAddons()
	Self.Track, Self.Radius = Track, IsCheckbox and UDim.new(0, 5) or UDim.new(1, 0)
	Corner(Track, Self.Radius)
	Self.Stroke = Stroke(Track)

	if IsCheckbox then
		Self.Check = MakeIcon("check", 14, Track, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ImageColor3 = "OnAccentColor",
			ImageTransparency = 1,
			ZIndex = 2,
		})
	else
		Self.Knob = New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = "MutedColor",
			ZIndex = 2,
			Parent = Track,
		})
		Corner(Self.Knob, UDim.new(1, 0))
	end

	local function Click()
		if not Self.Disabled then
			Self:SetValue(not Self.Value)
		end
	end
	Row.MouseButton1Click:Connect(Click)
	Track.MouseButton1Click:Connect(Click)
	OnHover(Row, function(Hovering)
		if not Self.Disabled then
			Paint(Self.Stroke, { Color = Hovering and "FaintColor" or "OutlineColor" }, 0.12)
		end
	end)
	Self:Render()
	return Self
end

function Toggle:TextColor()
	if not self.Disabled and not self.Risky and not self.Value then
		return "MutedColor"
	end
	return Element.TextColor(self)
end

function Toggle:Render()
	Element.Render(self)
	if self.Value and not self.Accent then -- the lit part, created the first time it is on
		self.Accent = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Parent = self.Track })
		Corner(self.Accent, self.Radius)
		Gradient(self.Accent, self.Check and 45 or 0)
		self.Light = Glow(self.Accent, 14, 0)
	end
	if self.Accent then
		Tween(self.Accent, { BackgroundTransparency = self.Value and (self.Disabled and 0.6 or 0) or 1 }, 0.15)
		SetLight(self.Light, self.Value and not self.Disabled and 0.7 or 0, 0.15)
	end
	if self.Check then
		Tween(self.Check, { [self.Check:IsA("TextLabel") and "TextTransparency" or "ImageTransparency"] = self.Value and 0 or 1 }, 0.15)
	else
		Paint(self.Knob, {
			Position = UDim2.new(0, self.Value and 19 or 3, 0.5, 0),
			BackgroundColor3 = self.Value and "OnAccentColor" or self.Disabled and "FaintColor" or "MutedColor",
		}, 0.18)
	end
end

function Toggle:SetValue(Value)
	self.Value = Value == true
	self:Render()
	for _, Attached in self.Attached do
		if Attached.SyncToggleState then
			Attached.Toggled = self.Value
			Attached:Update()
		end
	end
	self:Fire(self.Value)
end

function Container:AddCheckbox(Idx, Info)
	return CreateToggle(self, Idx, Info or {}, true)
end

function Container:AddToggle(Idx, Info)
	return CreateToggle(self, Idx, Info or {}, Library.ForceCheckbox)
end

--// Label row above a full-width control, used by inputs, dropdowns and sliders
local function MakeLabeled(Self, Text)
	Self.Holder.AutomaticSize = Enum.AutomaticSize.Y
	Self.Holder.Size = UDim2.fromScale(1, 0)
	List(Self.Holder, 5)
	Self.Row, Self.Label = MakeRow(Self.Holder, Text, 18, { LayoutOrder = 1, Visible = Text ~= nil and Text ~= "" })
end

--// Input \\--
local Input = Class("Input", Element)
Input.Store = "Options"

function Container:AddInput(Idx, Info)
	Info = Info or {}
	local Self = CreateElement(Input, self, Idx, Info)
	Self.Value = Info.Default ~= nil and tostring(Info.Default) or ""
	Self.Numeric, Self.Finished, Self.MaxLength = Info.Numeric == true, Info.Finished == true, Info.MaxLength
	Self.AllowEmpty, Self.EmptyReset = Info.AllowEmpty ~= false, Info.EmptyReset or "---"
	Self.VerifyValue = Info.VerifyValue

	MakeLabeled(Self, Info.Text)
	Self.Box = TextField(Self.Holder, {
		Size = UDim2.new(1, 0, 0, 30),
		LayoutOrder = 2,
		PlaceholderText = Info.Placeholder or "",
		ClearTextOnFocus = Info.ClearTextOnFocus == true,
		Text = Self.Value,
	})

	local Box = Self.Box
	Box:GetPropertyChangedSignal("Text"):Connect(function()
		if Self.Updating then
			return
		end
		if Self.MaxLength and (utf8.len(Box.Text) or #Box.Text) > Self.MaxLength then
			Box.Text = Box.Text:sub(1, (utf8.offset(Box.Text, Self.MaxLength + 1) or #Box.Text + 1) - 1)
			return
		end
		if Self.Numeric and not Box.Text:match("^%-?%d*%.?%d*$") then
			Box.Text = Self.LastText or Self.Value
			return
		end
		Self.LastText = Box.Text
		-- "-" and "." are unfinished numbers: keep showing them, but do not report them
		if not Self.Finished and Box:IsFocused() and (not Self.Numeric or Box.Text == "" or tonumber(Box.Text)) then
			Self:Commit(Box.Text, true)
		end
	end)
	Box.FocusLost:Connect(function(Enter)
		if Self.Finished and Enter then
			Self:Commit(Box.Text)
			if Info.ClearTextOnBlur then
				Self:Show("")
			end
		else
			if not Self.Finished and Box.Text == "" and not Self.AllowEmpty then
				Self:Commit("")
			end
			Self:Show(Info.ClearTextOnBlur and "" or Self.Value)
		end
	end)
	Self:Render()
	return Self
end

function Input:Show(Text)
	self.Updating = true
	self.Box.Text = Text
	self.LastText = Text
	self.Updating = false
end

function Input:Commit(Text, Typing)
	if Text == "" and not self.AllowEmpty then
		if Typing then
			return
		end
		Text = self.EmptyReset
	elseif self.Numeric and Text ~= "" and not tonumber(Text) then
		return self:Show(self.Value)
	end
	if self.VerifyValue and not Library:SafeCallback(self.VerifyValue, Text) then
		if not Typing then
			self:Show(self.Value)
		end
		return
	end
	local Changed = self.Value ~= Text
	self.Value = Text
	if not Typing then
		self:Show(Text)
	end
	if Changed or self.Finished then
		self:Fire(Text)
	end
end

function Input:SetValue(Text)
	self:Commit(tostring(Text == nil and "" or Text))
end

function Input:Render()
	Element.Render(self)
	self.Box.TextEditable = not self.Disabled
	Paint(self.Box, { TextColor3 = self:TextColor() })
end

--// Slider \\--
local Slider = Class("Slider", Element)
Slider.Store = "Options"

function Container:AddSlider(Idx, Info)
	Info = Info or {}
	local Self = CreateElement(Slider, self, Idx, Info)
	Self.Min, Self.Max = Info.Min or 0, Info.Max or 100
	Self.Rounding, Self.Compact, Self.HideMax = Info.Rounding or 0, Info.Compact == true, Info.HideMax == true
	Self.Prefix, Self.Suffix = Info.Prefix or "", Info.Suffix or ""
	Self.FormatDisplayValue = Info.FormatDisplayValue

	local Track
	if Self.Compact then
		Self.Holder.Size = UDim2.new(1, 0, 0, 26)
		Track = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = "FieldColor", ClipsDescendants = true, Parent = Self.Holder })
		Corner(Track, "SmallCorner")
		Stroke(Track)
		Self.Bar = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.55, Parent = Track })
		Corner(Self.Bar, "SmallCorner")
		Gradient(Self.Bar)
		Self.Row, Self.Label = MakeRow(Track, Info.Text, 0, { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), ZIndex = 3 })
	else
		MakeLabeled(Self, Info.Text)
			-- the pressable area is taller than the visible bar
		Track = New("TextButton", { Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 2, Parent = Self.Holder })
		local Rail = New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = "HoverColor",
			Parent = Track,
		})
		Corner(Rail, UDim.new(1, 0))
		Self.Bar = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, Parent = Rail })
		Corner(Self.Bar, UDim.new(1, 0))
		Gradient(Self.Bar)
		Self.Light = BarGlow(Self.Bar)
		Self.Knob = New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = "FontColor",
			ZIndex = 2,
			Parent = Track,
		})
		Corner(Self.Knob, UDim.new(1, 0))
	end

	Self.Box = New("TextBox", {
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 1000,
		TextSize = 14,
		TextColor3 = "MutedColor",
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = Self:GetAddons(),
	})
	Self.Box.Focused:Connect(function()
		Self.Editing = true
		Self.Box.Text = tostring(Self.Value)
	end)
	Self.Box.FocusLost:Connect(function()
		Self.Editing = false
		local Number = tonumber(Self.Box.Text:match("%-?%d+%.?%d*"))
		if Number then
			Self:SetValue(Number)
		else
			Self:Render()
		end
	end)
	if Info.AllowRightClickInput ~= false then
		Track.MouseButton2Click:Connect(function()
			if not Self.Disabled then
				Self.Box:CaptureFocus()
			end
		end)
	end

	OnDrag(Track, function()
		return not Self.Disabled
	end, function(Position)
		local Percent = math.clamp((Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
		Self:SetValue(Self.Min + (Self.Max - Self.Min) * Percent, true)
	end)

	Self.Value = Self:Snap(Info.Default or Self.Min)
	Self:Render()
	return Self
end

function Slider:Snap(Number)
	return math.clamp(Round(Number, self.Rounding), self.Min, self.Max)
end

function Slider:Render()
	Element.Render(self)
	local Range = self.Max - self.Min
	local Percent = Range > 0 and (self.Value - self.Min) / Range or 0
	local Accent = self.Disabled and 0.7 or self.Compact and 0.55 or 0
	Tween(self.Bar, { Size = UDim2.fromScale(Percent, 1), BackgroundTransparency = Accent }, 0.1)
	if self.Knob then
		SetLight(self.Light, (self.Disabled or Percent == 0) and 0 or 0.75)
		Tween(self.Knob, { Position = UDim2.new(Percent, 6 - 12 * Percent, 0.5, 0) }, 0.1)
		Paint(self.Knob, { BackgroundColor3 = self.Disabled and "FaintColor" or "FontColor" })
	end
	self.Box.TextEditable = not self.Disabled
	if self.Editing then
		return
	end
	local Custom = self.FormatDisplayValue and Library:SafeCallback(self.FormatDisplayValue, self, self.Value)
	if Custom ~= nil then
		self.Box.Text = tostring(Custom)
	else
		local Shown = self.Prefix .. string.format("%." .. self.Rounding .. "f", self.Value) .. self.Suffix
		self.Box.Text = self.HideMax and Shown or Shown .. " / " .. self.Prefix .. tostring(self.Max) .. self.Suffix
	end
end

function Slider:SetValue(Number, OnlyIfChanged)
	Number = tonumber(Number)
	if not Number then
		return
	end
	local Value = self:Snap(Number)
	local Changed = Value ~= self.Value
	self.Value = Value
	if Changed or not OnlyIfChanged then
		self:Render()
	end
	if Changed then
		self:Fire(Value)
	end
end

function Slider:SetMin(Min)
	self.Min = Min
	self:SetValue(self.Value)
end

function Slider:SetMax(Max)
	self.Max = Max
	self:SetValue(self.Value)
end

function Slider:SetPrefix(Prefix)
	self.Prefix = Prefix
	self:Render()
end

function Slider:SetSuffix(Suffix)
	self.Suffix = Suffix
	self:Render()
end

--// Graph: a smooth curve through points the player can drag \\--
local Graph = Class("Graph", Element)
Graph.Store = "Options"

function Container:AddGraph(Idx, Info)
	Info = Info or {}
	local Self = CreateElement(Graph, self, Idx, Info)
	Self.MinX, Self.MaxX = Info.MinX or 0, Info.MaxX or 1
	Self.MinY, Self.MaxY = Info.MinY or 0, Info.MaxY or 1
	assert(Self.MaxX > Self.MinX and Self.MaxY > Self.MinY, "AddGraph: MaxX and MaxY must be larger than MinX and MinY")
	Self.Rounding = Info.Rounding or 2
	Self.FixedEnds, Self.LockPoints = Info.FixedEnds ~= false, Info.LockPoints == true
	Self.MaxPoints = math.clamp(Info.MaxPoints or 8, 2, 50) -- Path2D takes 50 points
	Self.FormatDisplayValue = Info.FormatDisplayValue

	MakeLabeled(Self, Info.Text)
	Self.Readout = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 900, TextSize = 14, TextColor3 = "MutedColor", Parent = Self:GetAddons() })
	local ResetButton = IconButton("rotate-ccw", 22, Self.Addons, function()
		if not Self.Disabled then
			Self:Reset()
		end
	end, { LayoutOrder = 1000 })
	Hint(ResetButton, function()
		return "Reset curve"
	end)

	Self.Plot = New("TextButton", { Size = UDim2.new(1, 0, 0, Info.Height or 150), LayoutOrder = 2, BackgroundTransparency = 0, BackgroundColor3 = "FieldColor", Parent = Self.Holder })
	Corner(Self.Plot, "SmallCorner")
	Stroke(Self.Plot)
	-- the margin keeps points on the border fully visible
	Self.Area = New("Frame", { Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 1, -24), BackgroundTransparency = 1, Parent = Self.Plot })
	local Columns, Rows = Info.Columns or 4, Info.Rows or 4
	for Index = 0, Columns do
		New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(Index / Columns, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = "OutlineColor", Parent = Self.Area })
	end
	for Index = 0, Rows do
		New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, Index / Rows), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = "OutlineColor", Parent = Self.Area })
	end
	-- a path cannot have a UIShadow, so its glow is made of wider, fainter paths
	Self.Paths = {}
	for Index, Layer in { { 16, 0.07 }, { 10, 0.12 }, { 6, 0.2 }, { 3 } } do
		local Path = New("Path2D", { Thickness = Layer[1], Color3 = WHITE, ZIndex = Index + 1, Parent = Self.Area })
		local Look = Gradient(Path)
		if Layer[2] then
			SetLight({ Parent = Look, Inst = Look, Strength = 0 }, Layer[2])
		end
		Self.Paths[Index] = Path
	end
	Self.Handles = {}

	Self:LoadPoints(Info.Default or { Vector2.new(Self.MinX, Self.MinY), Vector2.new(Self.MaxX, Self.MaxY) })
	Self.Default = Self.Value
	Self:ConnectInput()
	Self:Render()
	return Self
end

--// Accepts Vector2 or { X, Y }. Sorts by X and keeps everything inside the limits
function Graph:LoadPoints(Points)
	local Clean = {}
	for _, Point in Points do
		local X, Y = Point.X or Point[1], Point.Y or Point[2]
		table.insert(Clean, Vector2.new(math.clamp(X, self.MinX, self.MaxX), math.clamp(Y, self.MinY, self.MaxY)))
	end
	table.sort(Clean, function(A, B)
		return A.X < B.X
	end)
	for Index = #Clean, 2, -1 do -- a curve has one height per position
		if Clean[Index].X - Clean[Index - 1].X < self:Gap() / 2 then
			table.remove(Clean, Index)
		end
	end
	assert(#Clean >= 2 and #Clean <= 50, "Graph: a curve needs 2 to 50 points at different X positions")
	if self.FixedEnds then
		Clean[1] = Vector2.new(self.MinX, Clean[1].Y)
		Clean[#Clean] = Vector2.new(self.MaxX, Clean[#Clean].Y)
	end
	self.Value = Clean
end

--// Smallest horizontal distance between two points
function Graph:Gap()
	return (self.MaxX - self.MinX) / 100
end

--// Slope of the curve at every point. The harmonic mean keeps it from overshooting between points
local function Slopes(Points)
	local Steps, Result = {}, {}
	for Index = 1, #Points - 1 do
		local From, To = Points[Index], Points[Index + 1]
		Steps[Index] = (To.Y - From.Y) / (To.X - From.X)
	end
	Result[1], Result[#Points] = Steps[1], Steps[#Steps]
	for Index = 2, #Points - 1 do
		local Before, After = Steps[Index - 1], Steps[Index]
		Result[Index] = Before * After > 0 and 2 * Before * After / (Before + After) or 0
	end
	return Result
end

--// Scripts read the curve every frame, so the slopes are kept until the points change
function Graph:GetSlopes()
	if self.SlopesOf ~= self.Value then
		self.Slopes, self.SlopesOf = Slopes(self.Value), self.Value
	end
	return self.Slopes
end

--// Height of the curve at X
function Graph:GetValueAt(X)
	local Points, Slope = self.Value, self:GetSlopes()
	X = math.clamp(X, Points[1].X, Points[#Points].X)
	for Index = 2, #Points do
		local From, To = Points[Index - 1], Points[Index]
		if X <= To.X then
			local Width = To.X - From.X
			local T = (X - From.X) / Width
			local T2, T3 = T * T, T * T * T
			return (2 * T3 - 3 * T2 + 1) * From.Y
				+ (T3 - 2 * T2 + T) * Width * Slope[Index - 1]
				+ (3 * T2 - 2 * T3) * To.Y
				+ (T3 - T2) * Width * Slope[Index]
		end
	end
	return Points[#Points].Y
end

function Graph:Render()
	Element.Render(self)
	local Points, Slope = self.Value, self:GetSlopes()
	local Width, Height = self.MaxX - self.MinX, self.MaxY - self.MinY
	local Controls = {}
	for Index, Point in Points do
		local X, Y = (Point.X - self.MinX) / Width, 1 - (Point.Y - self.MinY) / Height
		-- handles a third of the way to the next point draw exactly the curve GetValueAt computes
		local function Tangent(Neighbor)
			local Reach = Neighbor and (Neighbor.X - Point.X) / 3 or 0
			return UDim2.fromScale(Reach / Width, -Slope[Index] * Reach / Height)
		end
		Controls[Index] = Path2DControlPoint.new(UDim2.fromScale(X, Y), Tangent(Points[Index - 1]), Tangent(Points[Index + 1]))

		local Handle = self.Handles[Index]
		if not Handle then
			Handle = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = "AccentColor", ZIndex = 8, Parent = self.Area })
			Corner(Handle, UDim.new(1, 0))
			New("UIStroke", { Color = "FieldColor", Thickness = 2, Parent = Handle })
			Glow(Handle, 16, 0.8, "AccentColor")
			self.Handles[Index] = Handle
		end
		local Active = self.Grabbed == Index
		Handle.Position = UDim2.fromScale(X, Y)
		Handle.Size = UDim2.fromOffset(Active and 16 or 12, Active and 16 or 12)
		Paint(Handle, { BackgroundColor3 = self.Disabled and "FaintColor" or Active and "FontColor" or "AccentColor" })
	end
	for Index = #self.Handles, #Points + 1, -1 do
		self.Handles[Index]:Destroy()
		self.Handles[Index] = nil
	end
	for Index, Path in self.Paths do
		Path:SetControlPoints(Controls)
		Path.Visible = not self.Disabled or Index == #self.Paths
	end
	self.Paths[#self.Paths].UIGradient.Transparency = NumberSequence.new(self.Disabled and 0.6 or 0)

	local Point = self.Grabbed and Points[self.Grabbed]
	if Point then
		local Custom = self.FormatDisplayValue and Library:SafeCallback(self.FormatDisplayValue, self, Point.X, Point.Y)
		self.Readout.Text = Custom ~= nil and tostring(Custom) or Round(Point.X, self.Rounding) .. ", " .. Round(Point.Y, self.Rounding)
	else
		self.Readout.Text = ""
	end
end

function Graph:ConnectInput()
	local function FromScreen(Position)
		local Offset, Size = Vector2.new(Position.X, Position.Y) - self.Area.AbsolutePosition, self.Area.AbsoluteSize
		return Vector2.new(
			math.clamp(self.MinX + Offset.X / Size.X * (self.MaxX - self.MinX), self.MinX, self.MaxX),
			math.clamp(self.MaxY - Offset.Y / Size.Y * (self.MaxY - self.MinY), self.MinY, self.MaxY)
		)
	end
	local function Nearest(Position)
		local Best, Distance = nil, 16 * Library.DPIScale
		for Index, Handle in self.Handles do
			local Center = Handle.AbsolutePosition + Handle.AbsoluteSize / 2
			local Away = (Vector2.new(Position.X, Position.Y) - Center).Magnitude
			if Away <= Distance then
				Best, Distance = Index, Away
			end
		end
		return Best
	end

	local Offset, LastIndex, LastTime = Vector2.zero, nil, 0
	OnDrag(self.Plot, function(Position)
		if self.Disabled then
			return false
		end
		local Index, At = Nearest(Position), FromScreen(Position)
		if Index and Index == LastIndex and os.clock() - LastTime < 0.35 then -- double tap, for touch
			LastIndex = nil
			self:RemovePoint(Index)
			return false
		end
		if not Index then
			Index = self:AddPoint(At)
			if not Index then
				return false
			end
		end
		LastIndex, LastTime = Index, os.clock()
		self.Grabbed = Index
		Offset = self.Value[Index] - At
		self:Render()
	end, function(Position)
		self:MovePoint(self.Grabbed, FromScreen(Position) + Offset)
	end, function()
		self.Grabbed = nil
		self:Render()
	end)
	self.Plot.InputBegan:Connect(function(Input)
		local Index = Input.UserInputType == Enum.UserInputType.MouseButton2 and not self.Disabled and Nearest(Input.Position)
		if Index then
			self:RemovePoint(Index)
		end
	end)
end

function Graph:Publish(Points)
	self.Value = Points
	self:Render()
	self:Fire(Points)
end

--// Returns the index of the new point, or nil when it does not fit
function Graph:AddPoint(Point)
	if self.LockPoints or #self.Value >= self.MaxPoints then
		return nil
	end
	local Index = 1
	while self.Value[Index] and self.Value[Index].X < Point.X do
		Index += 1
	end
	local Before, After = self.Value[Index - 1], self.Value[Index]
	if (Before and Point.X - Before.X < self:Gap()) or (After and After.X - Point.X < self:Gap()) then
		return nil
	end
	local Points = table.clone(self.Value)
	table.insert(Points, Index, Point)
	self:Publish(Points)
	return Index
end

function Graph:MovePoint(Index, Wanted)
	local Points = table.clone(self.Value)
	local Low = Points[Index - 1] and Points[Index - 1].X + self:Gap() or self.MinX
	local High = Points[Index + 1] and Points[Index + 1].X - self:Gap() or self.MaxX
	local IsEnd = Index == 1 or Index == #Points
	local X = self.FixedEnds and IsEnd and Points[Index].X or math.clamp(Round(Wanted.X, self.Rounding), Low, math.max(Low, High))
	Points[Index] = Vector2.new(X, math.clamp(Round(Wanted.Y, self.Rounding), self.MinY, self.MaxY))
	if Points[Index] ~= self.Value[Index] then
		self:Publish(Points)
	end
end

function Graph:RemovePoint(Index)
	local IsEnd = Index == 1 or Index == #self.Value
	if self.LockPoints or #self.Value <= 2 or (self.FixedEnds and IsEnd) then
		return
	end
	local Points = table.clone(self.Value)
	table.remove(Points, Index)
	self.Grabbed = nil
	self:Publish(Points)
end

function Graph:SetValue(Points)
	self.Grabbed = nil
	self:LoadPoints(Points)
	self:Publish(self.Value)
end

function Graph:Reset()
	self:SetValue(self.Default)
end

function Graph:SetHeight(Height)
	self.Plot.Size = UDim2.new(1, 0, 0, Height)
end

--// Dropdown \\--
local Dropdown = Class("Dropdown", Element)
Dropdown.Store = "Options"

function Library:DropdownDivider(Title)
	return { MercuryDivider = true, Title = Title }
end

local function IsDivider(Value)
	return type(Value) == "table" and Value.MercuryDivider == true
end

local function AsTable(Value)
	return type(Value) == "table" and not IsDivider(Value) and Value or { Value }
end

function Dropdown:IsDictionary()
	return #self.Values == 0 and next(self.Values) ~= nil
end

function Dropdown:LabelOf(Value, Format)
	local Text = self:IsDictionary() and self.Values[Value] or Value
	local Custom = (Format or self.FormatValue) and Library:SafeCallback(Format or self.FormatValue, Value)
	return tostring(Custom ~= nil and Custom or Text)
end

function Dropdown:IsDisabledValue(Value)
	return table.find(self.DisabledValues, Value) ~= nil or (self:IsDictionary() and table.find(self.DisabledValues, self.Values[Value]) ~= nil)
end

--// Rows in display order: { Value = any } or { Divider = true, Title = string? }
function Dropdown:Entries()
	local Entries = {}
	if self:IsDictionary() then
		for Key in self.Values do
			table.insert(Entries, { Value = Key })
		end
		table.sort(Entries, function(A, B)
			return tostring(self.Values[A.Value]) < tostring(self.Values[B.Value])
		end)
	else
		for _, Value in ipairs(self.Values) do
			table.insert(Entries, IsDivider(Value) and { Divider = true, Title = Value.Title } or { Value = Value })
		end
	end
	if self.KeepDisabledValuePosition or #self.DisabledValues == 0 then
		return Entries
	end

	-- disabled values go to the end of their own section
	local Sorted, Later = {}, {}
	for _, Entry in Entries do
		if Entry.Divider then
			table.move(Later, 1, #Later, #Sorted + 1, Sorted)
			table.clear(Later)
			table.insert(Sorted, Entry)
		else
			table.insert(self:IsDisabledValue(Entry.Value) and Later or Sorted, Entry)
		end
	end
	return table.move(Later, 1, #Later, #Sorted + 1, Sorted)
end

--// A value from the list, or the value at a list index
function Dropdown:Find(Value)
	if Value == nil then
		return nil
	elseif self:IsDictionary() then
		return self.Values[Value] ~= nil and Value or nil
	elseif table.find(self.Values, Value) and not IsDivider(Value) then
		return Value
	end
	local AtIndex = type(Value) == "number" and self.Values[Value]
	return AtIndex and not IsDivider(AtIndex) and AtIndex or nil
end

function Dropdown:Normalize(Value)
	if not self.Multi then
		return self:Find(Value)
	end
	local Selected = {}
	for Key, Item in AsTable(Value) do
		-- { "A", "B" } or { A = true, B = true }
		local Found = self:Find(type(Item) == "boolean" and (Item and Key or nil) or (type(Item) ~= "boolean" and Item or nil))
		if Found ~= nil then
			Selected[Found] = true
		end
	end
	return Selected
end

local function SameSelection(A, B)
	if type(A) ~= "table" or type(B) ~= "table" then
		return A == B
	end
	for Key in A do
		if not B[Key] then
			return false
		end
	end
	for Key in B do
		if not A[Key] then
			return false
		end
	end
	return true
end

function Dropdown:IsSelected(Value)
	if self.Multi then
		return self.Value[Value] == true
	end
	return self.Value == Value
end

function Dropdown:GetActiveValues(Count)
	local Active = {}
	for _, Entry in self:Entries() do
		if not Entry.Divider and self:IsSelected(Entry.Value) then
			table.insert(Active, Entry.Value)
		end
	end
	return Count and #Active or Active
end

function Dropdown:Render()
	Element.Render(self)
	local Labels = {}
	for _, Value in self:GetActiveValues() do
		table.insert(Labels, self:LabelOf(Value, self.FormatDisplayValue))
	end
	self.Display.Text = #Labels > 0 and table.concat(Labels, ", ") or "None"
	Paint(self.Display, { TextColor3 = self.Disabled and "FaintColor" or #Labels > 0 and "FontColor" or "MutedColor" })
	for _, Row in self.Rows do
		Row.Update()
	end
end

function Dropdown:SetValue(Value)
	local New = self:Normalize(Value)
	if New == nil and Value ~= nil then
		return -- not in the list
	end
	local Changed = not SameSelection(self.Value, New)
	self.Value = New
	self:Render()
	if Changed then
		self:Fire(self.Value)
	end
end

function Dropdown:Choose(Value, State)
	if self:IsDisabledValue(Value) then
		return
	end
	if self.Multi then
		local Selected = table.clone(self.Value)
		Selected[Value] = State or nil
		if next(Selected) == nil and not self.AllowNull then
			return
		end
		self:SetValue(Selected)
	elseif State then
		self:SetValue(Value)
	elseif self.AllowNull then
		self:SetValue(nil)
	end
end

function Dropdown:ClearList()
	for _, Row in self.Rows do
		Row.Frame:Destroy()
	end
	self.Rows = {}
end

function Dropdown:BuildList()
	self:ClearList()

	local Query = self.SearchBox and self.SearchBox.Text:lower() or ""
	local PendingDivider
	local Widest = 0

	local function Divider(Entry)
		local Frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, Entry.Title and 22 or 7),
			BackgroundTransparency = 1,
			LayoutOrder = #self.Rows + 1,
			Parent = self.ListFrame,
		})
		if Entry.Title then
			New("TextLabel", { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), Text = Entry.Title, TextSize = 12, TextColor3 = "FaintColor", FontFace = "BoldFont", Parent = Frame })
		else
			New("Frame", { Size = UDim2.new(1, -8, 0, 1), Position = UDim2.new(0, 4, 0.5, 0), BackgroundColor3 = "OutlineColor", Parent = Frame })
		end
		table.insert(self.Rows, { Frame = Frame, Update = function() end })
	end

	for _, Entry in self:Entries() do
		if Entry.Divider then
			PendingDivider = Entry
			continue
		end
		local Value = Entry.Value
		local Text = self:LabelOf(Value, self.FormatListValue)
		if Query ~= "" and not StripTags(Text):lower():find(Query, 1, true) then
			continue
		end
		if PendingDivider then
			Divider(PendingDivider)
			PendingDivider = nil
		end

		local Disabled = self:IsDisabledValue(Value)
		local Item = New("TextButton", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = "HoverColor",
			LayoutOrder = #self.Rows + 1,
			Parent = self.ListFrame,
		})
		Corner(Item, "SmallCorner")
		Pad(Item, 8, 0)
		List(Item, 8, true)
		local Image = self.ValueImages[Value] or self.ValueImages[Text]
		if Image then
			local Icon = MakeIcon(Image, 18, Item, { LayoutOrder = 1 })
			Corner(Icon, UDim.new(0, 4))
		end
		local ItemLabel = New("TextLabel", { Size = UDim2.fromScale(0, 1), LayoutOrder = 2, Text = Text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = Item })
		Fill(ItemLabel)
		local Check = MakeIcon("check", 14, Item, { LayoutOrder = 3, ImageColor3 = "AccentColor" })

		local Row = { Frame = Item }
		function Row.Update()
			local Selected = self:IsSelected(Value)
			Check.Visible = Selected
			Paint(ItemLabel, { TextColor3 = Disabled and "FaintColor" or Selected and "FontColor" or "MutedColor" })
		end
		Row.Update()
		table.insert(self.Rows, Row)

		if self.AutoWidth then
			Widest = math.max(Widest, (Library:GetTextBounds(Text, Library.Scheme.Font, 15)) + (Image and 84 or 58))
		end
		OnHover(Item, function(Hovering)
			Item.BackgroundTransparency = Hovering and not Disabled and 0 or 1
			if Hovering and self.Dragging ~= nil then
				self:Choose(Value, self.Dragging)
			end
		end)
		Item.MouseButton1Down:Connect(function()
			if self.Multi and self.DragSelect then
				self.Dragging = not self:IsSelected(Value)
				local Ended
				Ended = UserInputService.InputEnded:Connect(function(Released)
					if IsPress(Released) then
						self.Dragging = nil
						Ended:Disconnect()
					end
				end)
				self:Choose(Value, self.Dragging)
			end
		end)
		Item.MouseButton1Click:Connect(function()
			if Disabled or (self.Multi and self.DragSelect) then
				return
			end
			self:Choose(Value, not self:IsSelected(Value))
			if not self.Multi then
				self.Popup:Close()
			end
		end)
	end

	if #self.Rows == 0 then
		local Empty = New("TextLabel", { Size = UDim2.new(1, 0, 0, 26), Text = Query ~= "" and "No matches" or "Nothing to choose from", TextColor3 = "FaintColor", TextXAlignment = Enum.TextXAlignment.Center, Parent = self.ListFrame })
		table.insert(self.Rows, { Frame = Empty, Update = function() end })
	end
	if Query ~= "" then
		return -- keep the size while searching, so the list does not jump around
	end
	self.Popup.Info.Width = self.AutoWidth and Widest or nil

	local Height = 0
	for Index, Row in self.Rows do
		if Index > self.MaxVisible then
			break
		end
		Height += Row.Frame.Size.Y.Offset + 2
	end
	self.ListFrame.Size = UDim2.new(1, 0, 0, Height)
end

function Dropdown:Refresh()
	self.Value = self:Normalize(self.Value)
	if self.Popup.IsOpen then
		self:BuildList()
	end
	self:Render()
end

function Dropdown:SetValues(Values)
	local Before = self.Value
	self.Values = Values
	self:Refresh()
	if not SameSelection(Before, self.Value) then
		self:Fire(self.Value)
	end
end

function Dropdown:AddValues(Values)
	local New = table.clone(self.Values)
	local Dictionary = self:IsDictionary()
	for Key, Value in AsTable(Values) do
		if not Dictionary and (type(Key) == "number" or #New > 0) then
			table.insert(New, Value)
		else
			New[type(Key) == "number" and Value or Key] = Value
		end
	end
	self:SetValues(New)
end

function Dropdown:SetDisabledValues(Values)
	self.DisabledValues = Values
	self:Refresh()
end

function Dropdown:AddDisabledValues(Values)
	for _, Value in AsTable(Values) do
		table.insert(self.DisabledValues, Value)
	end
	self:Refresh()
end

function Dropdown:SetValueImages(Images)
	self.ValueImages = Images
	self:Refresh()
end

function Dropdown:AddValueImages(Images)
	for Value, Image in Images do
		self.ValueImages[Value] = Image
	end
	self:Refresh()
end

function Dropdown:SetDragSelect(Enabled)
	self.DragSelect = Enabled
end

function Dropdown:Cleanup()
	for _, Connection in self.Connections do
		Connection:Disconnect()
	end
end

function Container:AddDropdown(Idx, Info)
	Info = Info or {}
	local Self = CreateElement(Dropdown, self, Idx, Info)
	Self.Values = Info.Values or {}
	Self.Multi, Self.AllowNull, Self.DragSelect = Info.Multi == true, Info.AllowNull == true or Info.Multi == true, Info.DragSelect == true
	Self.MaxVisible, Self.AutoWidth = Info.MaxVisibleDropdownItems or 8, Info.AutoWidth == true
	Self.DisabledValues = table.clone(Info.DisabledValues or {})
	Self.KeepDisabledValuePosition = Info.KeepDisabledValuePosition == true
	Self.ValueImages = table.clone(Info.ValueImages or {})
	Self.FormatValue, Self.FormatDisplayValue, Self.FormatListValue = Info.FormatValue, Info.FormatDisplayValue, Info.FormatListValue
	Self.SpecialType = Info.SpecialType
	Self.Rows, Self.Connections = {}, {}

	MakeLabeled(Self, Info.Text)
	local Field = New("TextButton", { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 2, BackgroundTransparency = 0, BackgroundColor3 = "FieldColor", Parent = Self.Holder })
	Corner(Field, "SmallCorner")
	local Border = Stroke(Field)
	local Light = Glow(Field, 14, 0, "AccentColor")
	Self.Display = New("TextLabel", { Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(8, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = Field })
	local Chevron = MakeIcon("chevron-down", 12, Field, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0), ImageColor3 = "MutedColor" })

	Self.Popup = CreatePopup(Field, {
		MatchWidth = true,
		OnOpen = function()
			if Self.SearchBox then
				Self.SearchBox.Text = ""
			end
			Self:BuildList()
			Tween(Chevron, { Rotation = 180 }, 0.15)
			Paint(Border, { Color = "AccentColor" }, 0.12)
			SetLight(Light, 0.5, 0.15)
		end,
		OnClose = function()
			Self.Dragging = nil
			Self:ClearList() -- it is built again when it opens
			Tween(Chevron, { Rotation = 0 }, 0.15)
			Paint(Border, { Color = "OutlineColor" }, 0.12)
			SetLight(Light, 0, 0.15)
		end,
	}, function(Frame)
		Pad(Frame, 4)
		List(Frame, 4)
		if Info.Searchable then
			Self.SearchBox = TextField(Frame, { Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 1, PlaceholderText = "Search" })
			Self.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
				if Self.Popup.IsOpen then
					Self:BuildList()
				end
			end)
		end
		Self.ListFrame = New("ScrollingFrame", { LayoutOrder = 2, Parent = Frame })
		List(Self.ListFrame, 2)
	end)

	Field.MouseButton1Click:Connect(function()
		if not Self.Disabled then
			Self.Popup:Toggle()
		end
	end)
	OnHover(Field, function(Hovering)
		Paint(Field, { BackgroundColor3 = Hovering and not Self.Disabled and "HoverColor" or "FieldColor" }, 0.12)
	end)

	if Self.SpecialType == "Player" or Self.SpecialType == "Team" then
		local ByPlayer = Self.SpecialType == "Player"
		local function Collect(Leaving)
			local Found = {}
			for _, Item in ByPlayer and Players:GetPlayers() or Teams:GetTeams() do
				if Item ~= Leaving and not (Info.ExcludeLocalPlayer and Item == LocalPlayer) then
					table.insert(Found, Item)
					if ByPlayer and Info.EnablePlayerImages then
						Self.ValueImages[Item] = "rbxthumb://type=AvatarHeadShot&id=" .. Item.UserId .. "&w=48&h=48"
					end
				end
			end
			return Found
		end
		Self.Values = Collect()
		local Added = ByPlayer and Players.PlayerAdded or Teams.ChildAdded
		local Removed = ByPlayer and Players.PlayerRemoving or Teams.ChildRemoved
		table.insert(Self.Connections, Library:GiveSignal(Added:Connect(function()
			Self:SetValues(Collect())
		end)))
		table.insert(Self.Connections, Library:GiveSignal(Removed:Connect(function(Leaving)
			Self:SetValues(Collect(Leaving))
		end)))
	end

	Self.Value = Self:Normalize(Info.Default)
	if Self.Value == nil and not Self.AllowNull and not Self.Multi and not Self.SpecialType then
		local First = Self:Entries()[1]
		Self.Value = First and First.Value
	end
	Self:Render()
	return Self
end

--// Segmented control: a dropdown for two to four short options \\--
local Segmented = Class("Segmented", Element)
Segmented.Store = "Options"

function Container:AddSegmented(Idx, Info)
	Info = Info or {}
	local Self = CreateElement(Segmented, self, Idx, Info)
	Self.Values, Self.Segments, Self.Lights = Info.Values or {}, {}, {}
	MakeLabeled(Self, Info.Text)
	local Track = New("Frame", { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 2, BackgroundColor3 = "FieldColor", Parent = Self.Holder })
	Corner(Track, "SmallCorner")
	Stroke(Track)
	Pad(Track, 3)
	List(Track, 3, true)
	for Index, Value in Self.Values do
		local Segment = New("TextButton", { Size = UDim2.fromScale(0, 1), LayoutOrder = Index, Text = tostring(Value), BackgroundColor3 = WHITE, TextTruncate = Enum.TextTruncate.AtEnd, Parent = Track })
		Fill(Segment)
		Corner(Segment, "SmallCorner")
		Self.Segments[Value] = Segment
		Self.Lights[Value] = Glow(Segment, 14, 0, "AccentColor", { ShowBehindParent = false })
		Segment.MouseButton1Click:Connect(function()
			if not Self.Disabled then
				Self:SetValue(Value)
			end
		end)
	end
	Self.Value = table.find(Self.Values, Info.Default) and Info.Default or Self.Values[Info.Default or 1]
	Self:Render()
	return Self
end

function Segmented:Render()
	Element.Render(self)
	for Value, Segment in self.Segments do
		local Active = Value == self.Value
		Paint(Segment, {
			BackgroundColor3 = "AccentColor",
			TextColor3 = self.Disabled and "FaintColor" or Active and "FontColor" or "MutedColor",
			BackgroundTransparency = Active and (self.Disabled and 0.9 or 0.72) or 1,
		}, 0.15)
		SetLight(self.Lights[Value], Active and not self.Disabled and 0.5 or 0, 0.15)
	end
end

function Segmented:SetValue(Value)
	if not table.find(self.Values, Value) then
		return
	end
	local Changed = Value ~= self.Value
	self.Value = Value
	self:Render()
	if Changed then
		self:Fire(Value)
	end
end

--// Progress bar \\--
local ProgressBar = Class("ProgressBar", Element)
ProgressBar.Store = "Options"

function Container:AddProgressBar(Idx, Info)
	Info = Info or {}
	local Self = CreateElement(ProgressBar, self, Idx, Info)
	Self.Value, Self.Max, Self.FormatDisplayValue = Info.Default or 0, Info.Max or 100, Info.FormatDisplayValue
	MakeLabeled(Self, Info.Text)
	Self.ValueLabel = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1000, TextSize = 14, TextColor3 = "MutedColor", Parent = Self:GetAddons() })
	local Rail = New("Frame", { Size = UDim2.new(1, 0, 0, 6), LayoutOrder = 2, BackgroundColor3 = "HoverColor", Parent = Self.Holder })
	Corner(Rail, UDim.new(1, 0))
	Self.Bar = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, Parent = Rail })
	Corner(Self.Bar, UDim.new(1, 0))
	Gradient(Self.Bar)
	Self.Light = BarGlow(Self.Bar)
	Self:Render()
	return Self
end

function ProgressBar:Render()
	Element.Render(self)
	local Percent = self.Max > 0 and math.clamp(self.Value / self.Max, 0, 1) or 0
	Tween(self.Bar, { Size = UDim2.fromScale(Percent, 1) }, 0.2)
	SetLight(self.Light, Percent == 0 and 0 or 0.75)
	local Custom = self.FormatDisplayValue and Library:SafeCallback(self.FormatDisplayValue, self, self.Value)
	self.ValueLabel.Text = Custom ~= nil and tostring(Custom) or math.floor(Percent * 100 + 0.5) .. "%"
end

function ProgressBar:SetValue(Value)
	self.Value = Value
	self:Render()
	self:Fire(Value)
end

function ProgressBar:SetMax(Max)
	self.Max = Max
	self:Render()
end

--// Divider \\--
local Divider = Class("Divider", Element)

function Container:AddDivider(Info)
	Info = type(Info) == "table" and Info or { Text = Info }
	local Top = Info.MarginTop or Info.Margin or 0
	local Bottom = Info.MarginBottom or Info.Margin or 0
	local Self = CreateElement(Divider, self, nil, Info, { Size = UDim2.new(1, 0, 0, (Info.Text and 16 or 3) + Top + Bottom) })
	Pad(Self.Holder, 0, Top, 0, Bottom)
	List(Self.Holder, 8, true)
	local function Line(Order)
		local Rule = New("Frame", { Size = UDim2.fromOffset(0, 1), LayoutOrder = Order, BackgroundColor3 = "OutlineColor", Parent = Self.Holder })
		Fill(Rule)
	end
	Line(1)
	if Info.Text then
		Self.Label = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = Info.Text, TextSize = 13, TextColor3 = "FaintColor", Parent = Self.Holder })
		Line(3)
	end
	return Self
end

--// Media: image, video, viewport and passthrough \\--
local Media = Class("Media", Element)

function Media:SetHeight(Height)
	self.Height = Height
	self.Holder.Size = UDim2.new(1, 0, 0, Height)
end

local function CreateMedia(MediaClass, Box, Idx, Info, Height)
	Height = Info.Height or Height
	local Self = CreateElement(MediaClass, Box, Idx, Info, { Size = UDim2.new(1, 0, 0, Height) })
	Self.Height = Height
	return Self
end

local Image = Class("Image", Media)
Image.Store = "Options"

function Container:AddImage(Idx, Info)
	local Self = CreateMedia(Image, self, Idx, Info, 200)
	Self.Frame = New("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "FieldColor",
		BackgroundTransparency = Info.BackgroundTransparency or 0,
		Image = "",
		ImageTransparency = Info.Transparency or 0,
		ImageColor3 = Info.Color or WHITE,
		ImageRectOffset = Info.RectOffset or Vector2.zero,
		ImageRectSize = Info.RectSize or Vector2.zero,
		ScaleType = Info.ScaleType or Enum.ScaleType.Fit,
		Parent = Self.Holder,
	})
	Corner(Self.Frame, "SmallCorner")
	Self:SetImage(Info.Image)
	return Self
end

function Image:SetImage(Source)
	self.Value = Source
	local Icon = Library:GetCustomIcon(Source) or { Url = "" }
	if self.IconLabel then
		self.IconLabel:Destroy()
		self.IconLabel = nil
	end
	if Icon.FontFace then -- an icon name instead of an asset
		self.Frame.Image = ""
		self.IconLabel = MakeIcon(Source, math.floor(self.Height * 0.5), self.Frame, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ImageColor3 = self.Frame.ImageColor3 ~= WHITE and self.Frame.ImageColor3 or "FontColor",
		})
	else
		self.Frame.Image = Icon.Url
	end
	self:Fire(Source)
end

for Method, Property in {
	SetTransparency = "ImageTransparency",
	SetColor = "ImageColor3",
	SetRectOffset = "ImageRectOffset",
	SetRectSize = "ImageRectSize",
	SetScaleType = "ScaleType",
} do
	Image[Method] = function(self, Value)
		self.Frame[Property] = Value
	end
end

local Video = Class("Video", Media)
Video.Store = "Options"

function Container:AddVideo(Idx, Info)
	local Self = CreateMedia(Video, self, Idx, Info, 200)
	Self.Frame = New("VideoFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "FieldColor",
		BorderSizePixel = 0,
		Looped = Info.Looped == true,
		Volume = Info.Volume or 1,
		Parent = Self.Holder,
	})
	Corner(Self.Frame, "SmallCorner")
	Self:SetVideo(Info.Video)
	Self.Frame.Playing = Info.Playing == true
	return Self
end

function Video:SetVideo(Source)
	self.Value = Source
	self.Frame.Video = tonumber(Source) and "rbxassetid://" .. Source or Source or ""
end

for Method, Property in { SetLooped = "Looped", SetPlaying = "Playing", SetVolume = "Volume" } do
	Video[Method] = function(self, Value)
		self.Frame[Property] = Value
	end
end

function Video:Play()
	self.Frame.Playing = true
end

function Video:Pause()
	self.Frame.Playing = false
end

local Passthrough = Class("UIPassthrough", Media)
Passthrough.Store = "Options"

function Container:AddUIPassthrough(Idx, Info)
	local Self = CreateMedia(Passthrough, self, Idx, Info, 24)
	Self:SetInstance(Info.Instance)
	return Self
end

function Passthrough:SetInstance(Inst)
	assert(typeof(Inst) == "Instance" and Inst:IsA("GuiBase2d"), "AddUIPassthrough: Instance must be a GUI object")
	if self.Instance then
		self.Instance.Parent = nil
	end
	self.Instance = Inst
	Inst.Parent = self.Holder
end

local Viewport = Class("Viewport", Media)
Viewport.Store = "Options"

function Container:AddViewport(Idx, Info)
	local Self = CreateMedia(Viewport, self, Idx, Info, 200)
	Self.Interactive, Self.Clone = Info.Interactive == true, Info.Clone ~= false
	Self.Frame = New("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "FieldColor",
		BorderSizePixel = 0,
		Ambient = Color3.fromRGB(170, 170, 170),
		Parent = Self.Holder,
	})
	Self.Frame.Active = true
	Corner(Self.Frame, "SmallCorner")
	Self:SetCamera(Info.Camera or New("Camera", { FieldOfView = 40 }))
	Self:SetObject(Info.Object)
	if Info.AutoFocus ~= false then
		Self:Focus()
	end

	local Last
	OnDrag(Self.Frame, function(Position)
		Last = Position
		return Self.Interactive
	end, function(Position)
		local Delta = Position - Last
		Last = Position
		Self:Rotate(-Delta.X * 0.6, Delta.Y * 0.6)
	end)
	Self.Frame.InputChanged:Connect(function(Changed)
		if Self.Interactive and Changed.UserInputType == Enum.UserInputType.MouseWheel then
			Self:SetDistance(math.max(Self:GetDistance() * (1 - Changed.Position.Z * 0.12), 0.5))
		end
	end)
	-- the wheel zooms here instead of scrolling the tab
	OnHover(Self.Frame, function(Hovering)
		local Scroll = Self.Holder:FindFirstAncestorWhichIsA("ScrollingFrame")
		if Scroll and Self.Interactive then
			Scroll.ScrollingEnabled = not Hovering
		end
	end)
	return Self
end

function Viewport:SetObject(Object)
	if self.Object then
		self.Object.Parent = nil
	end
	self.Object = Object and self.Clone and Object:Clone() or Object
	if self.Object then
		self.Object.Parent = self.Frame
	end
end

function Viewport:Center()
	local Object = self.Object
	if not Object then
		return Vector3.zero, Vector3.one
	elseif Object:IsA("Model") then
		local Frame, Size = Object:GetBoundingBox()
		return Frame.Position, Size
	end
	return Object:GetPivot().Position, Object:IsA("BasePart") and Object.Size or Vector3.one * 4
end

function Viewport:SetCamera(Camera)
	self.Camera = Camera
	Camera.Parent = self.Frame
	self.Frame.CurrentCamera = Camera
end

function Viewport:Focus()
	local Center, Size = self:Center()
	local Distance = Size.Magnitude / 2 / math.sin(math.rad(self.Camera.FieldOfView / 2)) * 1.05
	self.Camera.CFrame = CFrame.lookAt(Center + Vector3.new(0.6, 0.4, 1).Unit * Distance, Center)
end

function Viewport:Rotate(Yaw, Pitch)
	local Center = self:Center()
	local Offset = self.Camera.CFrame.Position - Center
	local Distance = Offset.Magnitude
	if Distance == 0 then
		return
	end
	local NewYaw = math.atan2(Offset.X, Offset.Z) + math.rad(Yaw or 0)
	local NewPitch = math.clamp(math.asin(Offset.Y / Distance) + math.rad(Pitch or 0), math.rad(-85), math.rad(85))
	local Direction = Vector3.new(math.sin(NewYaw) * math.cos(NewPitch), math.sin(NewPitch), math.cos(NewYaw) * math.cos(NewPitch))
	self.Camera.CFrame = CFrame.lookAt(Center + Direction * Distance, Center)
end

function Viewport:Zoom(Studs)
	self.Camera.CFrame *= CFrame.new(0, 0, -Studs)
end

function Viewport:LookAt(Position)
	self.Camera.CFrame = CFrame.lookAt(self.Camera.CFrame.Position, Position or (self:Center()))
end

function Viewport:GetDistance()
	return self.Object and (self.Camera.CFrame.Position - self:Center()).Magnitude or 0
end

function Viewport:SetDistance(Distance)
	assert(Distance > 0, "SetDistance: distance must be higher than 0")
	local Center = self:Center()
	local Offset = self.Camera.CFrame.Position - Center
	local Direction = Offset.Magnitude > 0 and Offset.Unit or Vector3.zAxis
	self.Camera.CFrame = self.Camera.CFrame.Rotation + (Center + Direction * Distance)
end

function Viewport:SetCameraCFrame(Frame)
	self.Camera.CFrame = Frame
end

function Viewport:GetCameraCFrame()
	return self.Camera.CFrame
end

function Viewport:SetFieldOfView(Degrees)
	self.Camera.FieldOfView = math.clamp(Degrees, 1, 120)
end

function Viewport:SetInteractive(Interactive)
	self.Interactive = Interactive
end

--// Dependency box \\--
local DependencyBox = Class("DependencyBox", Container)

function DependencyBox:Destroy()
	DestroyItems(self)
	self.Holder:Destroy()
	local Index = table.find(self.Parent.Items, self)
	if Index then
		table.remove(self.Parent.Items, Index)
	end
end

function Container:AddDependencyBox()
	local Holder = New("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = NextOrder(self.Container),
		Parent = self.Container,
	})
	List(Holder, 8)
	local Self = setmetatable({ Holder = Holder, Container = Holder, Items = {}, Visible = true, Parent = self, Tab = self.Tab, Column = self.Column }, DependencyBox)
	table.insert(self.Items, Self)
	return Self
end

--// Panels: groupboxes and tabboxes \\--
local Panel = Class("Panel", Container)

--// Scrolling body. Grows with its content until GetMax() returns a limit
local function CreateBody(Parent, Self, GetMax)
	local Body = New("ScrollingFrame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingEnabled = false,
		ScrollBarThickness = 0,
		LayoutOrder = 10,
		Parent = Parent,
	})
	Pad(Body, 10, 10, 10, 12)
	local Fit = Follow(List(Body, 8), function()
		return Self:GetScale()
	end, function(Content)
		local Height, Max = Content + 22, GetMax()
		local Limited = Max ~= nil and Height > Max
		Self.BodyHeight = Limited and Max or Height
		Body.CanvasSize = UDim2.fromOffset(0, Height)
		Body.ScrollingEnabled = Limited
		Body.ScrollBarThickness = Limited and 3 or 0
		if not Self.Animating then
			Body.Size = UDim2.new(1, 0, 0, Self.BodyHeight)
		end
	end)
	return Body, Fit
end

local function CreatePanel(PanelClass, Column, Tab, Info)
	local Self = setmetatable({
		Tab = Tab,
		Column = Column,
		Items = {},
		Text = Info.Name,
		Description = Info.Description,
		Visible = Info.Visible ~= false,
		MaxHeight = Info.MaxHeight,
		MaxPopOutHeight = Info.MaxPopOutHeight,
		PopOutWidth = Info.PopOutWidth,
		PoppedOut = false,
	}, PanelClass)
	Self.Holder = Surface({
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = "MainColor",
		LayoutOrder = NextOrder(Column),
		Visible = Self.Visible,
		Parent = Column,
	})
	Corner(Self.Holder)
	Edge(Self.Holder)
	Glow(Self.Holder, 50, 0.1, "AccentColor", { Inset = true, Offset = UDim2.fromOffset(0, 14) })
	Self.FitHolder = Follow(List(Self.Holder, 0), function()
		return Self:GetScale()
	end, function(Height)
		Self.Holder.Size = UDim2.new(Self.Holder.Size.X, UDim.new(0, Height))
	end)
	table.insert(Tab.Items, Self)
	return Self
end

function Panel:GetScale()
	if self.FloatScale then
		return self.FloatScale.Scale
	end
	return WindowScale()
end

--// Height limit of the body right now, or nil for none
function Panel:BodyLimit(Own)
	if not self.PoppedOut then
		return Own or self.MaxHeight
	end
	local Room = ScreenGui.AbsoluteSize.Y / self:GetScale() - 80
	return math.min(self.MaxPopOutHeight or math.huge, Room)
end

function Panel:SetVisible(Visible)
	self.Visible = Visible
	RefreshVisible(self)
end

function Panel:Show()
	self:SetVisible(true)
end

function Panel:Hide()
	self:SetVisible(false)
end

function Panel:SetMaxHeight(Height)
	self.MaxHeight = Height
	self:Resize()
end

function Panel:SetMaxPopOutHeight(Height)
	self.MaxPopOutHeight = Height
	self:Resize()
end

function Panel:SetPopOutWidth(Width)
	self.PopOutWidth = Width
	if self.PoppedOut then
		self.Holder.Size = UDim2.new(UDim.new(0, Width or self.DockedWidth), self.Holder.Size.Y)
	end
end

function Panel:SetPoppedOut(PopOut, Position)
	if PopOut == self.PoppedOut then
		if PopOut and Position then
			self.Holder.Position = Position
		end
		return
	end
	Library:ClosePopups()
	local Holder = self.Holder
	if PopOut then
		local Scale = self:GetScale()
		local At = ToScreen(Holder.AbsolutePosition)
		self.DockedWidth = math.max(Holder.AbsoluteSize.X / Scale, 200)
		self.PoppedOut = true
		self.FloatScale = AddScale(Holder)
		Holder.Size = UDim2.new(UDim.new(0, self.PopOutWidth or self.DockedWidth), Holder.Size.Y)
		Holder.Position = Position or UDim2.fromOffset(At.X + 24, At.Y + 24)
		Holder.ZIndex = 10
		Holder.Parent = ScreenGui
	else
		self.PoppedOut = false
		self.FloatScale:Destroy()
		self.FloatScale = nil
		Holder.Size = UDim2.new(UDim.new(1, 0), Holder.Size.Y)
		Holder.ZIndex = 1
		Holder.Parent = self.Column
	end
	self:Resize()
end

function Panel:TogglePoppedOut()
	self:SetPoppedOut(not self.PoppedOut)
end

function Panel:SetupHeader(Header, Info)
	Library:MakeDraggable(self.Holder, Header, function()
		return self.PoppedOut
	end)
	if Info.PopOut then
		local Button = IconButton("square-arrow-down-left", 20, Header, function()
			self:TogglePoppedOut()
		end, { LayoutOrder = 100 })
		Hint(Button, function()
			return self.PoppedOut and "Dock" or "Pop out"
		end)
	end
end

function Panel:Destroy()
	DestroyItems(self)
	self.Holder:Destroy()
	local Index = table.find(self.Tab.Items, self)
	if Index then
		table.remove(self.Tab.Items, Index)
	end
end

local Groupbox = Class("Groupbox", Panel)

local function CreateGroupbox(Column, Tab, Info)
	local Self = CreatePanel(Groupbox, Column, Tab, Info)
	Self.Collapsed = false

	local Header = New("TextButton", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Visible = Info.Name ~= nil,
		Parent = Self.Holder,
	})
	List(Header, 8, true)
	Pad(Header, 10, 9, 8, 9)
	if Info.IconName or Info.Icon then
		LightIcon(MakeIcon(Info.IconName or Info.Icon, 16, Header, { LayoutOrder = 1, ImageColor3 = "AccentColor" }), 0.8)
	end
	local Titles = New("Frame", { Size = UDim2.fromScale(0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Parent = Header })
	Fill(Titles)
	List(Titles, 1)
	Self.Title = New("TextLabel", { Size = UDim2.new(1, 0, 0, 18), Text = Info.Name or "", FontFace = "BoldFont", LayoutOrder = 1, TextTruncate = Enum.TextTruncate.AtEnd, Parent = Titles })
	Self.Subtitle = New("TextLabel", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 13, TextColor3 = "MutedColor", TextWrapped = true, LayoutOrder = 2, Parent = Titles })
	Self:SetDescription(Info.Description)

	New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = "OutlineColor", LayoutOrder = 2, Visible = Info.Name ~= nil, Parent = Self.Holder })
	Self.Body, Self.Fit = CreateBody(Self.Holder, Self, function()
		return Self:BodyLimit()
	end)
	Self.Container = Self.Body
	Self:SetupHeader(Header, Info)

	if not Info.DisableCollapsing then
		Self.Chevron = MakeIcon("chevron-down", 12, Header, { LayoutOrder = 101, ImageColor3 = "FaintColor" })
		local PressedAt
		Header.MouseButton1Down:Connect(function()
			PressedAt = Self.Holder.AbsolutePosition
		end)
		Header.MouseButton1Click:Connect(function()
			if Self.Holder.AbsolutePosition == PressedAt then -- not at the end of a drag
				Self:SetCollapsed(not Self.Collapsed)
			end
		end)
	end
	Self:Resize()
	if Info.Collapsed then
		Self:SetCollapsed(true, true)
	end
	return Self
end

function Groupbox:Resize()
	self.Fit()
	self.FitHolder()
end

function Groupbox:SetName(Name)
	self.Text = Name
	self.Title.Text = Name
end

function Groupbox:SetDescription(Text)
	self.Description = Text
	self.Subtitle.Text = Text or ""
	self.Subtitle.Visible = Text ~= nil and Text ~= ""
end

function Groupbox:SetCollapsed(Collapsed, Instant)
	if self.Collapsed == Collapsed then
		return
	end
	Library:ClosePopups()
	self.Collapsed = Collapsed
	if self.Chevron then
		Tween(self.Chevron, { Rotation = Collapsed and -90 or 0 }, 0.18)
	end
	if Instant or not Library.Animations.Groupbox then
		self.Body.Visible = not Collapsed
		self.Fit()
		return
	end

	local Body = self.Body
	self.Animating = true
	Body.Visible = true
	Tween(Body, { Size = UDim2.new(1, 0, 0, Collapsed and 0 or self.BodyHeight) }, 0.2).Completed:Once(function(State)
		if State == Enum.PlaybackState.Completed then
			self.Animating = false
			Body.Visible = not self.Collapsed
			if not self.Collapsed then
				self.Fit()
			end
		end
	end)
end

function Container:AddDependencyGroupbox(Info)
	assert(self.Column, "AddDependencyGroupbox: only works inside a tab")
	return CreateGroupbox(self.Column, self.Tab, Info or {})
end

--// Tabbox \\--
local Tabbox = Class("Tabbox", Panel)
local TabboxTab = Class("TabboxTab", Container)

local function SetupTabbox(Self, Info)
	Self.Strip = New("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = 1, Active = true, Parent = Self.Holder })
	List(Self.Strip, 2, true)
	Pad(Self.Strip, 4)
	New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = "OutlineColor", LayoutOrder = 2, Parent = Self.Holder })
	Self:SetupHeader(Self.Strip, Info)
	return Self
end

function Container:AddTabbox(Info)
	Info = type(Info) == "table" and Info or { Name = Info }
	local Self = CreatePanel(Tabbox, self.Container, { Items = self.Items }, Info)
	Self.Holder.BackgroundColor3 = Library.Scheme.BackgroundColor
	Paint(Self.Holder, { BackgroundColor3 = "BackgroundColor" })
	return SetupTabbox(Self, Info)
end

function Tabbox:AddTab(Name, Icon, MaxHeight)
	local Self = setmetatable({ Tabbox = self, Tab = self.Tab, Column = self.Column, Text = Name, Items = {}, Visible = true, MaxHeight = MaxHeight }, TabboxTab)
	Self.Button = New("TextButton", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = "FieldColor",
		LayoutOrder = NextOrder(self.Strip),
		Parent = self.Strip,
	})
	Fill(Self.Button)
	Corner(Self.Button, "SmallCorner")
	List(Self.Button, 6, true, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	if Icon then
		Self.Icon = MakeIcon(Icon, 15, Self.Button, { LayoutOrder = 1 })
	end
	if Name and Name ~= "" then
		Self.Label = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = Name, TextColor3 = "MutedColor", Parent = Self.Button })
	end
	Self.Body, Self.Fit = CreateBody(self.Holder, self, function()
		return self:BodyLimit(Self.MaxHeight)
	end)
	Self.Holder, Self.Container = Self.Body, Self.Body
	Self.Body.Visible = false
	Self.Button.MouseButton1Click:Connect(function()
		Self:Show()
	end)
	table.insert(self.Items, Self)
	Self.Fit()
	if not self.Active then
		Self:Show()
	end
	return Self
end

function Tabbox:Resize()
	for _, Tab in self.Items do
		Tab.Fit()
	end
	self.FitHolder()
end

function Tabbox:SetShown(Match)
	self.Holder.Visible = self.Visible and Match
	-- a search can hide the open tab: move to one that has results
	if self.Active and not self.Active.Button.Visible then
		for _, Tab in self.Items do
			if Tab.Button.Visible then
				Tab:Show()
				break
			end
		end
	end
end

function TabboxTab:SetShown(Match)
	self.Button.Visible = Match
end

function TabboxTab:Paint(Active)
	self.Button.BackgroundTransparency = Active and 0 or 1
	if self.Label then
		Paint(self.Label, { TextColor3 = Active and "FontColor" or "MutedColor" }, 0.12)
	end
	if self.Icon then
		PaintIcon(self.Icon, Active and "AccentColor" or "MutedColor", 0.12)
	end
end

function TabboxTab:Show()
	local Previous = self.Tabbox.Active
	if Previous == self then
		return
	end
	if Previous then
		Library:ClosePopups()
		Previous.Body.Visible = false
		Previous:Paint(false)
	end
	self.Tabbox.Active = self
	self.Body.Visible = true
	self:Paint(true)
end

function TabboxTab:SetMaxHeight(Height)
	self.MaxHeight = Height
	self.Fit()
end

function TabboxTab:Destroy()
	DestroyItems(self)
	self.Button:Destroy()
	self.Body:Destroy()
	local Index = table.find(self.Tabbox.Items, self)
	if Index then
		table.remove(self.Tabbox.Items, Index)
	end
	if self.Tabbox.Active == self then
		self.Tabbox.Active = nil
		if self.Tabbox.Items[1] then
			self.Tabbox.Items[1]:Show()
		end
	end
end

--// Tabs \\--
local Tab = Class("Tab")
local KeyTab = Class("KeyTab", setmetatable({}, {
	__index = function(_, Key)
		return Tab[Key] or Container[Key]
	end,
}))

local function ParseTab(First, Icon, Description, Order)
	if type(First) == "table" then
		return First
	end
	return { Name = First, Icon = Icon, Description = Description, Order = Order }
end

--// Group: the tabs that share one button list and one content area
local function CreateTab(TabClass, Group, Info)
	local Self = setmetatable({
		Name = Info.Name,
		Description = Info.Description,
		Tooltip = Info.Tooltip,
		Group = Group,
		Window = Group.Window,
		Items = {},
		Visible = true,
		Matched = true,
	}, TabClass)
	local Style = Group.Window.TabStyle

	Self.Button = New("TextButton", {
		LayoutOrder = Info.Order or #Group.Tabs + 1,
		BackgroundColor3 = "FieldColor",
		Parent = Group.ButtonParent,
	})
	Corner(Self.Button, Style.CornerRadius and UDim.new(0, Style.CornerRadius) or "SmallCorner")

	if Group.Parent then
		Self.Button.Size = UDim2.fromOffset(0, 28)
		Self.Button.AutomaticSize = Enum.AutomaticSize.X
		Pad(Self.Button, 10, 0)
		List(Self.Button, 6, true)
		Self.IconParent = Self.Button
		Self.IconSize = 15
		Self.Label = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = Info.Name, TextColor3 = "MutedColor", Parent = Self.Button })
	else
		if Style.Indicator then
			Self.Indicator = New("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(Style.IndicatorWidth or 3, 0),
				BackgroundColor3 = WHITE,
				Parent = Self.Button,
			})
			Corner(Self.Indicator, UDim.new(1, 0))
			Gradient(Self.Indicator, 90)
			Self.IndicatorLight = Glow(Self.Indicator, 16, 0, "AccentColor")
		end
		Self.Tile = New("TextLabel", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(20, 20), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = "MutedColor", Text = "", Parent = Self.Button })
		Self.IconParent = Self.Tile
		Self.IconSize = 18
		Self.Titles = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = Self.Button })
		List(Self.Titles, 0)
		Self.Label = New("TextLabel", { Size = UDim2.new(1, 0, 0, 17), LayoutOrder = 1, Text = Info.Name, TextColor3 = "MutedColor", TextTruncate = Enum.TextTruncate.AtEnd, Parent = Self.Titles })
		Self.SubLabel = New("TextLabel", { Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 2, TextSize = 12, TextColor3 = "FaintColor", TextTruncate = Enum.TextTruncate.AtEnd, Parent = Self.Titles })
	end
	Self:SetIcon(Info.Icon)
	Self:SetDescription(Info.Description)

	Self.Button.MouseButton1Click:Connect(function()
		Self:Show()
	end)
	OnHover(Self.Button, function(Hovering)
		if Group.Active ~= Self then
			Paint(Self.Label, { TextColor3 = Hovering and "FontColor" or "MutedColor" }, 0.12)
		end
	end)
	Hint(Self.Button, function()
		return Self.Tooltip or (not Group.Parent and Group.Window.Compacted and Self.Name or nil)
	end)

	table.insert(Group.Tabs, Self)
	return Self
end

local function CreatePage(Self)
	Self.Page = New("ScrollingFrame", { Size = UDim2.fromScale(1, 1), AutomaticCanvasSize = Enum.AutomaticSize.None, Visible = false, Parent = Self.Group.Host })
	Pad(Self.Page, 12)
	Follow(List(Self.Page, 10), WindowScale, function(Height)
		Self.Page.CanvasSize = UDim2.fromOffset(0, Height + 24)
	end)
	return Self.Page
end

local function FinishTab(Self, Info)
	if Info.Visible == false then
		Self:SetVisible(false)
	elseif not Self.Group.Active then
		Self:Show()
	end
	return Self
end

local function SetupNormalTab(Self, Info)
	if Info.SubTabs then
		Self.Page = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = Self.Group.Host })
		local Bar = New("ScrollingFrame", {
			Size = UDim2.new(1, 0, 0, 44),
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = 0,
			Parent = Self.Page,
		})
		List(Bar, 4, true)
		Pad(Bar, 12, 8, 12, 8)
		New("Frame", { Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = "OutlineColor", Parent = Self.Page })
		Self.SubGroup = {
			Window = Self.Window,
			Parent = Self,
			Tabs = Self.Items,
			ButtonParent = Bar,
			Host = New("Frame", { Position = UDim2.fromOffset(0, 45), Size = UDim2.new(1, 0, 1, -45), BackgroundTransparency = 1, ClipsDescendants = true, Parent = Self.Page }),
		}
		return FinishTab(Self, Info)
	end

	local Page = CreatePage(Self)
	local function SetHeight(Frame)
		return function(Height)
			Frame.Size = UDim2.new(Frame.Size.X, UDim.new(0, Height))
		end
	end
	local Columns = New("Frame", { Size = UDim2.fromScale(1, 0), BackgroundTransparency = 1, LayoutOrder = 2, Parent = Page })
	Follow(List(Columns, 10, true, { Wraps = true, VerticalAlignment = Enum.VerticalAlignment.Top }), WindowScale, SetHeight(Columns))
	Self.Columns = {}
	for Side = 1, 2 do
		local Column = New("Frame", { BackgroundTransparency = 1, LayoutOrder = Side, Parent = Columns })
		Follow(List(Column, 10), WindowScale, SetHeight(Column))
		Self.Columns[Side] = Column
	end
	table.insert(Self.Window.Layouts, Self)
	Self:Layout()
	return FinishTab(Self, Info)
end

function Tab:Layout()
	for _, Column in self.Columns do
		Column.Size = UDim2.new(self.Window.Narrow and UDim.new(1, 0) or UDim.new(0.5, -5), Column.Size.Y)
	end
end

function Tab:AddSubTab(...)
	assert(self.SubGroup, "AddSubTab: create the tab with SubTabs = true first")
	local Info = ParseTab(...)
	return SetupNormalTab(CreateTab(Tab, self.SubGroup, Info), Info)
end

function Tab:GetColumn(Side)
	assert(self.Columns, "this tab cannot hold groupboxes" .. (self.SubGroup and ", add them to its subtabs instead" or ""))
	local IsRight = Side == 2 or (type(Side) == "string" and Side:lower() == "right")
	return self.Columns[IsRight and 2 or 1]
end

function Tab:AddGroupbox(Info)
	return CreateGroupbox(self:GetColumn(Info.Side), self, Info)
end

function Tab:AddLeftGroupbox(Name, Icon)
	return self:AddGroupbox({ Side = 1, Name = Name, IconName = Icon })
end

function Tab:AddRightGroupbox(Name, Icon)
	return self:AddGroupbox({ Side = 2, Name = Name, IconName = Icon })
end

function Tab:AddTabbox(Info)
	Info = type(Info) == "table" and Info or { Name = Info }
	return SetupTabbox(CreatePanel(Tabbox, self:GetColumn(Info.Side), self, Info), Info)
end

function Tab:AddLeftTabbox(Name)
	return self:AddTabbox({ Side = 1, Name = Name })
end

function Tab:AddRightTabbox(Name)
	return self:AddTabbox({ Side = 2, Name = Name })
end

function Tab:UpdateWarningBox(Info)
	assert(self.Columns, "UpdateWarningBox: not available on this kind of tab")
	local Box = self.WarningBox
	if not Box then
		Box = { IsNormal = false, Visible = false, Title = "WARNING", Text = "" }
		self.WarningBox = Box
		Box.Frame = New("ScrollingFrame", { Size = UDim2.fromScale(1, 0), BackgroundTransparency = 0.88, ScrollBarThickness = 0, LayoutOrder = 1, Parent = self.Page })
		Corner(Box.Frame)
		Box.Stroke = Stroke(Box.Frame, "RedColor")
		Box.Stroke.Transparency = 0.5
		Pad(Box.Frame, 12, 10)
		List(Box.Frame, 3)
		Box.TitleLabel = New("TextLabel", { Size = UDim2.new(1, 0, 0, 18), FontFace = "BoldFont", LayoutOrder = 1, Parent = Box.Frame })
		Box.TextLabel = New("TextLabel", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 14, LayoutOrder = 2, Parent = Box.Frame })
	end
	for Key, Value in Info do
		Box[Key] = Value
	end
	local Color = Box.IsNormal and "AccentColor" or "RedColor"
	Box.TitleLabel.Text, Box.TextLabel.Text = Box.Title, Box.Text
	Paint(Box.TitleLabel, { TextColor3 = Color })
	Paint(Box.Stroke, { Color = Color })
	Paint(Box.Frame, { BackgroundColor3 = Color })
	Box.Frame.Visible = Box.Visible
	-- LockSize keeps long text from pushing the groupboxes away: it scrolls instead
	Box.Frame.AutomaticSize = Box.LockSize and Enum.AutomaticSize.None or Enum.AutomaticSize.Y
	Box.Frame.Size = UDim2.new(1, 0, 0, Box.LockSize and 84 or 0)
	Box.Frame.ScrollingEnabled = Box.LockSize == true
end

function Tab:PaintButton(Active)
	Paint(self.Label, { TextColor3 = Active and "FontColor" or "MutedColor" }, 0.15)
	Tween(self.Button, { BackgroundTransparency = Active and 0 or 1 }, 0.15)
	if self.Icon then
		PaintIcon(self.Icon, Active and "AccentColor" or "MutedColor", 0.15)
	end
	if self.Indicator then
		local Style = self.Window.TabStyle
		Tween(self.Indicator, { Size = UDim2.fromOffset(Style.IndicatorWidth or 3, Active and (Style.IndicatorHeight or 20) or 0) }, 0.2)
		SetLight(self.IndicatorLight, Active and 0.9 or 0, 0.2)
	end
end

function Tab:UpdateInfo()
	local Window = self.Window
	local Parent = self.Group.Parent
	if Parent then
		if Library.ActiveTab == Parent then
			Window:ShowTabInfo(Parent.Name .. " / " .. self.Name, self.Description or Parent.Description)
		end
	elseif self.SubGroup and self.SubGroup.Active then
		self.SubGroup.Active:UpdateInfo()
	elseif self.Description then
		Window:ShowTabInfo(self.Name, self.Description)
	else
		Window:HideTabInfo()
	end
end

function Tab:Show()
	local Group = self.Group
	if Group.Active == self then
		return
	end
	if Group.Active then
		Group.Active:Hide()
	end
	Library:ClosePopups()
	Group.Active = self
	if not Group.Parent then
		Library.ActiveTab = self
	end
	self:PaintButton(true)
	self.Page.Visible = true
	if Library.Animations.TabSwitch then
		local Offset = Library.TabSwipeOffset
		local From = ({ left = { -Offset, 0 }, right = { Offset, 0 }, top = { 0, -Offset } })[Library.TabSwipeFrom] or { 0, Offset }
		self.Page.Position = UDim2.fromOffset(From[1], From[2])
		Tween(self.Page, { Position = UDim2.new() }, Library.TabTransitionTime)
	end
	self:UpdateInfo()
end

function Tab:Hide()
	if self.Group.Active == self then
		self.Group.Active = nil
	end
	self:PaintButton(false)
	self.Page.Visible = false
end

function Tab:SetShown(Match)
	self.Matched = Match
	self.Label.TextTransparency = Match and 0 or 0.6
	-- the open subtab has no results: move to one that has
	local Sub = self.SubGroup
	if Sub and Sub.Active and not Sub.Active.Matched then
		for _, Other in Sub.Tabs do
			if Other.Matched and Other.Visible then
				Other:Show()
				break
			end
		end
	end
end

function Tab:SetVisible(Visible)
	self.Visible = Visible
	self.Button.Visible = Visible
	if not Visible and self.Group.Active == self then
		self:Hide()
		for _, Other in self.Group.Tabs do
			if Other.Visible then
				Other:Show()
				break
			end
		end
	end
end

function Tab:SetOrder(Order)
	self.Button.LayoutOrder = Order
end

function Tab:SetTooltip(Text)
	self.Tooltip = Text
end

function Tab:SetName(Name)
	self.Name = Name
	self.Label.Text = Name
	if self.Group.Active == self then
		self:UpdateInfo()
	end
end

function Tab:SetDescription(Text)
	self.Description = Text
	if self.SubLabel then
		self.SubLabel.Text = Text or ""
		self.SubLabel.Visible = Text ~= nil and Text ~= ""
		self.Window:LayoutTabButton(self)
	end
	if self.Group.Active == self then
		self:UpdateInfo()
	end
end

function Tab:SetIcon(Icon)
	if self.Icon then
		self.Icon:Destroy()
		self.Icon = nil
	end
	if Icon then
		self.Icon = MakeIcon(Icon, self.IconSize, self.IconParent, { LayoutOrder = 1, ImageColor3 = self.Group.Active == self and "AccentColor" or nil })
		if self.Tile then
			self.Icon.AnchorPoint = Vector2.new(0.5, 0.5)
			self.Icon.Position = UDim2.fromScale(0.5, 0.5)
		end
	end
	if self.Tile then
		self.Window:LayoutTabButton(self)
	end
end

function Tab:Destroy()
	DestroyItems(self)
	self:SetVisible(false)
	self.Button:Destroy()
	self.Page:Destroy()
	for _, Siblings in { self.Group.Tabs, self.Window.Layouts } do
		local Index = table.find(Siblings, self)
		if Index then
			table.remove(Siblings, Index)
		end
	end
end

function KeyTab:AddKeyBox(Callback)
	local Row = New("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = NextOrder(self.Container), Parent = self.Container })
	local Box = TextField(Row, { Size = UDim2.new(1, -92, 1, 0), PlaceholderText = "Enter your key" })
	local Submit = MakeButton(Row, "Continue", "Primary")
	Submit.Frame.AnchorPoint = Vector2.new(1, 0)
	Submit.Frame.Position = UDim2.fromScale(1, 0)
	Submit.Frame.Size = UDim2.new(0, 84, 1, 0)
	local function Send()
		Library:SafeCallback(Callback, Box.Text)
	end
	Submit.Frame.MouseButton1Click:Connect(Send)
	Box.FocusLost:Connect(function(Enter)
		if Enter then
			Send()
		end
	end)
	return Box
end

--// Notifications \\--
local NotifyArea = New("Frame", { Size = UDim2.fromOffset(300, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 100, Parent = ScreenGui })
List(NotifyArea, 8)
AddScale(NotifyArea)
Library.NotifyArea = NotifyArea

--// X and Y in percent: 0 is the left or top edge, 100 the right or bottom one. The anchor moves along, so nothing leaves the screen
local function PlaceArea(Area, Old, X, Y)
	X = math.clamp(tonumber(X) or Old.X, 0, 100)
	Y = math.clamp(tonumber(Y) or Old.Y, 0, 100)
	local Right, Down = X / 100, Y / 100
	Area.AnchorPoint = Vector2.new(Right, Down)
	Area.Position = UDim2.new(Right, 12 - 24 * Right, Down, (12 + GuiService.TopbarInset.Height) * (1 - Down) - 12 * Down)
	return Vector2.new(X, Y)
end

function Library:SetNotifyPosition(X, Y)
	self.NotifyPosition = PlaceArea(NotifyArea, self.NotifyPosition, X, Y)
end
Library:SetNotifyPosition()

function Library:SetNotifySide(Side)
	local Key = tostring(Side):lower()
	self:SetNotifyPosition(Key:find("left") and 0 or 100, Key:find("bottom") and 100 or 0)
end

function Library:Notify(Info, Time, SoundId, Volume)
	if type(Info) ~= "table" then
		Info = { Description = tostring(Info), Time = Time, SoundId = SoundId, Volume = Volume }
	end
	local Lifetime = Info.Time or 4
	local Self = { Destroyed = false }

	local Slot = New("Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = NextOrder(NotifyArea), Parent = NotifyArea })
	-- cards slide in from the left or right edge, and pop up anywhere else
	local function Away()
		local X = Library.NotifyPosition.X
		local Side = X <= 10 and -1.2 or X >= 90 and 1.2 or 0
		return UDim2.fromScale(0.5 + Side, 0), Side == 0
	end
	local Start, Pops = Away()
	local Card = New("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = Start, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 0, BackgroundColor3 = "BackgroundColor", Parent = Slot })
	Corner(Card)
	Edge(Card)
	Glow(Card, 30, 0.35, Info.IconColor or "AccentColor")
	Pad(Card, 12, 10)
	List(Card, 8)
	local Scale = New("UIScale", { Scale = Pops and 0.8 or 1, Parent = Card })

	local Row = New("Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = Card })
	List(Row, 10, true, { VerticalAlignment = Enum.VerticalAlignment.Top })
	if Info.BigIcon or Info.Icon then
		MakeIcon(Info.BigIcon or Info.Icon, Info.BigIcon and 24 or 18, Row, { LayoutOrder = 1, ImageColor3 = Info.IconColor or (not Info.BigIcon and "AccentColor") or nil })
	end
	local Text = New("Frame", { Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Parent = Row })
	Fill(Text)
	List(Text, 2)
	local function Line(Order, Value, Properties)
		local Label = New("TextLabel", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = Order, Text = Value or "", Visible = Value ~= nil, Parent = Text })
		Paint(Label, Properties)
		return Label
	end
	local TitleLabel = Line(1, Info.Title, { FontFace = "BoldFont", TextColor3 = Info.TitleColor or "FontColor" })
	local DescriptionLabel = Line(2, Info.Description, { TextColor3 = Info.DescriptionColor or (Info.Title and "MutedColor" or "FontColor") })
	DescriptionLabel.TextSize = 14

	local Timed = not Info.Persist and not Info.Steps and type(Lifetime) == "number"
	local Rail = New("Frame", { Size = UDim2.new(1, 0, 0, 3), LayoutOrder = 2, BackgroundColor3 = "OutlineColor", Visible = Timed or Info.Steps ~= nil, Parent = Card })
	Corner(Rail, UDim.new(1, 0))
	local Bar = New("Frame", { Size = UDim2.fromScale(Info.Steps and 0 or 1, 1), BackgroundColor3 = WHITE, Parent = Rail })
	Corner(Bar, UDim.new(1, 0))
	Gradient(Bar)
	Glow(Bar, 10, 0.6)

	function Self:ChangeTitle(NewTitle)
		TitleLabel.Text = NewTitle or ""
		TitleLabel.Visible = NewTitle ~= nil
	end
	function Self:ChangeDescription(NewDescription)
		DescriptionLabel.Text = NewDescription or ""
		DescriptionLabel.Visible = NewDescription ~= nil
	end
	function Self:ChangeStep(Step)
		if Info.Steps then
			Tween(Bar, { Size = UDim2.fromScale(math.clamp(Step / Info.Steps, 0, 1), 1) }, 0.2)
		end
	end
	function Self:Destroy()
		if Self.Destroyed then
			return
		end
		Self.Destroyed = true
		local Goal, Shrinks = Away()
		if Shrinks then
			Tween(Scale, { Scale = 0 }, 0.15, nil, Enum.EasingDirection.In)
		else
			Tween(Card, { Position = Goal }, 0.25, nil, Enum.EasingDirection.In)
		end
		task.delay(0.27, Slot.Destroy, Slot)
	end

	Card.MouseButton1Click:Connect(function()
		if not Info.Persist then
			Self:Destroy()
		end
	end)
	if Info.SoundId then
		local Sound = Instance.new("Sound")
		Sound.SoundId = tonumber(Info.SoundId) and "rbxassetid://" .. Info.SoundId or Info.SoundId
		Sound.Volume = Info.Volume or 3
		Sound.PlayOnRemove = true
		Sound.Parent = SoundService
		Sound:Destroy()
	end

	Tween(Card, { Position = UDim2.fromScale(0.5, 0) }, 0.3)
	Tween(Scale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
	if Timed then
		TweenService:Create(Bar, TweenInfo.new(Lifetime, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
		task.delay(Lifetime, Self.Destroy, Self)
	elseif typeof(Lifetime) == "Instance" then
		Lifetime.Destroying:Once(function()
			Self:Destroy()
		end)
	elseif not Info.Persist and not Info.Steps then
		task.delay(4, Self.Destroy, Self)
	end
	return Self
end

--// Toasts: one short line, at the bottom of the screen unless moved \\--
local ToastArea = New("Frame", { Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, ZIndex = 100, Parent = ScreenGui })
local ToastLayout = List(ToastArea, 6)
AddScale(ToastArea)
Library.ToastArea = ToastArea

function Library:SetToastPosition(X, Y)
	self.ToastPosition = PlaceArea(ToastArea, self.ToastPosition, X, Y)
	X = self.ToastPosition.X
	ToastLayout.HorizontalAlignment = X < 33 and Enum.HorizontalAlignment.Left or X > 67 and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Center
end
Library:SetToastPosition()

local ToastKinds = {
	Info = { "circle-i", "AccentColor" },
	Success = { "circle-check", "GreenColor" },
	Warning = { "triangle-exclamation", "YellowColor" },
	Error = { "circle-x", "RedColor" },
}

function Library:Toast(Text, Kind, Time)
	local Style = ToastKinds[Kind] or ToastKinds.Info
	local Pill = New("TextButton", { Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0, BackgroundColor3 = "BackgroundColor", LayoutOrder = NextOrder(ToastArea), Parent = ToastArea })
	Corner(Pill, UDim.new(1, 0))
	Stroke(Pill)
	Glow(Pill, 24, 0.4, Style[2])
	Pad(Pill, 12, 0, 14, 0)
	List(Pill, 8, true)
	MakeIcon(Style[1], 16, Pill, { LayoutOrder = 1, ImageColor3 = Style[2] })
	local Label = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = Text, Parent = Pill })
	local Scale = New("UIScale", { Scale = 0.8, Parent = Pill })
	Tween(Scale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)

	local Self = {}
	function Self:SetText(NewText)
		Label.Text = NewText
	end
	function Self:Destroy()
		if Pill.Parent then
			Tween(Scale, { Scale = 0 }, 0.15, nil, Enum.EasingDirection.In)
			task.delay(0.16, Pill.Destroy, Pill)
		end
	end
	Pill.MouseButton1Click:Connect(Self.Destroy)
	task.delay(Time or 2.5, Self.Destroy, Self)
	return Self
end

--// Overlays: draggable label, button and menu \\--
local function FloatingPill(Text, Icon, IconPosition, NoScale)
	local Index = NextOrder(ScreenGui)
	local Pill = New("TextButton", {
		Position = UDim2.fromOffset(12, GuiService.TopbarInset.Height + 12 + (Index - 1) * 38),
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0,
		BackgroundColor3 = "BackgroundColor",
		ZIndex = 20,
		Parent = ScreenGui,
	})
	Corner(Pill)
	Edge(Pill)
	Glow(Pill, 24, 0.3, "AccentColor")
	Pad(Pill, 12, 0)
	List(Pill, 8, true)
	if not NoScale then
		AddScale(Pill)
	end
	if Icon then
		MakeIcon(Icon, 16, Pill, { LayoutOrder = IconPosition == "Right" and 3 or 1, ImageColor3 = "AccentColor" })
	end
	local Label = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Text = Text, Parent = Pill })
	Library:MakeDraggable(Pill, Pill)

	local Self = { Frame = Pill, Label = Label }
	function Self:SetText(NewText)
		Label.Text = NewText
	end
	function Self:SetVisible(Visible)
		Pill.Visible = Visible
	end
	function Self:Destroy()
		Pill:Destroy()
	end
	return Self
end

function Library:AddDraggableLabel(Text, Icon, IconPosition)
	return FloatingPill(Text, Icon, IconPosition)
end

function Library:AddDraggableButton(Text, Callback, ExcludeScaling, Icon, IconPosition)
	local Self = FloatingPill(Text, Icon, IconPosition, ExcludeScaling)
	local PressedAt
	Self.Frame.MouseButton1Down:Connect(function()
		PressedAt = Self.Frame.AbsolutePosition
	end)
	Self.Frame.MouseButton1Click:Connect(function()
		if Self.Frame.AbsolutePosition == PressedAt then
			Library:SafeCallback(Callback, Self)
		end
	end)
	return Self
end

function Library:AddDraggableMenu(Title)
	-- side by side, so a new menu does not cover the others
	self.MenuCount = (self.MenuCount or 0) + 1
	local Holder = Surface({
		Position = UDim2.fromOffset(12 + (self.MenuCount - 1) % 4 * 198 * self.DPIScale, 200),
		Size = UDim2.fromOffset(180, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = "BackgroundColor",
		ZIndex = 10,
		Parent = ScreenGui,
	})
	Corner(Holder)
	Edge(Holder)
	Glow(Holder, 28, 0.3, "AccentColor")
	List(Holder, 0)
	local Scale = AddScale(Holder)

	local Header = New("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Active = true, LayoutOrder = 1, Parent = Holder })
	List(Header, 4, true)
	Pad(Header, 12, 0, 8, 0)
	local Label = New("TextLabel", { Size = UDim2.fromScale(0, 1), LayoutOrder = 1, Text = Title, FontFace = "BoldFont", Parent = Header })
	Fill(Label)
	New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = "OutlineColor", LayoutOrder = 2, Parent = Holder })
	local Content = New("Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 3, Parent = Holder })
	local Layout = List(Content, 4)
	Pad(Content, 12, 8, 12, 10)
	-- as wide as the widest row; AutomaticSize would also count the full-width header
	Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		Holder.Size = UDim2.fromOffset(math.max(180, math.ceil(Layout.AbsoluteContentSize.X / Scale.Scale) + 24), 0)
	end)
	self:MakeDraggable(Holder, Header)
	return Holder, Content, Header
end

--// Keybind menu \\--
local KeybindMenu = {}
KeybindMenu.__index = KeybindMenu

local function CreateKeybindMenu()
	local Self = setmetatable({ Collapsed = false }, KeybindMenu)
	Self.Frame, Self.Content, Self.Header = Library:AddDraggableMenu("Keybinds")
	Self.Frame.Visible = false
	Self.Gear = IconButton("settings", 20, Self.Header, function()
		Self:ToggleSettings()
	end, { LayoutOrder = 2, Visible = false })
	Self.Arrow = IconButton("chevron-down", 20, Self.Header, function()
		Self:ToggleCollapsed()
	end, { LayoutOrder = 3 })
	Self.SettingsFrame, Self.SettingsContent = Library:AddDraggableMenu("Visible keybinds")
	Self.SettingsFrame.Visible = false

	Library.KeybindFrame, Library.KeybindContainer, Library.KeybindMenu = Self.Frame, Self.Content, Self
	for _, Picker in Library.KeyPickers do
		if not Picker.NoUI then
			Self:AddRow(Picker)
		end
	end
end

function KeybindMenu:AddRow(Picker)
	local Row = {}
	Row.Frame = New("TextButton", { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = NextOrder(self.Content), Parent = self.Content })
	List(Row.Frame, 8, true)
	local Box = New("Frame", { Size = UDim2.fromOffset(14, 14), LayoutOrder = 1, BackgroundColor3 = "FieldColor", Parent = Row.Frame })
	Corner(Box, UDim.new(0, 4))
	Stroke(Box)
	local Light = Glow(Box, 12, 0, "AccentColor")
	local Key = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, TextSize = 13, TextColor3 = "AccentColor", Parent = Row.Frame })
	local Name = New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3, TextSize = 14, Parent = Row.Frame })
	Row.Frame.MouseButton1Click:Connect(function()
		if Picker.Mode == "Toggle" or Picker.Mode == "Press" then
			Picker:Press()
		end
	end)

	function Row:Update()
		local State = Picker:GetState()
		Row.Frame.Visible = Picker.ShowInMenu and Picker.Value ~= "None"
		Box.Visible = Picker.Mode == "Toggle" and Library.ShowToggleFrameInKeybinds
		Paint(Box, { BackgroundColor3 = State and "AccentColor" or "FieldColor" })
		SetLight(Light, State and 0.7 or 0, 0.15)
		Key.Text = "[" .. Picker.DisplayValue .. "]"
		Name.Text = (Picker.Text or Picker.Idx or "Keybind") .. (Picker.Mode == "Toggle" and "" or " (" .. Picker.Mode .. ")")
		Paint(Name, { TextColor3 = State and "FontColor" or "MutedColor" })
	end
	function Row:Destroy()
		Row.Frame:Destroy()
		Library.KeybindMenu:RefreshSettings()
	end
	Picker.MenuRow = Row
	if Picker.DisplayValue then
		Row:Update()
	end
	self:RefreshSettings()
end

function KeybindMenu:SetCollapsed(Collapsed)
	self.Collapsed = Collapsed
	self.Content.Visible = not Collapsed
	Tween(self.Arrow, { Rotation = Collapsed and -90 or 0 }, 0.15)
end

function KeybindMenu:ToggleCollapsed()
	self:SetCollapsed(not self.Collapsed)
end

function KeybindMenu:SetVisibilityControl(Enabled)
	self.Gear.Visible = Enabled
	if not Enabled then
		self:SetSettingsOpen(false)
	end
end

function KeybindMenu:SetSettingsOpen(Open)
	self.SettingsFrame.Visible = Open
	if Open then
		self:RefreshSettings()
	end
end

function KeybindMenu:ToggleSettings()
	self:SetSettingsOpen(not self.SettingsFrame.Visible)
end

function KeybindMenu:RefreshSettings()
	if not self.SettingsFrame.Visible then
		return
	end
	for _, Child in self.SettingsContent:GetChildren() do
		if Child:IsA("GuiObject") then
			Child:Destroy()
		end
	end
	for Index, Picker in Library.KeyPickers do
		if not Picker.NoUI then
			local Row = New("TextButton", { Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = Index, Parent = self.SettingsContent })
			List(Row, 8, true)
			local Box = New("Frame", { Size = UDim2.fromOffset(14, 14), LayoutOrder = 1, Parent = Row })
			Corner(Box, UDim.new(0, 4))
			Stroke(Box)
			New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, TextSize = 14, Text = Picker.Text or Picker.Idx, Parent = Row })
			local function Update()
				Paint(Box, { BackgroundColor3 = Picker.ShowInMenu and "AccentColor" or "FieldColor" })
			end
			Row.MouseButton1Click:Connect(function()
				Picker:SetMenuVisibility(not Picker.ShowInMenu)
				Update()
			end)
			Update()
		end
	end
end

--// Footer buttons, shared by dialogs and the loading error page \\--
local FooterButtons = {}
FooterButtons.__index = FooterButtons

local function CreateFooter(Parent, Owner)
	local Frame = New("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 50, Parent = Parent })
	List(Frame, 8, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	return setmetatable({ Frame = Frame, Buttons = {}, Owner = Owner }, FooterButtons)
end

function FooterButtons:Set(Buttons)
	for Idx in table.clone(self.Buttons) do
		self:Remove(Idx)
	end
	for Idx, Info in Buttons or {} do
		self:Add(Idx, Info)
	end
	self.Frame.Visible = next(self.Buttons) ~= nil
end

function FooterButtons:Add(Idx, Info)
	self:Remove(Idx)
	local Visual = MakeButton(self.Frame, Info.Title or tostring(Idx), Info.Variant)
	Visual.Frame.LayoutOrder = Info.Order or NextOrder(self.Frame)
	Visual.Frame.AutomaticSize = Enum.AutomaticSize.X
	Visual.Inner.AutomaticSize = Enum.AutomaticSize.X
	Visual.Inner.Size = UDim2.fromScale(0, 1)
	Visual.Inner.UIPadding.PaddingLeft = UDim.new(0, 14)
	Visual.Inner.UIPadding.PaddingRight = UDim.new(0, 14)
	self.Buttons[Idx] = Visual
	self.Frame.Visible = true

	if Info.WaitTime and Info.WaitTime > 0 then
		Visual.Waiting = true
		local Cover = New("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(1, 1), BackgroundColor3 = "BackgroundColor", BackgroundTransparency = 0.35, ZIndex = 3, Parent = Visual.Frame })
		TweenService:Create(Cover, TweenInfo.new(Info.WaitTime, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
		task.delay(Info.WaitTime, function()
			Visual.Waiting = false
			Cover:Destroy()
		end)
	end
	Visual.Frame.MouseButton1Click:Connect(function()
		if Visual.Disabled or Visual.Waiting then
			return
		end
		Library:SafeCallback(Info.Callback, self.Owner)
		if self.Owner.AutoDismiss then
			self.Owner:Dismiss()
		end
	end)
	if Info.Disabled then
		self:SetDisabled(Idx, true)
	end
end

function FooterButtons:Remove(Idx)
	if self.Buttons[Idx] then
		self.Buttons[Idx].Frame:Destroy()
		self.Buttons[Idx] = nil
	end
end

function FooterButtons:SetDisabled(Idx, Disabled)
	local Visual = self.Buttons[Idx]
	if Visual then
		Visual.Disabled = Disabled
		Visual.Label.TextTransparency = Disabled and 0.6 or 0
		if Visual.Colors ~= Variants.Ghost then
			Visual.Frame.BackgroundTransparency = Disabled and 0.6 or 0
		end
	end
end

function FooterButtons:SetOrder(Idx, Order)
	if self.Buttons[Idx] then
		self.Buttons[Idx].Frame.LayoutOrder = Order
	end
end

--// Dialogs \\--
local Dialog = Class("Dialog", Container)

local function CreateDialog(Window, Idx, Info)
	local Self = setmetatable({ Idx = Idx, Items = {}, Visible = true, AutoDismiss = Info.AutoDismiss ~= false }, Dialog)
	if Library.Dialogs[Idx] then
		Library.Dialogs[Idx]:Dismiss()
	end
	Library:ClosePopups()

	Self.Holder = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 20, Parent = Window.Frame })
	Corner(Self.Holder)
	Tween(Self.Holder, { BackgroundTransparency = 0.4 }, 0.15)
	local Card = New("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -40, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 0, BackgroundColor3 = "MainColor", Parent = Self.Holder })
	New("UISizeConstraint", { MaxSize = Vector2.new(380, math.huge), Parent = Card })
	Corner(Card)
	Edge(Card)
	Glow(Card, 44, 0.4, "AccentColor")
	Pad(Card, 16)
	List(Card, 12)
	local Scale = New("UIScale", { Scale = 0.94, Parent = Card })
	Tween(Scale, { Scale = 1 }, 0.18)

	local Head = New("Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = Card })
	List(Head, 4)
	local TitleRow = New("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 1, Parent = Head })
	List(TitleRow, 8, true)
	if Info.Icon then
		MakeIcon(Info.Icon, 18, TitleRow, { LayoutOrder = 1, ImageColor3 = "AccentColor" })
	end
	Self.TitleLabel = New("TextLabel", { Size = UDim2.fromScale(0, 1), LayoutOrder = 2, TextSize = 18, FontFace = "BoldFont", Text = Info.Title or "", TextColor3 = Info.TitleColor or "FontColor", TextTruncate = Enum.TextTruncate.AtEnd, Parent = TitleRow })
	Fill(Self.TitleLabel)
	Self.DescriptionLabel = New("TextLabel", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2, TextColor3 = Info.DescriptionColor or "MutedColor", Parent = Head })
	Self:SetDescription(Info.Description)

	Self.Container = New("Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Visible = false, Parent = Card })
	List(Self.Container, 8)
	Self.Container.ChildAdded:Connect(function()
		Self.Container.Visible = true
	end)
	Self.Footer = CreateFooter(Card, Self)
	Self.Footer:Set(Info.FooterButtons)

	if Info.OutsideClickDismiss then
		Self.Holder.MouseButton1Click:Connect(function()
			Self:Dismiss()
		end)
	end
	Library.Dialogs[Idx] = Self
	return Self
end

function Dialog:SetTitle(Title)
	self.TitleLabel.Text = Title
end

function Dialog:SetDescription(Text)
	self.DescriptionLabel.Text = Text or ""
	self.DescriptionLabel.Visible = Text ~= nil and Text ~= ""
end

function Dialog:AddFooterButton(Idx, Info)
	self.Footer:Add(Idx, Info)
end

function Dialog:RemoveFooterButton(Idx)
	self.Footer:Remove(Idx)
end

function Dialog:SetButtonDisabled(Idx, Disabled)
	self.Footer:SetDisabled(Idx, Disabled)
end

function Dialog:SetButtonOrder(Idx, Order)
	self.Footer:SetOrder(Idx, Order)
end

function Dialog:Dismiss()
	if self.Dismissed then
		return
	end
	self.Dismissed = true
	Library:ClosePopups()
	DestroyItems(self)
	self.Holder:Destroy()
	if Library.Dialogs[self.Idx] == self then
		Library.Dialogs[self.Idx] = nil
	end
end

--// Loading screen \\--
local Loading = {}
Loading.__index = Loading

function Library:CreateLoading(Info)
	Info = Info or {}
	local Self = setmetatable({ CurrentStep = Info.CurrentStep or 0, TotalSteps = Info.TotalSteps or 1, SpinTime = Info.LoadingIconTweenTime or 1 }, Loading)
	local Width, Side = Info.ContentWidth or Info.WindowWidth or 380, Info.SidebarWidth or 200

	Self.Frame = Surface({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, Info.WindowHeight or 240), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = "BackgroundColor", ZIndex = 40, Parent = ScreenGui })
	Corner(Self.Frame)
	Edge(Self.Frame)
	LightWindow(Self.Frame)
	List(Self.Frame, 0, true)
	AddScale(Self.Frame)
	if Info.AlwaysOnTop then
		self:SetAlwaysOnTop(true)
	end

	local function Page(Order)
		local Frame = New("Frame", { Size = UDim2.new(0, Width, 1, 0), BackgroundTransparency = 1, LayoutOrder = Order, Parent = Self.Frame })
		Pad(Frame, 24, 20)
		List(Frame, 10, false, { HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center })
		return Frame
	end
	local function Text(Parent, Order, Properties)
		local Label = New("TextLabel", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = Order, Parent = Parent })
		Paint(Label, Properties)
		return Label
	end

	Self.Main = Page(1)
	local Brand = New("Frame", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, LayoutOrder = 1, Parent = Self.Main })
	List(Brand, 10, true)
	if Info.Icon then
		MakeIcon(Info.Icon, 24, Brand, { Size = Info.IconSize or UDim2.fromOffset(24, 24) })
	else
		MakeMark(Brand, 22)
	end
	New("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = Info.Title or "Mercury", TextSize = 20, FontFace = "BoldFont", LayoutOrder = 2, Parent = Brand })
	Self.IconColor = Info.LoadingIconColor or "AccentColor"
	Self.IconSlot = New("Frame", { Size = UDim2.fromOffset(28, 40), BackgroundTransparency = 1, LayoutOrder = 2, Parent = Self.Main })
	Self.Message = Text(Self.Main, 3, { FontFace = "BoldFont" })
	Self.Message.Text = "Loading"
	Self.Description = Text(Self.Main, 4, { TextColor3 = "MutedColor" })
	Self.Description.TextSize = 14
	Self.Description.Visible = false
	local Rail = New("Frame", { Size = UDim2.new(1, 0, 0, 5), BackgroundColor3 = "HoverColor", LayoutOrder = 5, Parent = Self.Main })
	Corner(Rail, UDim.new(1, 0))
	Self.Bar = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, Parent = Rail })
	Corner(Self.Bar, UDim.new(1, 0))
	Gradient(Self.Bar)
	BarGlow(Self.Bar)
	Self.Counter = Text(Self.Main, 6, { TextColor3 = "FaintColor" })
	Self.Counter.TextSize = 13

	Self.Error = Page(1)
	Self.Error.Visible = false
	MakeIcon("circle-x", 30, Self.Error, { LayoutOrder = 1, ImageColor3 = "RedColor" })
	Self.ErrorLabel = Text(Self.Error, 2, { TextColor3 = "FontColor" })
	Self.ErrorLabel.Text = "Something went wrong."
	Self.Footer = CreateFooter(Self.Error, Self)
	Self.Footer.Frame.UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	-- the sidebar takes elements like a groupbox
	local SideFrame = New("ScrollingFrame", { Size = UDim2.new(0, Side, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = "MainColor", LayoutOrder = 2, Visible = Info.ShowSidebar == true, Parent = Self.Frame })
	Corner(SideFrame)
	Pad(SideFrame, 14)
	List(SideFrame, 8)
	Self.Sidebar = setmetatable({ Holder = SideFrame, Container = SideFrame, Items = {}, Visible = true }, Container)

	Self:SetLoadingIcon(Info.LoadingIcon or "arrow-spin-clockwise")
	Self:SetCurrentStep(Self.CurrentStep)
	self.ActiveLoading = Self
	if self.Window and self.Toggled then
		self:Toggle(false)
	end

	Self.Spin = self:GiveSignal(RunService.RenderStepped:Connect(function(Delta)
		if Self.SpinTime > 0 then
			Self.IconSlot.Rotation = (Self.IconSlot.Rotation + 360 * Delta / Self.SpinTime) % 360
		end
	end))
	return Self
end

function Loading:SetMessage(Text)
	self.Message.Text = Text
end

function Loading:SetDescription(Text)
	self.Description.Text = Text or ""
	self.Description.Visible = Text ~= nil and Text ~= ""
end

function Loading:SetCurrentStep(Step)
	self.CurrentStep = Step
	Tween(self.Bar, { Size = UDim2.fromScale(self.TotalSteps > 0 and math.clamp(Step / self.TotalSteps, 0, 1) or 0, 1) }, 0.3)
	self.Counter.Text = Step .. " / " .. self.TotalSteps
end

function Loading:SetTotalSteps(Steps)
	self.TotalSteps = Steps
	self:SetCurrentStep(self.CurrentStep)
end

function Loading:SetLoadingIcon(Icon)
	if self.Icon then
		self.Icon:Destroy()
	end
	self.Icon = MakeIcon(Icon, 26, self.IconSlot, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = self.IconColor })
end

function Loading:SetLoadingIconTweenTime(Time)
	self.SpinTime = Time
	if Time <= 0 then
		self.IconSlot.Rotation = 0
	end
end

function Loading:SetLoadingIconColor(Color)
	self.IconColor = Color
	PaintIcon(self.Icon, Color)
end

function Loading:ShowSidebarPage(Visible)
	self.Sidebar.Holder.Visible = Visible
end

function Loading:ShowErrorPage(Visible)
	self.Error.Visible = Visible
	self.Main.Visible = not Visible
	Library.Cursor:Watch()
end

function Loading:SetErrorMessage(Text)
	self.ErrorLabel.Text = Text
end

function Loading:SetErrorButtons(Buttons)
	self.Footer:Set(Buttons)
end

function Loading:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	self.Spin:Disconnect()
	DestroyItems(self.Sidebar)
	self.Frame:Destroy()
	if Library.ActiveLoading == self then
		Library.ActiveLoading = nil
	end
	if Library.Window and Library.Window.AutoShow then
		Library:Toggle(true)
	end
end
Loading.Continue = Loading.Destroy

--// Custom cursor \\--
do
	local Holder = New("Frame", { Size = UDim2.new(), BackgroundTransparency = 1, Visible = false, ZIndex = 300, Parent = ScreenGui })
	local Bars = {}
	for _, Size in { { 13, 3 }, { 3, 13 } } do
		local Edge = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(Size[1], Size[2]), BackgroundColor3 = BLACK, Parent = Holder })
		table.insert(Bars, New("Frame", { Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), BackgroundColor3 = WHITE, ZIndex = 2, Parent = Edge }))
	end
	local Cursor = { Color = WHITE, Size = UDim2.fromOffset(24, 24) }
	local Icon

	function Cursor:ChangeCrossColor(Color)
		for _, Bar in Bars do
			Bar.BackgroundColor3 = Color
		end
	end
	function Cursor:ResetCross()
		self:ChangeCrossColor(WHITE)
	end
	function Cursor:ShowCross(Visible)
		for _, Bar in Bars do
			Bar.Parent.Visible = Visible
		end
	end
	function Cursor:ChangeIcon(Name)
		self:ResetIcon(true)
		if Name and Name ~= "" then
			Icon = Library:CreateIcon(Library:GetCustomIcon(Name), { AnchorPoint = Vector2.new(0.5, 0.5), Size = self.Size, ImageColor3 = self.Color, Parent = Holder })
			self:ShowCross(false)
		end
	end
	function Cursor:ChangeIconColor(Color)
		self.Color = Color
		if Icon then
			PaintIcon(Icon, Color)
		end
	end
	function Cursor:ChangeIconSize(Size)
		self.Size = Size
		if Icon then
			Icon.Size = Size
			if Icon:IsA("TextLabel") then
				Icon.TextSize = Size.Y.Offset
			end
		end
	end
	function Cursor:ResetIcon(KeepStyle)
		if Icon then
			Icon:Destroy()
			Icon = nil
		end
		if not KeepStyle then
			self.Color, self.Size = WHITE, UDim2.fromOffset(24, 24)
		end
		self:ShowCross(true)
	end
	function Cursor:ResetCursor()
		self:ResetCross()
		self:ResetIcon()
	end
	Library.Cursor = Cursor

	-- a visible Modal button frees the mouse in first person
	Library.Unlock = New("TextButton", { Size = UDim2.new(), Modal = true, Visible = false, Parent = ScreenGui })

	-- shows or hides the mouse icon over the game's own setting, which many shooters keep off
	local Overridden = false
	local function WriteIcon(Behavior)
		if UserInputService.OverrideMouseIconBehavior ~= Behavior then
			UserInputService.OverrideMouseIconBehavior = Behavior
		end
	end
	local function SetIcon(Mode)
		Overridden = Mode ~= "None"
		pcall(WriteIcon, Enum.OverrideMouseIconBehavior[Mode])
	end

	local Watching
	local function Update()
		local Loading = Library.ActiveLoading
		local Open = Library.Toggled or (Loading ~= nil and Loading.Error.Visible)
		local Show = Open and Library.ShowCustomCursor and not Library.IsMobile and not GuiService.MenuIsOpen
		Library.Unlock.Visible = Open and Library.UnlockMouse
		Holder.Visible = Show
		if Show then
			local Mouse = UserInputService:GetMouseLocation()
			Holder.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
		end
		-- Roblox's own menu sets the icon itself while it is open
		if not GuiService.MenuIsOpen then
			local Mode = Show and "ForceHide" or Library.Unlock.Visible and "ForceShow" or "None"
			if Overridden or Mode ~= "None" then
				SetIcon(Mode)
			end
		end
		if not Open and not Overridden then
			Watching:Disconnect()
			Watching = nil
		end
	end

	--// Runs every frame while the window or a loading error is open, and stops by itself
	function Cursor:Watch()
		Watching = Watching or RunService.RenderStepped:Connect(Update)
	end
	table.insert(Library.UnloadCallbacks, function()
		if Watching then
			Watching:Disconnect()
		end
		if Overridden then
			SetIcon("None")
		end
	end)
end

--// Window \\--
local Window = Class("Window")

function Library:SetAlwaysOnTop(Enabled)
	-- OnTopOfCoreBlur can only be written by executors
	return (pcall(function()
		ScreenGui.OnTopOfCoreBlur = Enabled
	end))
end

function Library:CreateWindow(Info)
	assert(not self.Window, "CreateWindow: this library instance already has a window")
	Info = Info or {}
	local Self = setmetatable({
		AutoShow = Info.AutoShow ~= false,
		Layouts = {},
		TabStyle = Info.TabButtonsStyle or {},
		MinSidebarWidth = Info.MinSidebarWidth or 140,
		CompactWidth = Info.SidebarCompactWidth or 56,
		MinContainerWidth = Info.MinContainerWidth or 400,
		CanCompact = Info.EnableCompacting ~= false,
		CompactBelow = Info.CompactWidthActivation or (Info.MinSidebarWidth or 140) * (Info.SidebarCollapseThreshold or 0.75),
		Snap = { Enabled = Info.Snapping == true, Distance = Info.SnapDistance or 16, Margin = Info.SnapMargin or 8 },
	}, Window)
	self.Window = Self

	if Info.Font then
		self:SetFont(Info.Font)
	end
	if Info.CornerRadius then
		self:SetCornerRadius(Info.CornerRadius)
	end
	if Info.Glow then
		self:SetGlow(Info.Glow)
	end
	if Info.NotifySide then
		self:SetNotifySide(Info.NotifySide)
	end
	if Info.NotifyPosition then
		self:SetNotifyPosition(Info.NotifyPosition.X, Info.NotifyPosition.Y)
	end
	if Info.ToastPosition then
		self:SetToastPosition(Info.ToastPosition.X, Info.ToastPosition.Y)
	end
	if Info.ToggleKeybind then
		self.ToggleKeybind = Info.ToggleKeybind
	end
	self.UnlockMouse = Info.UnlockMouseWhileOpen ~= false
	if Info.ShowCustomCursor ~= nil then
		self.ShowCustomCursor = Info.ShowCustomCursor
	end
	self.GlobalSearch = Info.GlobalSearch ~= false
	if Info.Animations == false then
		for Name in self.Animations do
			self.Animations[Name] = false
		end
	end
	Self:SetAnimations(Info.Animations or nil, Info.TabTransitionTime, Info.TabSwipeOffset, Info.TabSwipeFrom)
	if Info.AlwaysOnTop then
		self:SetAlwaysOnTop(true)
	end

	-- frame
	local Screen = ScreenGui.AbsoluteSize / self.DPIScale
	local Wanted = Info.Size or UDim2.fromOffset(760, 540)
	Self.WantedSize = Vector2.new(Wanted.X.Offset + Wanted.X.Scale * Screen.X, Wanted.Y.Offset + Wanted.Y.Scale * Screen.Y)
	local Size = Self:SizeOnScreen()
	Self.Compacted = Info.SidebarCompacted == true or (Info.SidebarCompacted == nil and Self.CanCompact and Size.X.Offset < 480)
	local Center = Info.Center ~= false and not Info.Position
	Self.Frame = Surface({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = Center and UDim2.fromScale(0.5, 0.5) or (Info.Position or UDim2.fromOffset(6, 6)) + UDim2.fromOffset(Size.X.Offset * self.DPIScale / 2, Size.Y.Offset * self.DPIScale / 2),
		Size = Size,
		BackgroundColor3 = "BackgroundColor",
		Visible = false,
		Parent = ScreenGui,
	})
	Corner(Self.Frame)
	Edge(Self.Frame)
	LightWindow(Self.Frame)
	self.WindowScale = AddScale(Self.Frame)
	Self.Background = New("ImageLabel", { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.8, Parent = Self.Frame })
	Corner(Self.Background)
	Self:SetBackgroundImage(Info.BackgroundImage)

	-- header
	local HeaderHeight, FooterHeight = 50, 24
	local Header = New("Frame", { Size = UDim2.new(1, 0, 0, HeaderHeight), BackgroundTransparency = 1, Active = true, ZIndex = 2, Parent = Self.Frame })
	Self.Brand = New("Frame", { Size = UDim2.new(0, 180, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true, Parent = Header })
	List(Self.Brand, 10, true)
	Pad(Self.Brand, 16, 0, 8, 0)
	if Info.Icon then
		MakeIcon(Info.Icon, 22, Self.Brand, { Size = Info.IconSize or UDim2.fromOffset(22, 22) })
	else
		MakeMark(Self.Brand, 20)
	end
	Self.Title = New("TextLabel", { Size = UDim2.fromScale(0, 1), LayoutOrder = 2, Text = Info.Title or "Mercury", TextSize = 18, FontFace = "BoldFont", TextTruncate = Enum.TextTruncate.AtEnd, Parent = Self.Brand })
	Fill(Self.Title)
	TextGlow(Self.Title, 0.6)

	Self.Top = New("Frame", { BackgroundTransparency = 1, Parent = Header })
	List(Self.Top, 10, true)
	Pad(Self.Top, 12, 0)
	Self.TabInfo = New("Frame", { Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Visible = false, Parent = Self.Top })
	Fill(Self.TabInfo)
	List(Self.TabInfo, 0)
	Self.InfoTitle = New("TextLabel", { Size = UDim2.new(1, 0, 0, 17), FontFace = "BoldFont", TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1, Parent = Self.TabInfo })
	Self.InfoText = New("TextLabel", { Size = UDim2.new(1, 0, 0, 14), TextSize = 13, TextColor3 = "MutedColor", TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2, Parent = Self.TabInfo })

	Self.SearchHolder = New("Frame", { Size = Info.SearchbarSize or UDim2.fromOffset(190, 30), BackgroundTransparency = 1, LayoutOrder = 2, Parent = Self.Top })
	Self.SearchFlex = New("UIFlexItem", { FlexMode = Enum.UIFlexMode.None, Parent = Self.SearchHolder })
	Self.SearchFixed = Info.SearchbarSize ~= nil
	if Info.DisableSearch then
		Self.SearchHolder.BackgroundTransparency = 1
	else
		Self.SearchBox = TextField(Self.SearchHolder, { Size = UDim2.fromScale(1, 1), PlaceholderText = "Search" })
		Self.SearchBox.UIPadding.PaddingLeft = UDim.new(0, 30)
		MakeIcon("search", 14, Self.SearchHolder, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), ZIndex = 2 })
		Self.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			Library:Search(Self.SearchBox.Text)
		end)
	end
	local HideButton = IconButton("minus", 24, Self.Top, function()
		Library:Toggle(false)
		if not Library.IsMobile then
			local Bind = Library.ToggleKeybind
			local Name = type(Bind) == "table" and Bind.DisplayValue or Bind.Name
			Library:Toast("Press " .. (ShortKeys[Name] or Name) .. " to open " .. StripTags(Self.Title.Text) .. " again")
		end
	end, { LayoutOrder = 3 })
	Hint(HideButton, function()
		return "Hide window"
	end)
	self:MakeDraggable(Self.Frame, Header, nil, Self.Snap)

	-- the bright line under the header
	local Horizon = New("Frame", { Position = UDim2.fromOffset(0, HeaderHeight), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, ZIndex = 3, Parent = Self.Frame })
	local Fade = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(0.3, 0.1),
		NumberSequenceKeypoint.new(1, 0.9),
	})
	Gradient(Horizon).Transparency = Fade
	Glow(Horizon, 20, 0.8, nil, nil, function(Shadow)
		Shadow.UIGradient.Transparency = Fade
	end)

	-- sidebar
	Self.Sidebar = New("ScrollingFrame", { Position = UDim2.fromOffset(0, HeaderHeight + 1), ScrollBarThickness = 0, Parent = Self.Frame })
	List(Self.Sidebar, Self.TabStyle.Gap or 4)
	Pad(Self.Sidebar, 8, 10)
	Self.SideLine = New("Frame", { Size = UDim2.new(0, 1, 1, -HeaderHeight - FooterHeight - 1), BackgroundColor3 = "OutlineColor", Parent = Self.Frame })
	Self.Content = New("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Parent = Self.Frame })
	Self.HeaderHeight, Self.FooterHeight = HeaderHeight, FooterHeight

	if Info.EnableSidebarResize then
		local Grip = New("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 9, 1, 0), ZIndex = 5, Parent = Self.SideLine })
		OnHover(Grip, function(Hovering)
			Paint(Self.SideLine, { BackgroundColor3 = Hovering and "AccentColor" or "OutlineColor" }, 0.12)
		end)
		OnDrag(Grip, nil, function(Position)
			local Width = (Position.X - Self.Frame.AbsolutePosition.X) / self.WindowScale.Scale
			local Compact = Self.CanCompact and Width < Self.CompactBelow
			if Compact ~= Self.Compacted then
				Self:SetCompact(Compact)
			end
			if not Compact then
				Self:SetSidebarWidth(Width)
			end
		end)
	end

	-- footer
	New("Frame", { Position = UDim2.new(0, 0, 1, -FooterHeight), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = "OutlineColor", Parent = Self.Frame })
	Self.Footer = New("TextLabel", { Position = UDim2.new(0, 16, 1, -FooterHeight), Size = UDim2.new(1, -48, 0, FooterHeight), Text = Info.Footer or "", TextSize = 13, TextColor3 = "FaintColor", TextTruncate = Enum.TextTruncate.AtEnd, Parent = Self.Frame })
	if Info.Resizable ~= false then
		local Grip = New("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(FooterHeight, FooterHeight), ZIndex = 6, Parent = Self.Frame })
		for Index = 1, 3 do
			local Dash = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6 - Index * 2, 1, -6 - Index * 2), Size = UDim2.fromOffset(Index * 4, 1), Rotation = -45, BackgroundColor3 = "FaintColor", Parent = Grip })
			Dash.Name = "Dash"
		end
		local From, StartSize, StartPosition
		OnDrag(Grip, function(Position)
			From, StartSize = Position, Self.Frame.Size
			StartPosition = ToScreen(Self.Frame.AbsolutePosition)
		end, function(Position)
			local Scale = self.WindowScale.Scale
			local Delta = (Position - From) / Scale
			local Width = math.floor(math.max(StartSize.X.Offset + Delta.X, 440) / 2) * 2
			local Height = math.floor(math.max(StartSize.Y.Offset + Delta.Y, 300) / 2) * 2
			Self.WantedSize = Vector2.new(Width, Height)
			Self.Frame.Size = UDim2.fromOffset(Width, Height)
			Self.Frame.Position = UDim2.fromOffset(StartPosition.X + Width * Scale / 2, StartPosition.Y + Height * Scale / 2)
		end)
	end

	Self.Content:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		Self:UpdateColumns()
	end)
	ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		Self:FitScreen()
	end)
	Self.Group = { Window = Self, Tabs = self.Tabs, ButtonParent = Self.Sidebar, Host = Self.Content }
	Self.SidebarWidth = math.max(Info.SidebarWidth or 180, Self.MinSidebarWidth)
	Self:ApplySidebar()
	Self:HideTabInfo()

	CreateKeybindMenu()

	if self.IsMobile and Info.ShowMobileButtons ~= false then
		local IsRight = Info.MobileButtonsSide == "Right"
		local function Place(Pill, Y)
			Pill.Frame.AnchorPoint = Vector2.new(IsRight and 1 or 0, 0)
			Pill.Frame.Position = UDim2.new(IsRight and 1 or 0, IsRight and -12 or 12, 0, Y)
		end
		Self.MobileToggle = self:AddDraggableButton("Menu", function()
			Library:Toggle()
		end, false, "menu")
		Self.MobileLock = self:AddDraggableButton("Lock", function(Pill)
			Library.CantDragForced = not Library.CantDragForced
			Pill:SetText(Library.CantDragForced and "Unlock" or "Lock")
		end, false, "lock")
		Place(Self.MobileToggle, 60)
		Place(Self.MobileLock, 100)
	end

	if Self.AutoShow and not self.ActiveLoading then
		task.defer(function()
			if not Library.Unloaded and not Library.ActiveLoading then
				Library:Toggle(true)
			end
		end)
	end
	return Self
end

--// The wanted size, or less when the screen is smaller. Even numbers keep the centered window on whole pixels
function Window:SizeOnScreen()
	local Screen = ScreenGui.AbsoluteSize / Library.DPIScale
	return UDim2.fromOffset(
		math.floor(math.min(self.WantedSize.X, Screen.X - 16) / 2) * 2,
		math.floor(math.min(self.WantedSize.Y, Screen.Y - 16) / 2) * 2
	)
end

function Window:FitScreen()
	local Size, At, Screen = self:SizeOnScreen(), ToScreen(self.Frame.AbsolutePosition), ScreenGui.AbsoluteSize
	local Reachable = At.Y >= 0 and At.Y < Screen.Y - 30 and At.X < Screen.X - 60
	if Size ~= self.Frame.Size or not Reachable then
		self.Frame.Size = Size
		self.Frame.Position = UDim2.fromScale(0.5, 0.5)
	end
end

function Window:UpdateColumns()
	local Width = self.Content.AbsoluteSize.X / WindowScale()
	local Narrow = Width < self.MinContainerWidth
	self.RoomForInfo = Width >= 340
	self:LayoutTop()
	if Narrow ~= self.Narrow then
		self.Narrow = Narrow
		for _, Tab in self.Layouts do
			Tab:Layout()
		end
	end
end

function Window:LayoutTabButton(Tab)
	local Padding = self.TabStyle.Padding or 6
	local HasIcon = Tab.Icon ~= nil
	local HasText = Tab.Description ~= nil and Tab.Description ~= ""
	Tab.Button.Size = UDim2.new(1, 0, 0, HasText and not self.Compacted and 46 or 40)
	Tab.Tile.Visible = HasIcon or self.Compacted
	Tab.Tile.Text = HasIcon and "" or Tab.Name:match(utf8.charpattern) or "" -- the first letter stands in for a missing icon
	Tab.Tile.AnchorPoint = Vector2.new(self.Compacted and 0.5 or 0, 0.5)
	Tab.Tile.Position = self.Compacted and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, Padding + 4, 0.5, 0)
	local Left = HasIcon and Padding + 36 or Padding + 8
	Tab.Titles.Visible = not self.Compacted
	Tab.Titles.Position = UDim2.new(0, Left, 0.5, 0)
	Tab.Titles.Size = UDim2.new(1, -Left - 6, 0, 0)
end

function Window:ApplySidebar()
	local Width = self:GetSidebarWidth()
	local Top, Bottom = self.HeaderHeight + 1, self.FooterHeight
	self.Sidebar.Size = UDim2.new(0, Width, 1, -Top - Bottom)
	self.SideLine.Position = UDim2.fromOffset(Width, Top)
	self.Content.Position = UDim2.fromOffset(Width + 1, Top)
	self.Content.Size = UDim2.new(1, -Width - 1, 1, -Top - Bottom)
	self.Brand.Size = UDim2.new(0, Width, 1, 0)
	self.Title.Visible = not self.Compacted
	self.Top.Position = UDim2.fromOffset(Width, 0)
	self.Top.Size = UDim2.new(1, -Width, 1, 0)
	for _, Tab in Library.Tabs do
		self:LayoutTabButton(Tab)
	end
end

function Window:GetSidebarWidth()
	return self.Compacted and self.CompactWidth or self.SidebarWidth
end

function Window:IsSidebarCompacted()
	return self.Compacted
end

function Window:SetSidebarWidth(Width)
	local Max = math.max(self.Frame.Size.X.Offset * 0.5, self.MinSidebarWidth)
	self.SidebarWidth = math.floor(math.clamp(Width, self.MinSidebarWidth, Max))
	self:ApplySidebar()
end

function Window:SetCompact(Compact)
	self.Compacted = Compact
	self:ApplySidebar()
end

function Window:AddTab(...)
	local Info = ParseTab(...)
	return SetupNormalTab(CreateTab(Tab, self.Group, Info), Info)
end

function Window:AddKeyTab(...)
	local Info = ParseTab(...)
	local Self = CreateTab(KeyTab, self.Group, Info)
	local Page = CreatePage(Self)
	Page.UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	Page.UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	Self.Container = New("Frame", { Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = Page })
	New("UISizeConstraint", { MaxSize = Vector2.new(360, math.huge), Parent = Self.Container })
	List(Self.Container, 10)
	Self.Centered = true
	return FinishTab(Self, Info)
end

function Window:AddCustomTab(...)
	local Info = ParseTab(...)
	local Self = CreateTab(Tab, self.Group, Info)
	Self.Page = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = self.Content })
	FinishTab(Self, Info)
	return Self.Page, Self
end

function Window:AddDialog(Idx, Info)
	if type(Idx) == "table" then
		Idx, Info = Idx.Title or "Dialog", Idx
	end
	return CreateDialog(self, Idx, Info or {})
end

function Window:ChangeTitle(Title)
	self.Title.Text = Title
end

function Window:SetFooter(Text)
	self.Footer.Text = Text
end

function Window:SetAlwaysOnTop(Enabled)
	return Library:SetAlwaysOnTop(Enabled)
end

function Window:SetBackgroundImage(Source)
	local Icon = Source and Source ~= "" and Library:GetCustomIcon(Source)
	self.Background.Image = Icon and Icon.Url or ""
end

function Window:SetCornerRadius(Radius)
	Library:SetCornerRadius(Radius)
end

function Window:SetSnapping(Enabled, Distance, Margin)
	self.Snap.Enabled = Enabled
	self.Snap.Distance = Distance or self.Snap.Distance
	self.Snap.Margin = Margin or self.Snap.Margin
end

function Window:SetAnimations(Animations, Time, Offset, From)
	for Name, Enabled in Animations or {} do
		Library.Animations[Name] = Enabled
	end
	Library.TabTransitionTime = Time or Library.TabTransitionTime
	Library.TabSwipeOffset = Offset or Library.TabSwipeOffset
	Library.TabSwipeFrom = From or Library.TabSwipeFrom
end

function Window:LayoutTop()
	local Shown = self.HasInfo and self.RoomForInfo ~= false
	self.TabInfo.Visible = Shown
	self.SearchFlex.FlexMode = (Shown or self.SearchFixed) and Enum.UIFlexMode.None or Enum.UIFlexMode.Fill
end

function Window:ShowTabInfo(Name, Description)
	self.InfoTitle.Text = Name
	self.InfoText.Text = Description or ""
	self.InfoText.Visible = Description ~= nil and Description ~= ""
	self.HasInfo = true
	self:LayoutTop()
end

function Window:HideTabInfo()
	self.HasInfo = false
	self:LayoutTop()
end

function Window:Toggle(Visible)
	Library:Toggle(Visible)
end

function Library:Toggle(Visible)
	local Self = self.Window
	if not Self or self.Unloaded then
		return
	end
	if Visible == nil then
		Visible = not self.Toggled
	end
	if Visible == self.Toggled then
		return
	end
	self.Toggled = Visible
	self.Cursor:Watch()
	self:ClosePopups()

	local Scale = self.WindowScale
	if not self.Animations.ToggleWindow then
		Self.Frame.Visible = Visible
		return
	end
	if Visible then
		Scale.Scale = self.DPIScale * 0.94
		Self.Frame.Visible = true
		Tween(Scale, { Scale = self.DPIScale }, 0.2)
	else
		Tween(Scale, { Scale = self.DPIScale * 0.94 }, 0.1).Completed:Once(function()
			if not self.Toggled then
				Self.Frame.Visible = false
				Scale.Scale = self.DPIScale
			end
		end)
	end
end

--// Lifecycle \\--
function Library:OnUnload(Callback)
	table.insert(self.UnloadCallbacks, Callback)
end

function Library:Unload()
	if self.Unloaded then
		return
	end
	for _, Callback in self.UnloadCallbacks do
		self:SafeCallback(Callback)
	end
	self.Unloaded = true
	self.Toggled = false
	for _, Connection in self.Signals do
		Connection:Disconnect()
	end
	table.clear(Popups)
	table.clear(Dependent)
	ScreenGui:Destroy()
end

return Library
