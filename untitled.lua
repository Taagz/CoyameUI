-- Created By: Nvrmorrow
-- Developer: LTRSD3
-- Developer: WermdDevs

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local CoyameUI = {}
CoyameUI.__index = CoyameUI
CoyameUI.Version = "1.1.0"

CoyameUI.DefaultBackground = "rbxassetid://97616874135751"

local Theme = {
	Base = Color3.fromRGB(2, 22, 24),
	Panel = Color3.fromRGB(0, 8, 10),
	Accent = Color3.fromRGB(0, 90, 96),
	AccentHover = Color3.fromRGB(0, 114, 121),
	Element = Color3.fromRGB(14, 38, 41),
	ElementHover = Color3.fromRGB(22, 52, 56),
	Field = Color3.fromRGB(62, 70, 70),
	Text = Color3.fromRGB(245, 250, 250),
	SubText = Color3.fromRGB(150, 175, 176),
}

local DEFAULT_THEME = table.clone(Theme)

local FONTS = {
	["Josefin Sans"] = "JosefinSans",
	["Gotham"] = "GothamSSm",
	["Source Sans"] = "SourceSansPro",
	["Roboto"] = "Roboto",
	["Ubuntu"] = "Ubuntu",
	["Montserrat"] = "Montserrat",
}
local FONT_NAMES = { "Josefin Sans", "Gotham", "Source Sans", "Roboto", "Ubuntu", "Montserrat" }
local fontName = "Josefin Sans"

-- Propriedades que aceitam "@Chave" para seguir o tema.
local THEMED = {
	BackgroundColor3 = true,
	TextColor3 = true,
	ScrollBarImageColor3 = true,
	Color = true,
	FontFace = true,
}

local function resolve(key)
	if key == "Bold" or key == "Regular" then
		return Font.new("rbxasset://fonts/families/" .. FONTS[fontName] .. ".json", Enum.FontWeight[key])
	end
	return Theme[key]
end

local WINDOW_WIDTH, WINDOW_HEIGHT, HEADER_HEIGHT = 642, 493, 56

local function create(className, props, children)
	local instance = Instance.new(className)
	for key, value in props or {} do
		if key == "Parent" then
			continue
		end
		if THEMED[key] and type(value) == "string" then
			local themeKey = string.sub(value, 2)
			instance:SetAttribute("Theme_" .. key, themeKey)
			instance[key] = resolve(themeKey)
		else
			instance[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = instance
	end
	if props and props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

local function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function tween(instance, duration, goal, style)
	local animation = TweenService:Create(
		instance,
		TweenInfo.new(duration, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		goal
	)
	animation:Play()
	return animation
end

local function label(props)
	local defaults = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = "@Bold",
		TextColor3 = "@Text",
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}
	for key, value in props do
		defaults[key] = value
	end
	return create("TextLabel", defaults)
end

local function button(props, radius)
	local defaults = {
		AutoButtonColor = false,
		BorderSizePixel = 0,
		BackgroundColor3 = "@Accent",
		FontFace = "@Bold",
		TextColor3 = "@Text",
		TextSize = 15,
		Text = "",
	}
	for key, value in props do
		defaults[key] = value
	end
	local instance = create("TextButton", defaults)
	corner(radius or 8).Parent = instance
	return instance
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

-- Funções puras (testáveis fora do jogo)
local function snap(value, minimum, maximum, increment)
	local steps = math.floor((value - minimum) / increment + 0.5)
	local result = minimum + steps * increment
	result = math.floor(result * 1e6 + 0.5) / 1e6
	return math.clamp(result, minimum, maximum)
end

local function isFiniteNumber(value)
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local fileStorage

local STATE_FILE = "coyame_state.txt"

-- Aceita só .txt e .lua, sem caminhos.
local function normalizeName(name)
	if type(name) ~= "string" then
		return nil
	end
	name = string.match(name, "^%s*(.-)%s*$")
	if not string.find(name, ".", 1, true) then
		name ..= ".txt"
	end
	local base, extension = string.match(name, "^([%w_%- ]+)%.(%a+)$")
	if not base or #base > 40 then
		return nil
	end
	extension = string.lower(extension)
	if extension ~= "txt" and extension ~= "lua" then
		return nil
	end
	local result = base .. "." .. extension
	if string.lower(result) == STATE_FILE then
		return nil
	end
	return result
end

-- Arquivos só existem se o ambiente tiver estas funções; no Studio retorna nil.
function fileStorage()
	if type(writefile) ~= "function" or type(readfile) ~= "function" or type(isfile) ~= "function" then
		return nil
	end
	local folder = ""
	if type(makefolder) == "function" and type(isfolder) == "function" then
		if not isfolder("CoyameUI") then
			makefolder("CoyameUI")
		end
		folder = "CoyameUI/"
	end
	return {
		Save = function(name, content)
			writefile(folder .. name, content)
			return true
		end,
		Load = function(name)
			return isfile(folder .. name) and readfile(folder .. name) or nil
		end,
		List = type(listfiles) == "function" and function()
			local names = {}
			for _, path in listfiles(folder) do
				table.insert(names, string.match(path, "[^/\\]+$"))
			end
			return names
		end or nil,
	}
end

----------------------------------------------------------------------
-- Janela
----------------------------------------------------------------------

function CoyameUI:CreateWindow(options)
	options = options or {}
	for key, value in DEFAULT_THEME do
		Theme[key] = value
	end
	fontName = "Josefin Sans"
	local window = setmetatable({
		Flags = {},
		Tabs = {},
		_connections = {},
		_keybinds = {},
		_drag = nil,
		_listening = nil,
		_query = "",
		_notifyToken = 0,
		_minimized = false,
		_visible = true,
		_destroyed = false,
		_memory = {},
		_profile = "padrao.txt",
		_autoSave = false,
		_saveToken = 0,
		_loading = false,
		_storage = options.Storage or fileStorage(),
		ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift,
		AnimationSpeed = 1,
	}, CoyameUI)

	local parent = options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local previous = parent:FindFirstChild("CoyameUI")
	if previous then
		previous:Destroy()
	end

	window.Gui = create("ScreenGui", {
		Name = "CoyameUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent,
	})

	window:_connect(window.Gui.Destroying, function()
		window:Destroy()
	end)

	window.Scale = create("UIScale", { Scale = 0.85 })
	window.Root = create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
		BackgroundColor3 = "@Base",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Parent = window.Gui,
	}, { corner(10), window.Scale })

	window.Background = create("ImageLabel", {
		Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
		BackgroundTransparency = 1,
		Image = options.Background or CoyameUI.DefaultBackground,
		ScaleType = Enum.ScaleType.Crop,
		Parent = window.Root,
	}, { corner(10) })

	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
		BackgroundTransparency = 1,
		Active = true,
		Parent = window.Root,
	})
	label({
		Position = UDim2.fromOffset(11, 9),
		Size = UDim2.new(1, -110, 0, 32),
		Text = options.Title or "CoyameUI",
		TextSize = 21,
		Parent = header,
	})

	local function headerButton(text, x, callback)
		local item = button({
			Position = UDim2.new(1, x, 0, 8),
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 1,
			Text = text,
			TextSize = 26,
			Parent = header,
		})
		window:_hover(item, { BackgroundTransparency = 1 }, { BackgroundTransparency = 0.6 })
		window:_connect(item.Activated, callback)
	end
	headerButton("−", -68, function()
		window:SetMinimized(not window._minimized)
	end)
	headerButton("×", -38, function()
		window:Destroy()
	end)

	local body = create("Frame", {
		Position = UDim2.fromOffset(0, HEADER_HEIGHT),
		Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT - HEADER_HEIGHT),
		BackgroundTransparency = 1,
		Parent = window.Root,
	})
	window.Body = body

	local sidebar = create("Frame", {
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.fromOffset(147, 429),
		BackgroundColor3 = "@Panel",
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Parent = body,
	}, { corner(8) })

	window.TabList = create("ScrollingFrame", {
		Position = UDim2.fromOffset(7, 12),
		Size = UDim2.fromOffset(133, 368),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = sidebar,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	label({
		Position = UDim2.fromOffset(6, 390),
		Size = UDim2.fromOffset(30, 31),
		Text = "🔎",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = sidebar,
	})

	window.Search = create("TextBox", {
		Position = UDim2.fromOffset(38, 390),
		Size = UDim2.fromOffset(96, 31),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		FontFace = "@Bold",
		TextSize = 15,
		TextColor3 = "@Text",
		PlaceholderColor3 = Color3.fromRGB(8, 14, 14),
		PlaceholderText = "Search. . .",
		Text = "",
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Parent = sidebar,
	}, { corner(8) })
	window:_connect(window.Search:GetPropertyChangedSignal("Text"), function()
		window._query = string.lower(window.Search.Text)
		window:_applySearch()
	end)

	window.Content = create("Frame", {
		Position = UDim2.fromOffset(164, 0),
		Size = UDim2.fromOffset(469, 429),
		BackgroundColor3 = "@Panel",
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = body,
	}, { corner(8) })

	-- Notificação única: uma nova substitui a anterior, nunca empilha.
	window.Toast = create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 320, 1, -20),
		Size = UDim2.fromOffset(290, 76),
		BackgroundColor3 = "@Base",
		BorderSizePixel = 0,
		Visible = false,
		Parent = window.Gui,
	}, { corner(8), create("UIStroke", { Color = "@Accent", Thickness = 1 }) })
	window.ToastTitle = label({
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 20),
		Parent = window.Toast,
	})
	window.ToastContent = label({
		Position = UDim2.fromOffset(12, 30),
		Size = UDim2.new(1, -24, 0, 38),
		FontFace = "@Regular",
		TextColor3 = "@SubText",
		TextSize = 14,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = window.Toast,
	})

	-- Arrastar pela barra de título
	window:_connect(header.InputBegan, function(input)
		if not isPointer(input) then
			return
		end
		local start, origin = input.Position, window.Root.Position
		window._restingPosition = nil
		window:_startDrag(input, function(position)
			local delta = position - start
			window.Root.Position = UDim2.new(
				origin.X.Scale, origin.X.Offset + delta.X,
				origin.Y.Scale, origin.Y.Offset + delta.Y
			)
		end)
	end)

	window:_connect(UserInputService.InputChanged, function(input)
		local drag = window._drag
		if not drag then
			return
		end
		local mouse = drag.input.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		if mouse or input == drag.input then
			drag.move(input.Position)
		end
	end)
	window:_connect(UserInputService.InputEnded, function(input)
		local drag = window._drag
		if drag and (input == drag.input or (isPointer(input) and input.UserInputType == drag.input.UserInputType)) then
			window._drag = nil
		end
	end)
	window:_connect(UserInputService.WindowFocusReleased, function()
		window._drag = nil
	end)

	window:_connect(UserInputService.InputBegan, function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		local listening = window._listening
		if listening then
			window._listening = nil
			listening(input.KeyCode)
			return
		end
		if processed then
			return
		end
		if input.KeyCode == window.ToggleKey then
			window:Toggle()
			return
		end
		for _, element in window._keybinds do
			if element.Value == input.KeyCode and element.OnPress then
				task.spawn(element.OnPress, element.Value)
			end
		end
	end)

	local camera = workspace.CurrentCamera
	if camera then
		window:_connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
			window:_fit()
		end)
	end
	tween(window.Scale, 0.45, { Scale = window:_targetScale() }, Enum.EasingStyle.Back)

	-- Settings e Config são obrigatórias em toda janela.
	window:CreateSettingsTab()
	window:CreateConfigTab()

	return window
end

function CoyameUI:_connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(self._connections, connection)
	return connection
end

function CoyameUI:_tween(instance, duration, goal)
	local resolved = {}
	for property, value in goal do
		if THEMED[property] then
			local themed = type(value) == "string"
			local themeKey = themed and string.sub(value, 2) or nil
			instance:SetAttribute("Theme_" .. property, themeKey)
			resolved[property] = themed and resolve(themeKey) or value
		else
			resolved[property] = value
		end
	end
	return tween(instance, duration / self.AnimationSpeed, resolved)
end

function CoyameUI:_hover(instance, normal, over)
	self:_connect(instance.MouseEnter, function()
		self:_tween(instance, 0.2, over)
	end)
	self:_connect(instance.MouseLeave, function()
		self:_tween(instance, 0.25, normal)
	end)
end

function CoyameUI:_startDrag(input, move)
	self._drag = { input = input, move = move }
end

function CoyameUI:_targetScale()
	local camera = workspace.CurrentCamera
	if not camera then
		return 1
	end
	local size = camera.ViewportSize
	if size.X <= 0 or size.Y <= 0 then
		return 1
	end
	return math.min(1, (size.X - 20) / WINDOW_WIDTH, (size.Y - 20) / WINDOW_HEIGHT)
end

function CoyameUI:_fit()
	if self._visible then
		self.Scale.Scale = self:_targetScale()
	end
end

function CoyameUI:SetMinimized(minimized)
	if self._destroyed or minimized == self._minimized then
		return
	end
	self._minimized = minimized
	local height = minimized and 46 or WINDOW_HEIGHT
	local shift = (WINDOW_HEIGHT - 46) / 2 * self:_targetScale() * (minimized and -1 or 1)
	local position = self._restingPosition or self.Root.Position
	self._restingPosition = position + UDim2.fromOffset(0, shift)
	self:_tween(self.Root, 0.35, {
		Size = UDim2.fromOffset(WINDOW_WIDTH, height),
		Position = self._restingPosition,
	})
end

function CoyameUI:SetVisible(visible)
	if self._destroyed or visible == self._visible then
		return
	end
	self._visible = visible
	self._drag = nil
	if visible then
		self.Root.Visible = true
		self:_tween(self.Scale, 0.3, { Scale = self:_targetScale() })
	else
		local animation = self:_tween(self.Scale, 0.2, { Scale = 0 })
		animation.Completed:Once(function()
			if not self._visible and not self._destroyed then
				self.Root.Visible = false
			end
		end)
	end
end

function CoyameUI:Toggle()
	self:SetVisible(not self._visible)
end

function CoyameUI:Destroy()
	if self._destroyed then
		return
	end
	if self._autoSave then
		self:SaveConfig(self._profile)
	end
	self._destroyed = true
	self._drag, self._listening = nil, nil
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self.Toast.Visible = false
	tween(self.Scale, 0.2, { Scale = 0 })
	task.delay(0.22, function()
		self.Gui:Destroy()
	end)
end

function CoyameUI:Notify(options)
	if self._destroyed then
		return
	end
	self._notifyToken += 1
	local token = self._notifyToken
	self.ToastTitle.Text = options.Title or "CoyameUI"
	self.ToastContent.Text = options.Content or ""
	self.Toast.Visible = true
	self.Toast.Position = UDim2.new(1, 320, 1, -20)
	self:_tween(self.Toast, 0.4, { Position = UDim2.new(1, -20, 1, -20) })
	task.delay(options.Duration or 3, function()
		if token ~= self._notifyToken or self._destroyed then
			return
		end
		local animation = self:_tween(self.Toast, 0.3, { Position = UDim2.new(1, 320, 1, -20) })
		animation.Completed:Once(function()
			if token == self._notifyToken then
				self.Toast.Visible = false
			end
		end)
	end)
end

----------------------------------------------------------------------
-- Abas
----------------------------------------------------------------------

local Tab = {}
Tab.__index = Tab

function CoyameUI:CreateTab(name)
	local tab = setmetatable({ Window = self, Name = name, _items = {} }, Tab)

	tab.Button = button({
		Size = UDim2.new(1, 0, 0, 31),
		Text = name,
		LayoutOrder = #self.Tabs + 1,
		Parent = self.TabList,
	})
	tab.Page = create("ScrollingFrame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = "@AccentHover",
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = self.Content,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingRight = UDim.new(0, 7) }),
	})

	self:_connect(tab.Button.MouseEnter, function()
		self:_tween(tab.Button, 0.2, { BackgroundColor3 = "@AccentHover" })
	end)
	self:_connect(tab.Button.MouseLeave, function()
		self:_tween(tab.Button, 0.25, { BackgroundColor3 = "@Accent" })
	end)
	self:_connect(tab.Button.Activated, function()
		self:SelectTab(tab)
	end)

	table.insert(self.Tabs, tab)
	-- Como na imagem, a janela abre com o conteúdo vazio até uma aba ser escolhida.
	return tab
end

function CoyameUI:SelectTab(tab)
	if self.Selected == tab then
		return
	end
	self.Selected = tab
	for _, other in self.Tabs do
		other.Page.Visible = other == tab
	end
	tab.Page.Position = UDim2.fromOffset(34, 8)
	self:_tween(tab.Page, 0.35, { Position = UDim2.fromOffset(8, 8) })
	self:_applySearch()
end

function CoyameUI:_applySearch()
	local tab = self.Selected
	if not tab then
		return
	end
	local query = self._query
	local section, sectionMatches = nil, false
	local shownInSection = {}
	for _, item in tab._items do
		if item.IsSection then
			section = item
			sectionMatches = string.find(string.lower(item.Name), query, 1, true) ~= nil
		else
			local matches = query == "" or sectionMatches
				or string.find(string.lower(item.Name), query, 1, true) ~= nil
			item.Frame.Visible = item.UserVisible and matches
			if section and item.Frame.Visible then
				shownInSection[section] = true
			end
		end
	end
	for _, item in tab._items do
		if item.IsSection then
			item.Frame.Visible = item.UserVisible and (query == "" or shownInSection[item] == true)
		end
	end
end

----------------------------------------------------------------------
-- Elementos
----------------------------------------------------------------------

local Element = {}
Element.__index = Element

function Element:Get()
	return self.Value
end

function Element:SetVisible(visible)
	self.UserVisible = visible
	self.Frame.Visible = visible
	self.Window:_applySearch()
end

function Element:Destroy()
	self.Frame:Destroy()
	local bound = table.find(self.Window._keybinds, self)
	if bound then
		table.remove(self.Window._keybinds, bound)
	end
	local index = table.find(self.Tab._items, self)
	if index then
		table.remove(self.Tab._items, index)
	end
	if self.Flag and self.Window.Flags[self.Flag] == self then
		self.Window.Flags[self.Flag] = nil
	end
end

function Tab:_element(kind, options, height)
	local window = self.Window
	local element = setmetatable({
		Type = kind,
		Name = options.Name or kind,
		Tab = self,
		Window = window,
		UserVisible = true,
		Callback = options.Callback,
		Flag = options.Flag,
	}, Element)
	element.Frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = #self._items + 1,
		Parent = self.Page,
	}, { corner(8) })
	table.insert(self._items, element)
	if element.Flag then
		assert(window.Flags[element.Flag] == nil, "CoyameUI: Flag repetida: " .. element.Flag)
		window.Flags[element.Flag] = element
	end
	return element
end

local function title(element, rightSpace)
	return label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -(rightSpace + 20), 0, 36),
		Text = element.Name,
		Parent = element.Frame,
	})
end

local function fire(element, silent)
	if not silent and element.Flag then
		element.Window:_markDirty()
	end
	if not silent and element.Callback then
		task.spawn(element.Callback, element.Value)
	end
end

function Tab:AddSection(name)
	local element = self:_element("Section", { Name = name }, 24)
	element.IsSection = true
	element.Frame.BackgroundTransparency = 1
	label({
		Position = UDim2.fromOffset(4, 0),
		Size = UDim2.new(1, -8, 1, 0),
		Text = name,
		TextColor3 = "@SubText",
		Parent = element.Frame,
	})
	self.Window:_applySearch()
	return element
end

function Tab:AddLabel(text)
	local element = self:_element("Label", { Name = text }, 36)
	local textLabel = title(element, 0)
	function element:Set(value)
		self.Name = value
		textLabel.Text = value
		self.Window:_applySearch()
	end
	self.Window:_applySearch()
	return element
end

function Tab:AddParagraph(options)
	local element = self:_element("Paragraph", options, 36)
	element.Frame.AutomaticSize = Enum.AutomaticSize.Y
	element.Frame.Size = UDim2.new(1, 0, 0, 0)
	title(element, 0)
	local content = label({
		Position = UDim2.fromOffset(12, 32),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = "@Regular",
		TextColor3 = "@SubText",
		TextSize = 14,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.None,
		Text = options.Content or "",
		Parent = element.Frame,
	})
	create("UIPadding", { PaddingBottom = UDim.new(0, 10), Parent = element.Frame })
	function element:Set(value)
		content.Text = value
	end
	self.Window:_applySearch()
	return element
end

function Tab:AddDivider()
	local element = self:_element("Divider", { Name = "" }, 1)
	element.Frame.BackgroundColor3 = Theme.SubText
	element.Frame.BackgroundTransparency = 0.7
	self.Window:_applySearch()
	return element
end

function Tab:AddButton(options)
	local window = self.Window
	local element = self:_element("Button", options, 36)
	local hit = button({
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = element.Frame,
	})
	title(element, 0)
	window:_hover(element.Frame, { BackgroundColor3 = Theme.Element }, { BackgroundColor3 = Theme.ElementHover })
	window:_connect(hit.Activated, function()
		element.Frame.BackgroundColor3 = Theme.Accent
		window:_tween(element.Frame, 0.4, { BackgroundColor3 = Theme.Element })
		if element.Callback then
			task.spawn(element.Callback)
		end
	end)
	window:_applySearch()
	return element
end

function Tab:AddToggle(options)
	local window = self.Window
	local element = self:_element("Toggle", options, 36)
	title(element, 50)
	local track = button({
		Position = UDim2.new(1, -52, 0, 8),
		Size = UDim2.fromOffset(40, 20),
		BackgroundColor3 = Theme.Field,
		Parent = element.Frame,
	}, 10)
	local knob = create("Frame", {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = "@Text",
		BorderSizePixel = 0,
		Parent = track,
	}, { corner(8) })

	function element:Set(value, silent)
		self.Value = value == true
		window:_tween(knob, 0.25, { Position = UDim2.fromOffset(self.Value and 22 or 2, 2) })
		window:_tween(track, 0.25, { BackgroundColor3 = self.Value and "@AccentHover" or Theme.Field })
		fire(self, silent)
	end
	window:_connect(track.Activated, function()
		element:Set(not element.Value)
	end)
	element:Set(options.Default, true)
	window:_applySearch()
	return element
end

function Tab:AddSlider(options)
	local window = self.Window
	local minimum, maximum = options.Min or 0, options.Max or 100
	local increment = options.Increment or 1
	assert(maximum > minimum and increment > 0, "CoyameUI: Slider exige Max > Min e Increment > 0")
	local element = self:_element("Slider", options, 52)
	title(element, 70)
	local valueLabel = label({
		Position = UDim2.new(1, -82, 0, 0),
		Size = UDim2.fromOffset(70, 36),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = "@SubText",
		Parent = element.Frame,
	})
	local bar = button({
		Position = UDim2.fromOffset(12, 36),
		Size = UDim2.new(1, -24, 0, 8),
		BackgroundColor3 = Theme.Field,
		Parent = element.Frame,
	}, 4)
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = "@AccentHover",
		BorderSizePixel = 0,
		Parent = bar,
	}, { corner(4) })

	function element:Set(value, silent)
		if not isFiniteNumber(value) then
			return
		end
		local snapped = snap(value, minimum, maximum, increment)
		local changed = snapped ~= self.Value
		self.Value = snapped
		valueLabel.Text = tostring(snapped) .. (options.Suffix or "")
		window:_tween(fill, 0.12, { Size = UDim2.fromScale((snapped - minimum) / (maximum - minimum), 1) })
		if changed then
			fire(self, silent)
		end
	end
	window:_connect(bar.InputBegan, function(input)
		if not isPointer(input) then
			return
		end
		local function move(position)
			local width = bar.AbsoluteSize.X
			if width > 0 then
				local alpha = math.clamp((position.X - bar.AbsolutePosition.X) / width, 0, 1)
				element:Set(minimum + alpha * (maximum - minimum))
			end
		end
		window:_startDrag(input, move)
		move(input.Position)
	end)
	element:Set(options.Default or minimum, true)
	window:_applySearch()
	return element
end

function Tab:AddInput(options)
	local window = self.Window
	local element = self:_element("Input", options, 36)
	title(element, 160)
	local box = create("TextBox", {
		Position = UDim2.new(1, -162, 0, 5),
		Size = UDim2.fromOffset(150, 26),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		FontFace = "@Regular",
		TextSize = 14,
		TextColor3 = "@Text",
		PlaceholderText = options.Placeholder or "",
		Text = "",
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Parent = element.Frame,
	}, { corner(6) })

	function element:Set(value, silent)
		self.Value = tostring(value)
		box.Text = self.Value
		fire(self, silent)
	end
	window:_connect(box.FocusLost, function()
		element:Set(box.Text)
	end)
	element:Set(options.Default or "", true)
	window:_applySearch()
	return element
end

function Tab:AddDropdown(options)
	local window = self.Window
	local multi = options.Multi == true
	local element = self:_element("Dropdown", options, 36)
	element.Multi = multi
	title(element, 180)
	local head = button({
		Position = UDim2.new(1, -182, 0, 5),
		Size = UDim2.fromOffset(170, 26),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = element.Frame,
	}, 6)
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 40),
		Size = UDim2.new(1, -24, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = element.Frame,
	}, { create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })

	local values, rows, open = {}, {}, false

	local function selected(value)
		if multi then
			return table.find(element.Value, value) ~= nil
		end
		return element.Value == value
	end
	local function refresh()
		local text
		if multi then
			text = table.concat(element.Value, ", ")
		else
			text = element.Value or ""
		end
		head.Text = (text == "" and "Selecionar" or text) .. (open and "  ▲" or "  ▼")
		for value, row in rows do
			window:_tween(row, 0.2, { BackgroundColor3 = selected(value) and "@AccentHover" or Theme.Field })
		end
	end
	local function setOpen(state)
		open = state
		local listHeight = math.min(#values * 30, 150)
		list.Size = UDim2.new(1, -24, 0, listHeight)
		window:_tween(element.Frame, 0.3, { Size = UDim2.new(1, 0, 0, open and listHeight + 46 or 36) })
		refresh()
	end

	-- Só aceita valores que existem na lista.
	function element:Set(value, silent)
		if multi then
			local result = {}
			if type(value) == "table" then
				for _, option in values do
					if table.find(value, option) then
						table.insert(result, option)
					end
				end
			end
			self.Value = result
		else
			self.Value = table.find(values, value) and value or nil
		end
		refresh()
		fire(self, silent)
	end

	local rowConnections = {}
	function element:SetOptions(newValues)
		for _, connection in rowConnections do
			connection:Disconnect()
		end
		table.clear(rowConnections)
		for _, row in rows do
			row:Destroy()
		end
		rows, values = {}, table.clone(newValues)
		for index, value in values do
			local row = button({
				Size = UDim2.new(1, -6, 0, 26),
				BackgroundColor3 = Theme.Field,
				BackgroundTransparency = 0.25,
				Text = value,
				TextSize = 14,
				LayoutOrder = index,
				Parent = list,
			}, 6)
			rows[value] = row
			table.insert(rowConnections, window:_connect(row.Activated, function()
				if multi then
					local result = table.clone(element.Value)
					local at = table.find(result, value)
					if at then
						table.remove(result, at)
					else
						table.insert(result, value)
					end
					element:Set(result)
				else
					element:Set(value)
					setOpen(false)
				end
			end))
		end
		self:Set(self.Value, true)
		setOpen(open)
	end

	window:_connect(head.Activated, function()
		setOpen(not open)
	end)
	element.Value = multi and {} or nil
	element:SetOptions(options.Options or {})
	element:Set(options.Default, true)
	window:_applySearch()
	return element
end

function Tab:AddCopyField(options)
	local window = self.Window
	local element = self:_element("CopyField", options, 36)
	title(element, 300)
	local box = create("TextBox", {
		Position = UDim2.new(0, 110, 0, 5),
		Size = UDim2.new(1, -196, 0, 26),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		FontFace = "@Regular",
		TextSize = 12,
		TextColor3 = "@Text",
		Text = "",
		TextEditable = false,
		ClearTextOnFocus = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = element.Frame,
	}, { corner(6) })
	local copy = button({
		Position = UDim2.new(1, -78, 0, 5),
		Size = UDim2.fromOffset(68, 26),
		Text = "Copiar",
		TextSize = 13,
		Parent = element.Frame,
	}, 6)

	function element:Set(value)
		self.Value = tostring(value)
		box.Text = self.Value
	end
	window:_connect(copy.Activated, function()
		if type(setclipboard) == "function" and pcall(setclipboard, element.Value) then
			window:Notify({ Title = element.Name, Content = "Copiado." })
		else
			box:CaptureFocus()
			box.SelectionStart = 1
			box.CursorPosition = #box.Text + 1
			window:Notify({ Title = element.Name, Content = "Texto selecionado: aperte Ctrl+C." })
		end
	end)
	element:Set(options.Value or "")
	window:_applySearch()
	return element
end

function Tab:AddKeybind(options)
	local window = self.Window
	local element = self:_element("Keybind", options, 36)
	element.OnPress = options.Callback
	element.Callback = options.Changed
	title(element, 110)
	table.insert(window._keybinds, element)
	local key = button({
		Position = UDim2.new(1, -112, 0, 5),
		Size = UDim2.fromOffset(100, 26),
		TextSize = 14,
		Parent = element.Frame,
	}, 6)

	function element:Set(value, silent)
		self.Value = value
		key.Text = value and value.Name or "Nenhuma"
		fire(self, silent)
	end
	window:_connect(key.Activated, function()
		key.Text = "..."
		window._listening = function(code)
			if code == Enum.KeyCode.Escape then
				element:Set(element.Value, true)
			elseif code == Enum.KeyCode.Backspace then
				element:Set(nil)
			else
				element:Set(code)
			end
		end
	end)
	element:Set(options.Default, true)
	window:_applySearch()
	return element
end

function Tab:AddColorPicker(options)
	local window = self.Window
	local element = self:_element("ColorPicker", options, 36)
	title(element, 50)
	local preview = button({
		Position = UDim2.new(1, -52, 0, 8),
		Size = UDim2.fromOffset(40, 20),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = element.Frame,
	}, 6)
	local square = button({
		Position = UDim2.fromOffset(12, 42),
		Size = UDim2.new(1, -24, 0, 100),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = element.Frame,
	}, 6)
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = square,
	}, { corner(6), create("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Parent = square,
	}, { corner(6), create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	local cursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = square,
	}, { corner(5), create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })

	local keypoints = {}
	for index = 0, 6 do
		table.insert(keypoints, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV((index % 6) / 6, 1, 1)))
	end
	local hueBar = button({
		Position = UDim2.fromOffset(12, 150),
		Size = UDim2.new(1, -24, 0, 12),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = element.Frame,
	}, 6)
	create("UIGradient", { Color = ColorSequence.new(keypoints), Parent = hueBar })
	local hueCursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(4, 16),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = hueBar,
	}, { corner(2) })

	local hue, saturation, brightness, open = 0, 0, 1, false

	local function apply(silent)
		element.Value = Color3.fromHSV(hue, saturation, brightness)
		preview.BackgroundColor3 = element.Value
		square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		cursor.Position = UDim2.fromScale(saturation, 1 - brightness)
		hueCursor.Position = UDim2.fromScale(hue, 0.5)
		fire(element, silent)
	end
	function element:Set(color, silent)
		hue, saturation, brightness = color:ToHSV()
		apply(silent)
	end
	local function track(target, update)
		window:_connect(target.InputBegan, function(input)
			if not isPointer(input) then
				return
			end
			local function move(position)
				local size = target.AbsoluteSize
				if size.X > 0 and size.Y > 0 then
					update(
						math.clamp((position.X - target.AbsolutePosition.X) / size.X, 0, 1),
						math.clamp((position.Y - target.AbsolutePosition.Y) / size.Y, 0, 1)
					)
					apply(false)
				end
			end
			window:_startDrag(input, move)
			move(input.Position)
		end)
	end
	track(square, function(x, y)
		saturation, brightness = x, 1 - y
	end)
	track(hueBar, function(x)
		hue = x
	end)
	window:_connect(preview.Activated, function()
		open = not open
		window:_tween(element.Frame, 0.3, { Size = UDim2.new(1, 0, 0, open and 174 or 36) })
	end)
	element:Set(options.Default or Color3.new(1, 1, 1), true)
	window:_applySearch()
	return element
end

----------------------------------------------------------------------
-- Configurações salvas
----------------------------------------------------------------------

function CoyameUI:ExportConfig()
	local data = {}
	for flag, element in self.Flags do
		local value = element.Value
		if element.Type == "ColorPicker" then
			value = { value.R, value.G, value.B }
		elseif element.Type == "Keybind" then
			value = value and value.Name or false
		elseif value == nil then
			value = false
		end
		data[flag] = value
	end
	return HttpService:JSONEncode(data)
end

function CoyameUI:ImportConfig(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then
		return false, "JSON inválido"
	end
	for flag, value in data do
		local element = self.Flags[flag]
		if not element then
			continue
		end
		local kind = element.Type
		if kind == "Toggle" and type(value) == "boolean" then
			element:Set(value)
		elseif kind == "Slider" and isFiniteNumber(value) then
			element:Set(value)
		elseif kind == "Input" and type(value) == "string" then
			element:Set(value)
		elseif kind == "Dropdown" then
			element:Set(value)
		elseif kind == "ColorPicker" and type(value) == "table"
			and isFiniteNumber(value[1]) and isFiniteNumber(value[2]) and isFiniteNumber(value[3]) then
			element:Set(Color3.new(
				math.clamp(value[1], 0, 1), math.clamp(value[2], 0, 1), math.clamp(value[3], 0, 1)
			))
		elseif kind == "Keybind" then
			if value == false then
				element:Set(nil)
			elseif type(value) == "string" then
				local found, code = pcall(function()
					return Enum.KeyCode[value]
				end)
				if found and code then
					element:Set(code)
				end
			end
		end
	end
	return true
end

-- Storage: { Save(nome, texto) -> ok, erro; Load(nome) -> texto ou nil; List() -> nomes (opcional) }
function CoyameUI:_read(name)
	if not self._storage then
		return self._memory[name]
	end
	local ran, result = pcall(self._storage.Load, name)
	return ran and result or nil
end

function CoyameUI:_write(name, content)
	if not self._storage then
		self._memory[name] = content
		return true
	end
	local ran, ok, message = pcall(self._storage.Save, name, content)
	if not ran then
		return false, tostring(ok)
	end
	return ok == true, message
end

function CoyameUI:ListConfigs()
	local found = {}
	if not self._storage then
		for name in self._memory do
			table.insert(found, name)
		end
	elseif self._storage.List then
		local ran, names = pcall(self._storage.List)
		found = ran and names or {}
	end
	local result = {}
	for _, name in found do
		if normalizeName(name) == name then
			table.insert(result, name)
		end
	end
	table.sort(result)
	return result
end

function CoyameUI:_setProfile(file)
	self._profile = file
	if self._nameInput then
		self._nameInput:Set(file, true)
	end
	if self._autoSave then
		self:_saveState()
	end
end

function CoyameUI:SaveConfig(name)
	local file = normalizeName(name)
	if not file then
		return false, "Nome inválido: use só .txt ou .lua"
	end
	local ok, message = self:_write(file, self:ExportConfig())
	if ok then
		self:_setProfile(file)
	end
	return ok, message
end

function CoyameUI:CreateConfig(name)
	local file = normalizeName(name)
	if not file then
		return false, "Nome inválido: use só .txt ou .lua"
	end
	if self:_read(file) ~= nil then
		return false, "Esse arquivo já existe"
	end
	return self:SaveConfig(file)
end

-- O conteúdo é sempre JSON, inclusive em .lua; nada do arquivo é executado.
function CoyameUI:LoadConfig(name)
	local file = normalizeName(name)
	local content = file and self:_read(file)
	if type(content) ~= "string" then
		return false, "Config não encontrada"
	end
	self._loading = true
	local ran, ok, message = pcall(self.ImportConfig, self, content)
	self._loading = false
	if not ran then
		return false, tostring(ok)
	end
	if ok then
		self:_setProfile(file)
	end
	return ok, message
end

function CoyameUI:_saveState()
	self:_write(STATE_FILE, HttpService:JSONEncode({ auto = self._autoSave, profile = self._profile }))
end

function CoyameUI:_markDirty()
	if not self._autoSave or self._loading or self._destroyed then
		return
	end
	self._saveToken += 1
	local token = self._saveToken
	task.delay(1, function()
		if token == self._saveToken and self._autoSave and not self._destroyed then
			local ok, message = self:SaveConfig(self._profile)
			if not ok then
				self:Notify({ Title = "Auto Save", Content = message or "Falhou ao salvar" })
			end
		end
	end)
end

-- Chame depois de criar todos os seus elementos.
function CoyameUI:LoadAutoConfig()
	local content = self:_read(STATE_FILE)
	if type(content) ~= "string" then
		return false
	end
	local ran, state = pcall(HttpService.JSONDecode, HttpService, content)
	if not ran or type(state) ~= "table" or state.auto ~= true then
		return false
	end
	local ok, message = self:LoadConfig(state.profile)
	if ok then
		self._autoSaveToggle:Set(true, true)
		self._autoSave = true
	end
	return ok, message
end

----------------------------------------------------------------------
-- Abas obrigatórias
----------------------------------------------------------------------

function CoyameUI:_applyTheme()
	for _, instance in self.Gui:GetDescendants() do
		for attribute, key in instance:GetAttributes() do
			local property = string.match(attribute, "^Theme_(.+)$")
			if property then
				instance[property] = resolve(key)
			end
		end
	end
end

function CoyameUI:SetThemeColor(kind, color)
	local defaultKey = ({ Background = "Base", Button = "Accent", Text = "Text" })[kind]
	if not defaultKey then
		return
	end
	if color:ToHex() == DEFAULT_THEME[defaultKey]:ToHex() then
		local keys = ({
			Background = { "Base", "Panel" },
			Button = { "Accent", "AccentHover" },
			Text = { "Text", "SubText" },
		})[kind]
		for _, key in keys do
			Theme[key] = DEFAULT_THEME[key]
		end
	elseif kind == "Background" then
		Theme.Base, Theme.Panel = color, color
	elseif kind == "Button" then
		Theme.Accent = color
		Theme.AccentHover = color:Lerp(Color3.new(1, 1, 1), 0.15)
	elseif kind == "Text" then
		Theme.Text = color
		Theme.SubText = color:Lerp(Color3.new(0, 0, 0), 0.3)
	end
	self:_applyTheme()
end

function CoyameUI:SetFont(name)
	if FONTS[name] then
		fontName = name
		self:_applyTheme()
	end
end

function CoyameUI:SetBackground(id)
	local digits = string.match(tostring(id), "^%s*(%d+)%s*$")
		or string.match(tostring(id), "^%s*rbxassetid://(%d+)%s*$")
	if not digits then
		return false
	end
	self.Background.Image = "rbxassetid://" .. digits
	return true
end

function CoyameUI:CreateSettingsTab()
	if self._settingsTab then
		return self._settingsTab
	end
	local tab = self:CreateTab("Settings")
	self._settingsTab = tab

	tab:AddSection("Personalização")
	local background = tab:AddColorPicker({
		Name = "Cor do fundo",
		Flag = "coyame_color_background",
		Default = DEFAULT_THEME.Base,
		Callback = function(color)
			self:SetThemeColor("Background", color)
		end,
	})
	local buttons = tab:AddColorPicker({
		Name = "Cor dos botões",
		Flag = "coyame_color_button",
		Default = DEFAULT_THEME.Accent,
		Callback = function(color)
			self:SetThemeColor("Button", color)
		end,
	})
	local text = tab:AddColorPicker({
		Name = "Cor das letras",
		Flag = "coyame_color_text",
		Default = DEFAULT_THEME.Text,
		Callback = function(color)
			self:SetThemeColor("Text", color)
		end,
	})
	local font = tab:AddDropdown({
		Name = "Fonte das letras",
		Flag = "coyame_font",
		Options = FONT_NAMES,
		Default = "Josefin Sans",
		Callback = function(name)
			self:SetFont(name)
		end,
	})
	local image
	image = tab:AddInput({
		Name = "ID da imagem de fundo",
		Flag = "coyame_image",
		Default = string.match(self.Background.Image, "%d+") or "",
		Callback = function(value)
			if not self:SetBackground(value) then
				self:Notify({ Title = "Fundo", Content = "Digite só o número do ID." })
			end
		end,
	})
	local transparency = tab:AddSlider({
		Name = "Transparência da imagem",
		Flag = "coyame_background",
		Min = 0,
		Max = 100,
		Default = 0,
		Suffix = "%",
		Callback = function(value)
			self.Background.ImageTransparency = value / 100
		end,
	})
	local defaultImage = image:Get()
	tab:AddButton({
		Name = "Restaurar aparência",
		Callback = function()
			background:Set(DEFAULT_THEME.Base)
			buttons:Set(DEFAULT_THEME.Accent)
			text:Set(DEFAULT_THEME.Text)
			font:Set("Josefin Sans")
			image:Set(defaultImage)
			transparency:Set(0)
		end,
	})

	tab:AddSection("Interface")
	local menuKey
	menuKey = tab:AddKeybind({
		Name = "Mostrar/esconder menu",
		Flag = "coyame_menu_key",
		Default = self.ToggleKey,
		Changed = function(code)
			if code then
				self.ToggleKey = code
			else
				menuKey:Set(self.ToggleKey, true)
			end
		end,
	})
	tab:AddSlider({
		Name = "Velocidade das animações",
		Flag = "coyame_speed",
		Min = 0.5,
		Max = 2,
		Increment = 0.1,
		Default = 1,
		Suffix = "x",
		Callback = function(value)
			self.AnimationSpeed = value
		end,
	})
	return tab
end

function CoyameUI:CreateConfigTab()
	if self._configTab then
		return self._configTab
	end
	local tab = self:CreateTab("Config")
	self._configTab = tab
	local player = Players.LocalPlayer

	local function report(title, ok, message, success)
		self:Notify({ Title = title, Content = ok and success or (message or "Falhou") })
	end

	tab:AddSection("Informações")
	tab:AddCopyField({ Name = "Job ID", Value = game.JobId ~= "" and game.JobId or "(vazio no Studio)" })
	tab:AddCopyField({ Name = "Place ID", Value = game.PlaceId })
	tab:AddCopyField({ Name = "Game ID", Value = game.GameId })
	tab:AddLabel("Nickname: " .. player.DisplayName .. " (@" .. player.Name .. ")")
	tab:AddLabel("Versão da UI: " .. CoyameUI.Version)
	local fps = tab:AddLabel("FPS: ...")
	local frames, elapsed = 0, 0
	self:_connect(RunService.RenderStepped, function(delta)
		frames += 1
		elapsed += delta
		if elapsed >= 0.5 then
			fps:Set("FPS: " .. math.floor(frames / elapsed + 0.5))
			frames, elapsed = 0, 0
		end
	end)

	tab:AddSection("Configs")
	local name = tab:AddInput({ Name = "Nome do config", Default = "my_config.txt" })
	self._nameInput = name
	local list
	local function refresh()
		list:SetOptions(self:ListConfigs())
	end
	tab:AddButton({
		Name = "Criar config",
		Callback = function()
			local ok, message = self:CreateConfig(name:Get())
			refresh()
			report("Config", ok, message, "Criado: " .. self._profile)
		end,
	})
	tab:AddButton({
		Name = "Salvar config",
		Callback = function()
			local ok, message = self:SaveConfig(name:Get())
			refresh()
			report("Config", ok, message, self._storage and "Salvo: " .. self._profile or "Salvo só nesta sessão.")
		end,
	})
	list = tab:AddDropdown({
		Name = "Configs salvos",
		Options = self:ListConfigs(),
		Callback = function(selected)
			if selected then
				name:Set(selected, true)
			end
		end,
	})
	tab:AddButton({
		Name = "Carregar config",
		Callback = function()
			local ok, message = self:LoadConfig(name:Get())
			report("Config", ok, message, "Carregado: " .. self._profile)
		end,
	})
	self._autoSaveToggle = tab:AddToggle({
		Name = "Auto Save",
		Default = false,
		Callback = function(enabled)
			if enabled then
				local ok, message = self:SaveConfig(name:Get())
				if not ok then
					self._autoSaveToggle:Set(false, true)
					report("Auto Save", false, message)
					return
				end
				refresh()
			end
			self._autoSave = enabled
			self:_saveState()
		end,
	})

	tab:AddSection("Entrar em servidor")
	local place = tab:AddInput({ Name = "Place ID de destino", Default = tostring(game.PlaceId) })
	local job = tab:AddInput({ Name = "Job ID de destino", Placeholder = "Cole o Job ID" })
	self:_connect(TeleportService.TeleportInitFailed, function(who, _, message)
		if who == player then
			self:Notify({ Title = "Teleporte", Content = message })
		end
	end)
	tab:AddButton({
		Name = "Entrar pelo Job ID",
		Callback = function()
			local placeId = tonumber(place:Get())
			local jobId = string.match(job:Get(), "^%s*([%x%-]+)%s*$")
			if not placeId or placeId <= 0 or placeId % 1 ~= 0 then
				report("Teleporte", false, "Place ID inválido")
			elseif not jobId or #jobId ~= 36 then
				report("Teleporte", false, "Job ID inválido")
			else
				local ok, message = pcall(
					TeleportService.TeleportToPlaceInstance, TeleportService, placeId, jobId, player
				)
				report("Teleporte", ok, tostring(message), "Teleportando...")
			end
		end,
	})
	return tab
end

return CoyameUI