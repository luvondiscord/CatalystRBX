local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")

local genv = (getgenv and getgenv()) or _G
if type(genv.CatalystUI) == "table" and type(genv.CatalystUI.Destroy) == "function" then
	pcall(function()
		genv.CatalystUI:Destroy()
	end)
end

local PANEL_ALPHA = 0.2

local Library = {
	Version = "1.0.0",
	Options = {},
	Signals = {},
	Unloads = {},
	Themes = { "Dark", "Darker", "Light", "Aqua", "Amethyst", "Rose", "Emerald", "Ocean" },
	Theme = "Dark",
	UseAcrylic = true,
	Acrylic = true,
	Transparent = true,
	Unloaded = false,
	Window = nil,
	MinimizeKeybind = nil,
	Picking = false,
}

local function MakeTheme(accent, over)
	local t = {
		Accent = accent,
		Background = Color3.fromRGB(12, 12, 14),
		Sidebar = Color3.fromRGB(15, 15, 18),
		Surface = Color3.fromRGB(22, 22, 26),
		SurfaceHover = Color3.fromRGB(30, 30, 35),
		Stroke = Color3.fromRGB(42, 42, 49),
		Text = Color3.fromRGB(240, 240, 244),
		SubText = Color3.fromRGB(145, 145, 156),
		Track = Color3.fromRGB(38, 38, 45),
		Knob = Color3.fromRGB(235, 235, 240),
		OnAccent = Color3.new(1, 1, 1),
	}
	for k, v in pairs(over or {}) do
		t[k] = v
	end
	return t
end

local ThemeData = {
	Dark = MakeTheme(Color3.fromRGB(220, 38, 52)),
	Darker = MakeTheme(Color3.fromRGB(255, 64, 80), {
		Background = Color3.fromRGB(6, 6, 8),
		Sidebar = Color3.fromRGB(9, 9, 11),
		Surface = Color3.fromRGB(15, 15, 18),
		SurfaceHover = Color3.fromRGB(23, 23, 27),
		Stroke = Color3.fromRGB(31, 31, 37),
		Track = Color3.fromRGB(28, 28, 34),
	}),
	Light = MakeTheme(Color3.fromRGB(220, 38, 52), {
		Background = Color3.fromRGB(244, 244, 247),
		Sidebar = Color3.fromRGB(236, 236, 241),
		Surface = Color3.fromRGB(255, 255, 255),
		SurfaceHover = Color3.fromRGB(246, 246, 250),
		Stroke = Color3.fromRGB(216, 216, 224),
		Text = Color3.fromRGB(24, 24, 30),
		SubText = Color3.fromRGB(110, 110, 124),
		Track = Color3.fromRGB(214, 214, 222),
		Knob = Color3.new(1, 1, 1),
	}),
	Aqua = MakeTheme(Color3.fromRGB(56, 189, 248)),
	Amethyst = MakeTheme(Color3.fromRGB(168, 85, 247)),
	Rose = MakeTheme(Color3.fromRGB(251, 113, 133)),
	Emerald = MakeTheme(Color3.fromRGB(52, 211, 153)),
	Ocean = MakeTheme(Color3.fromRGB(59, 130, 246)),
}

Library.T = ThemeData.Dark

local Registry = setmetatable({}, { __mode = "k" })
local Surfaces = setmetatable({}, { __mode = "k" })

local function Tween(obj, time, props, style, dir)
	local t = TweenService:Create(
		obj,
		TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

local function Reg(obj, map)
	local entry = Registry[obj]
	if not entry then
		entry = {}
		Registry[obj] = entry
	end
	for prop, key in pairs(map) do
		entry[prop] = key
		obj[prop] = Library.T[key]
	end
end

local function Bind(obj, prop, key, time)
	local entry = Registry[obj]
	if not entry then
		entry = {}
		Registry[obj] = entry
	end
	entry[prop] = key
	Tween(obj, time or 0.2, { [prop] = Library.T[key] })
end

local ClassDefaults = {
	Frame = { BorderSizePixel = 0 },
	CanvasGroup = { BorderSizePixel = 0 },
	ScrollingFrame = { BorderSizePixel = 0, BackgroundTransparency = 1, ScrollBarThickness = 0 },
	TextLabel = { BorderSizePixel = 0, BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13 },
	TextButton = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Font = Enum.Font.Gotham,
		TextSize = 13,
	},
	TextBox = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		Font = Enum.Font.Gotham,
		TextSize = 13,
	},
	ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
	ImageButton = { BorderSizePixel = 0, BackgroundTransparency = 1, AutoButtonColor = false },
}

local function Create(class, props, children)
	local obj = Instance.new(class)
	local defaults = ClassDefaults[class]
	if defaults then
		for k, v in pairs(defaults) do
			obj[k] = v
		end
	end
	local parent, theme, surface
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		elseif k == "Theme" then
			theme = v
		elseif k == "Surface" then
			surface = v
		else
			obj[k] = v
		end
	end
	if theme then
		Reg(obj, theme)
	end
	if surface then
		Surfaces[obj] = surface
		obj.BackgroundTransparency = math.min(surface + (Library.Transparent and PANEL_ALPHA or 0), 1)
	end
	if children then
		for _, c in ipairs(children) do
			c.Parent = obj
		end
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

local function Corner(parent, r)
	return Create("UICorner", { Parent = parent, CornerRadius = UDim.new(0, r) })
end

local function Stroke(parent, key, transparency, thickness)
	return Create("UIStroke", {
		Parent = parent,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Theme = { Color = key or "Stroke" },
	})
end

local function Pad(parent, t, b, l, r)
	return Create("UIPadding", {
		Parent = parent,
		PaddingTop = UDim.new(0, t),
		PaddingBottom = UDim.new(0, b),
		PaddingLeft = UDim.new(0, l),
		PaddingRight = UDim.new(0, r),
	})
end

local function List(parent, padding, dir, ha, va)
	return Create("UIListLayout", {
		Parent = parent,
		Padding = UDim.new(0, padding or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = dir or Enum.FillDirection.Vertical,
		HorizontalAlignment = ha or Enum.HorizontalAlignment.Left,
		VerticalAlignment = va or Enum.VerticalAlignment.Top,
	})
end

local function Connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(Library.Signals, c)
	return c
end

local function Round(n, d)
	local m = 10 ^ (d or 0)
	return math.floor(n * m + 0.5) / m
end

local function Pointer(input)
	local inset = GuiService:GetGuiInset()
	return Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
end

local function Ratio(area, p)
	return math.clamp((p.X - area.AbsolutePosition.X) / math.max(area.AbsoluteSize.X, 1), 0, 1)
end

local function IsPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function DragArea(area, onUpdate, onEnd)
	local dragging = false
	local conns = {}
	conns[1] = area.InputBegan:Connect(function(input)
		if IsPress(input) then
			dragging = true
			onUpdate(Pointer(input), true)
		end
	end)
	conns[2] = UserInputService.InputChanged:Connect(function(input)
		if dragging and IsMove(input) then
			onUpdate(Pointer(input), false)
		end
	end)
	conns[3] = UserInputService.InputEnded:Connect(function(input)
		if dragging and IsPress(input) then
			dragging = false
			if onEnd then
				onEnd()
			end
		end
	end)
	return conns
end

local function Disconnect(conns)
	for _, c in ipairs(conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
end

local IconAssets
local function GetIcon(name)
	if type(name) ~= "string" or name == "" then
		return ""
	end
	if name:find("rbxasset") then
		return name
	end
	if not IconAssets then
		local ok, res = pcall(function()
			return loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/src/Icons.lua"))()
		end)
		IconAssets = (ok and type(res) == "table" and res.assets) or {}
	end
	return IconAssets["lucide-" .. name] or IconAssets[name] or ""
end

function Library:SafeCallback(fn, ...)
	if type(fn) ~= "function" then
		return
	end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[CatalystUI] " .. tostring(err))
	end
end

function Library:GetIcon(name)
	return GetIcon(name)
end

function Library:OnUnload(fn)
	table.insert(Library.Unloads, fn)
end

local function GetParent()
	if gethui then
		local ok, ui = pcall(gethui)
		if ok and typeof(ui) == "Instance" then
			return ui
		end
	end
	local ok = pcall(function()
		return CoreGui.Name
	end)
	if ok then
		return CoreGui
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local GUI = Create("ScreenGui", {
	Name = "CatalystUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
if syn and syn.protect_gui then
	pcall(syn.protect_gui, GUI)
end
do
	local parent = GetParent()
	local old = parent:FindFirstChild("CatalystUI")
	if old then
		old:Destroy()
	end
	GUI.Parent = parent
end
Library.GUI = GUI

local Overlay = Create("Frame", {
	Name = "Overlay",
	Parent = GUI,
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	ZIndex = 200,
})

local NotifyHolder = Create("Frame", {
	Name = "Notifications",
	Parent = GUI,
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -16),
	Size = UDim2.new(0, 320, 1, -32),
	BackgroundTransparency = 1,
	ZIndex = 300,
})
List(NotifyHolder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)

local ActivePopup

function Library:ClosePopup()
	if ActivePopup then
		ActivePopup()
	end
end

local function OpenPopup(anchor, width, height, onClose)
	Library:ClosePopup()
	local closed = false
	local blocker = Create("TextButton", { Parent = Overlay, Size = UDim2.fromScale(1, 1), ZIndex = 1, Active = true })
	local holder = Create("CanvasGroup", {
		Parent = Overlay,
		ZIndex = 2,
		Active = true,
		Size = UDim2.fromOffset(width, height),
		BackgroundColor3 = Library.T.Surface,
		GroupTransparency = 1,
	})
	Corner(holder, 10)
	Create("UIStroke", {
		Parent = holder,
		Color = Library.T.Stroke,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	local ap, as = anchor.AbsolutePosition, anchor.AbsoluteSize
	local screen = Overlay.AbsoluteSize
	local x = math.clamp(ap.X + as.X - width, 8, math.max(screen.X - width - 8, 8))
	local y = ap.Y + as.Y + 6
	if y + height > screen.Y - 8 then
		y = ap.Y - height - 6
	end
	y = math.max(y, 8)
	holder.Position = UDim2.fromOffset(x, y - 8)
	Tween(holder, 0.22, { Position = UDim2.fromOffset(x, y), GroupTransparency = 0 })
	local function close()
		if closed then
			return
		end
		closed = true
		if ActivePopup == close then
			ActivePopup = nil
		end
		Tween(holder, 0.15, { Position = UDim2.fromOffset(x, y - 6), GroupTransparency = 1 })
		blocker:Destroy()
		task.delay(0.17, function()
			holder:Destroy()
		end)
		if onClose then
			onClose()
		end
	end
	ActivePopup = close
	blocker.MouseButton1Click:Connect(close)
	blocker.MouseButton2Click:Connect(close)
	return holder, close
end

function Library:SetTheme(name)
	local data = ThemeData[name]
	if not data then
		return
	end
	Library.Theme = name
	Library.T = data
	for obj, map in pairs(Registry) do
		for prop, key in pairs(map) do
			pcall(function()
				Tween(obj, 0.3, { [prop] = data[key] })
			end)
		end
	end
end

function Library:ToggleAcrylic(state)
	Library.Acrylic = state and true or false
	if Library.Window and Library.Window.UpdateGlass then
		Library.Window:UpdateGlass()
	end
end

function Library:ToggleTransparency(state)
	Library.Transparent = state and true or false
	for obj, base in pairs(Surfaces) do
		pcall(function()
			Tween(obj, 0.25, { BackgroundTransparency = math.min(base + (Library.Transparent and PANEL_ALPHA or 0), 1) })
		end)
	end
end

function Library:Notify(config)
	config = config or {}
	local duration = config.Duration
	if duration == nil then
		duration = 6
	end
	local wrapper = Create("Frame", {
		Parent = NotifyHolder,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	local card = Create("CanvasGroup", {
		Parent = wrapper,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 340, 0, 0),
		GroupTransparency = 1,
		Theme = { BackgroundColor3 = "Surface" },
	})
	Corner(card, 10)
	Stroke(card, "Stroke", 0.2)
	local body = Create("Frame", {
		Parent = card,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	Pad(body, 12, 14, 18, 14)
	List(body, 4)
	Create("TextLabel", {
		Parent = body,
		LayoutOrder = 1,
		Size = UDim2.new(1, -24, 0, 18),
		Text = tostring(config.Title or "Notification"),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Theme = { TextColor3 = "Text" },
	})
	if config.Content and config.Content ~= "" then
		Create("TextLabel", {
			Parent = body,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(config.Content),
			TextSize = 13,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Theme = { TextColor3 = "SubText" },
		})
	end
	if config.SubContent and config.SubContent ~= "" then
		Create("TextLabel", {
			Parent = body,
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(config.SubContent),
			TextSize = 12,
			TextWrapped = true,
			TextTransparency = 0.25,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Theme = { TextColor3 = "SubText" },
		})
	end
	local accentBar = Create("Frame", {
		Parent = card,
		Size = UDim2.new(0, 3, 1, 0),
		Theme = { BackgroundColor3 = "Accent" },
	})
	local progress
	if duration and duration > 0 then
		progress = Create("Frame", {
			Parent = card,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundTransparency = 0.45,
			Theme = { BackgroundColor3 = "Accent" },
		})
	end
	local closeBtn = Create("TextButton", {
		Parent = card,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(22, 22),
		Text = "×",
		Font = Enum.Font.GothamMedium,
		TextSize = 18,
		Theme = { TextColor3 = "SubText" },
	})
	local closed = false
	local Notification = {}
	function Notification:Close()
		if closed then
			return
		end
		closed = true
		Tween(card, 0.3, { Position = UDim2.new(0, 340, 0, 0), GroupTransparency = 1 })
		task.delay(0.3, function()
			if not wrapper.Parent then
				return
			end
			local h = wrapper.AbsoluteSize.Y
			wrapper.AutomaticSize = Enum.AutomaticSize.None
			wrapper.Size = UDim2.new(1, 0, 0, h)
			Tween(wrapper, 0.25, { Size = UDim2.new(1, 0, 0, 0) })
			task.delay(0.27, function()
				wrapper:Destroy()
			end)
		end)
	end
	closeBtn.MouseEnter:Connect(function()
		Tween(closeBtn, 0.15, { TextColor3 = Library.T.Text })
	end)
	closeBtn.MouseLeave:Connect(function()
		Tween(closeBtn, 0.15, { TextColor3 = Library.T.SubText })
	end)
	closeBtn.MouseButton1Click:Connect(function()
		Notification:Close()
	end)
	Tween(card, 0.5, { Position = UDim2.new(0, 0, 0, 0), GroupTransparency = 0 })
	if progress then
		Tween(progress, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
		task.delay(duration, function()
			Notification:Close()
		end)
	end
	return Notification
end
local Elements = {}
Elements.__index = Elements

local FULL = UDim2.fromScale(1, 1)

local function Cover(parent, z)
	return Create("TextButton", {
		Parent = parent,
		Position = UDim2.new(0, -14, 0, -12),
		Size = UDim2.new(1, 28, 1, 24),
		ZIndex = z or 2,
	})
end

local function Chevron(parent, key)
	local holder = Create("Frame", {
		Parent = parent,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
	})
	for _, rot in ipairs({ 45, -45 }) do
		local line = Create("Frame", {
			Parent = holder,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, rot == 45 and -2 or 2, 0.5, 0),
			Size = UDim2.fromOffset(7, 2),
			Rotation = rot,
			Theme = { BackgroundColor3 = key or "SubText" },
		})
		Corner(line, 1)
	end
	return holder
end

local function CreateBase(container, title, desc, rightWidth, rightTop, noHover)
	rightWidth = rightWidth or 0
	local B = {}
	local frame = Create("Frame", {
		Name = "Element",
		Parent = container,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Surface = 0,
		Theme = { BackgroundColor3 = "Surface" },
	})
	Corner(frame, 8)
	local stroke = Stroke(frame, "Stroke", 0.25)
	Create("UISizeConstraint", { Parent = frame, MinSize = Vector2.new(0, 46) })
	Pad(frame, 12, 12, 14, 14)
	local column = Create("Frame", {
		Parent = frame,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	Create("UISizeConstraint", { Parent = column, MinSize = Vector2.new(0, 22) })
	List(column, 10)
	local main = Create("Frame", {
		Parent = column,
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	Create("UISizeConstraint", { Parent = main, MinSize = Vector2.new(0, 22) })
	local info = Create("Frame", {
		Parent = main,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, rightWidth > 0 and -(rightWidth + 12) or 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	List(info, 3)
	local titleLabel = Create("TextLabel", {
		Parent = info,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(title or ""),
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Theme = { TextColor3 = "Text" },
	})
	local hasDesc = desc ~= nil and desc ~= ""
	local descLabel = Create("TextLabel", {
		Parent = info,
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(desc or ""),
		TextSize = 12,
		TextWrapped = true,
		Visible = hasDesc,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Theme = { TextColor3 = "SubText" },
	})
	local right
	if rightWidth > 0 then
		right = Create("Frame", {
			Parent = main,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, rightTop and 0 or 0.5),
			Position = UDim2.new(1, 0, rightTop and 0 or 0.5, 0),
			Size = UDim2.fromOffset(rightWidth, 26),
		})
	end
	local block = Create("TextButton", {
		Parent = frame,
		Position = UDim2.new(0, -14, 0, -12),
		Size = UDim2.new(1, 28, 1, 24),
		ZIndex = 50,
		Visible = false,
		Active = true,
		BackgroundTransparency = 0.45,
		Theme = { BackgroundColor3 = "Background" },
	})
	Corner(block, 8)
	if not noHover then
		Connect(frame.MouseEnter, function()
			Tween(frame, 0.15, { BackgroundColor3 = Library.T.SurfaceHover })
		end)
		Connect(frame.MouseLeave, function()
			Tween(frame, 0.25, { BackgroundColor3 = Library.T.Surface })
		end)
	end
	B.Frame = frame
	B.Column = column
	B.Main = main
	B.Right = right
	B.Stroke = stroke
	B.TitleLabel = titleLabel
	B.DescLabel = descLabel
	function B:SetTitle(t)
		titleLabel.Text = tostring(t or "")
	end
	function B:SetDesc(t)
		t = tostring(t or "")
		descLabel.Text = t
		descLabel.Visible = t ~= ""
	end
	function B:SetVisible(v)
		frame.Visible = v and true or false
	end
	function B:SetDisabled(v)
		block.Visible = v and true or false
		Tween(titleLabel, 0.2, { TextTransparency = v and 0.5 or 0 })
	end
	function B:Destroy()
		frame:Destroy()
	end
	return B
end

local function Mix(obj, B, idx)
	for k, v in pairs(B) do
		if obj[k] == nil then
			obj[k] = v
		end
	end
	local base = B.Destroy
	function obj:Destroy()
		base(B)
		if idx and Library.Options[idx] == obj then
			Library.Options[idx] = nil
		end
	end
	if idx then
		Library.Options[idx] = obj
	end
end

local function Noop() end

function Elements:AddSection(title)
	local Section = { Type = "Section" }
	local holder = Create("Frame", {
		Parent = self.Container,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	List(holder, 8)
	local header = Create("Frame", {
		Parent = holder,
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 22),
	})
	local mark = Create("Frame", {
		Parent = header,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(3, 14),
		Theme = { BackgroundColor3 = "Accent" },
	})
	Corner(mark, 2)
	local label = Create("TextLabel", {
		Parent = header,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -14, 1, 0),
		Text = tostring(title or "Section"),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Theme = { TextColor3 = "Text" },
	})
	local container = Create("Frame", {
		Parent = holder,
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	List(container, 6)
	Section.Container = container
	Section.Frame = holder
	function Section:SetTitle(t)
		label.Text = tostring(t or "")
	end
	function Section:SetVisible(v)
		holder.Visible = v and true or false
	end
	function Section:Destroy()
		holder:Destroy()
	end
	return setmetatable(Section, Elements)
end

function Elements:AddDivider()
	local Divider = { Type = "Divider" }
	local line = Create("Frame", {
		Parent = self.Container,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.4,
		Theme = { BackgroundColor3 = "Stroke" },
	})
	Divider.Frame = line
	function Divider:SetVisible(v)
		line.Visible = v and true or false
	end
	function Divider:Destroy()
		line:Destroy()
	end
	return Divider
end

function Elements:AddParagraph(config)
	config = config or {}
	local Paragraph = { Type = "Paragraph" }
	local B = CreateBase(self.Container, config.Title, config.Content or config.Description, 0, false, true)
	Mix(Paragraph, B)
	return Paragraph
end

function Elements:AddButton(config)
	config = config or {}
	local Button = { Type = "Button", Callback = config.Callback or Noop }
	local B = CreateBase(self.Container, config.Title, config.Description or config.Content, 20)
	local arrow = Create("TextLabel", {
		Parent = B.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, -1),
		Size = UDim2.fromOffset(20, 24),
		Text = "›",
		Font = Enum.Font.GothamMedium,
		TextSize = 24,
		Theme = { TextColor3 = "SubText" },
	})
	local flash = Create("Frame", {
		Parent = B.Frame,
		Position = UDim2.new(0, -14, 0, -12),
		Size = UDim2.new(1, 28, 1, 24),
		BackgroundTransparency = 1,
		Theme = { BackgroundColor3 = "Accent" },
	})
	Corner(flash, 8)
	local click = Cover(B.Frame, 2)
	Connect(click.MouseEnter, function()
		Tween(arrow, 0.2, { Position = UDim2.new(1, 3, 0.5, -1), TextColor3 = Library.T.Accent })
	end)
	Connect(click.MouseLeave, function()
		Tween(arrow, 0.25, { Position = UDim2.new(1, 0, 0.5, -1), TextColor3 = Library.T.SubText })
	end)
	Connect(click.MouseButton1Down, function()
		Tween(flash, 0.08, { BackgroundTransparency = 0.8 })
	end)
	Connect(click.MouseButton1Up, function()
		Tween(flash, 0.4, { BackgroundTransparency = 1 })
	end)
	Connect(click.MouseLeave, function()
		Tween(flash, 0.3, { BackgroundTransparency = 1 })
	end)
	Connect(click.MouseButton1Click, function()
		Library:SafeCallback(Button.Callback)
	end)
	Mix(Button, B)
	return Button
end

function Elements:AddToggle(idx, config)
	config = config or {}
	local Toggle = { Value = false, Type = "Toggle", Callback = config.Callback or Noop }
	local B = CreateBase(self.Container, config.Title, config.Description, 44)
	local pill = Create("Frame", {
		Parent = B.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		Theme = { BackgroundColor3 = "Track" },
	})
	Corner(pill, 11)
	local pillStroke = Stroke(pill, "Stroke", 0.2)
	local knob = Create("Frame", {
		Parent = pill,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		Theme = { BackgroundColor3 = "SubText" },
	})
	Corner(knob, 8)
	local click = Cover(B.Frame, 2)
	local function paint(state, instant)
		local t = instant and 0 or 0.25
		Bind(pill, "BackgroundColor3", state and "Accent" or "Track", t)
		Bind(knob, "BackgroundColor3", state and "OnAccent" or "SubText", t)
		Tween(pillStroke, t, { Transparency = state and 1 or 0.2 })
		Tween(knob, t, {
			Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		}, Enum.EasingStyle.Back)
	end
	Connect(click.MouseButton1Down, function()
		Tween(knob, 0.12, { Size = UDim2.fromOffset(20, 16) })
		if Toggle.Value then
			Tween(knob, 0.12, { Position = UDim2.new(1, -23, 0.5, 0) })
		end
	end)
	Connect(click.MouseButton1Up, function()
		Tween(knob, 0.2, { Size = UDim2.fromOffset(16, 16) })
	end)
	Connect(click.MouseLeave, function()
		Tween(knob, 0.2, { Size = UDim2.fromOffset(16, 16) })
	end)
	Connect(click.MouseButton1Click, function()
		Toggle:SetValue(not Toggle.Value)
	end)
	function Toggle:SetValue(v)
		v = v and true or false
		Toggle.Value = v
		paint(v)
		Library:SafeCallback(Toggle.Callback, v)
		Library:SafeCallback(Toggle.Changed, v)
	end
	function Toggle:OnChanged(fn)
		Toggle.Changed = fn
	end
	Mix(Toggle, B, idx)
	Toggle.Value = config.Default and true or false
	paint(Toggle.Value, true)
	Library:SafeCallback(Toggle.Callback, Toggle.Value)
	return Toggle
end

function Elements:AddSlider(idx, config)
	config = config or {}
	local Slider = {
		Min = config.Min or 0,
		Max = config.Max or 100,
		Rounding = config.Rounding or 0,
		Value = nil,
		Type = "Slider",
		Callback = config.Callback or Noop,
	}
	local B = CreateBase(self.Container, config.Title, config.Description, 62, true)
	local boxFrame = Create("Frame", {
		Parent = B.Right,
		Size = UDim2.fromOffset(62, 24),
		Theme = { BackgroundColor3 = "Background" },
	})
	Corner(boxFrame, 6)
	local boxStroke = Stroke(boxFrame, "Stroke", 0.1)
	local valueBox = Create("TextBox", {
		Parent = boxFrame,
		Size = FULL,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		Theme = { TextColor3 = "Accent" },
	})
	local area = Create("TextButton", { Parent = B.Column, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 20) })
	local bar = Create("Frame", {
		Parent = area,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6),
		Theme = { BackgroundColor3 = "Track" },
	})
	Corner(bar, 3)
	local fill = Create("Frame", {
		Parent = bar,
		Size = UDim2.new(0, 0, 1, 0),
		Theme = { BackgroundColor3 = "Accent" },
	})
	Corner(fill, 3)
	Create("UIGradient", {
		Parent = fill,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 205)),
	})
	local knob = Create("Frame", {
		Parent = bar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		Theme = { BackgroundColor3 = "Knob" },
	})
	Corner(knob, 7)
	Stroke(knob, "Accent", 0, 2)
	local function ratio(v)
		if Slider.Max == Slider.Min then
			return 0
		end
		return (v - Slider.Min) / (Slider.Max - Slider.Min)
	end
	function Slider:SetValue(v, force)
		v = tonumber(v)
		if not v then
			return
		end
		v = Round(math.clamp(v, Slider.Min, Slider.Max), Slider.Rounding)
		local same = v == Slider.Value
		Slider.Value = v
		local r = ratio(v)
		Tween(fill, 0.08, { Size = UDim2.new(r, 0, 1, 0) }, Enum.EasingStyle.Quad)
		Tween(knob, 0.08, { Position = UDim2.new(r, 0, 0.5, 0) }, Enum.EasingStyle.Quad)
		valueBox.Text = tostring(v)
		if same and not force then
			return
		end
		Library:SafeCallback(Slider.Callback, v)
		Library:SafeCallback(Slider.Changed, v)
	end
	function Slider:OnChanged(fn)
		Slider.Changed = fn
	end
	function Slider:SetMin(n)
		Slider.Min = n
		Slider:SetValue(Slider.Value or n, true)
	end
	function Slider:SetMax(n)
		Slider.Max = n
		Slider:SetValue(Slider.Value or Slider.Min, true)
	end
	local conns = DragArea(area, function(p, began)
		if began then
			Tween(knob, 0.15, { Size = UDim2.fromOffset(18, 18) }, Enum.EasingStyle.Back)
		end
		Slider:SetValue(Slider.Min + (Slider.Max - Slider.Min) * Ratio(area, p))
	end, function()
		Tween(knob, 0.2, { Size = UDim2.fromOffset(14, 14) })
	end)
	for _, c in ipairs(conns) do
		table.insert(Library.Signals, c)
	end
	Connect(valueBox.Focused, function()
		Bind(boxStroke, "Color", "Accent")
	end)
	Connect(valueBox.FocusLost, function()
		Bind(boxStroke, "Color", "Stroke")
		Slider:SetValue(tonumber(valueBox.Text) or Slider.Value, true)
		valueBox.Text = tostring(Slider.Value)
	end)
	Mix(Slider, B, idx)
	Slider:SetValue(config.Default or Slider.Min, true)
	return Slider
end

function Elements:AddInput(idx, config)
	config = config or {}
	local Input = {
		Value = tostring(config.Default or ""),
		Numeric = config.Numeric,
		Finished = config.Finished,
		Type = "Input",
		Callback = config.Callback or Noop,
	}
	local B = CreateBase(self.Container, config.Title, config.Description, config.Width or 170)
	local boxFrame = Create("Frame", {
		Parent = B.Right,
		Size = UDim2.new(1, 0, 0, 28),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Background" },
	})
	Corner(boxFrame, 6)
	local boxStroke = Stroke(boxFrame, "Stroke", 0.1)
	local box = Create("TextBox", {
		Parent = boxFrame,
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Text = Input.Value,
		PlaceholderText = tostring(config.Placeholder or ""),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
	})
	local silent = false
	local function setText(t)
		silent = true
		box.Text = t
		silent = false
	end
	function Input:SetValue(text)
		text = tostring(text == nil and "" or text)
		if config.MaxLength and #text > config.MaxLength then
			text = text:sub(1, config.MaxLength)
		end
		Input.Value = text
		setText(text)
		Library:SafeCallback(Input.Callback, Input.Value)
		Library:SafeCallback(Input.Changed, Input.Value)
	end
	function Input:OnChanged(fn)
		Input.Changed = fn
	end
	Connect(box.Focused, function()
		Bind(boxStroke, "Color", "Accent")
	end)
	Connect(box.FocusLost, function()
		Bind(boxStroke, "Color", "Stroke")
		if Input.Finished then
			Input:SetValue(box.Text)
		end
	end)
	Connect(box:GetPropertyChangedSignal("Text"), function()
		if silent then
			return
		end
		local text = box.Text
		if Input.Numeric and text ~= "" and not tonumber(text) and text ~= "-" and text ~= "." and text ~= "-." then
			setText(Input.Value)
			return
		end
		if config.MaxLength and #text > config.MaxLength then
			text = text:sub(1, config.MaxLength)
			setText(text)
		end
		if not Input.Finished then
			Input.Value = text
			Library:SafeCallback(Input.Callback, text)
			Library:SafeCallback(Input.Changed, text)
		end
	end)
	Mix(Input, B, idx)
	return Input
end

function Elements:AddDropdown(idx, config)
	config = config or {}
	local Dropdown = {
		Values = config.Values or {},
		Value = nil,
		Multi = config.Multi and true or false,
		AllowNull = config.AllowNull,
		Type = "Dropdown",
		Callback = config.Callback or Noop,
		Open = false,
	}
	if Dropdown.Multi then
		Dropdown.Value = {}
	end
	local B = CreateBase(self.Container, config.Title, config.Description, 160)
	local pill = Create("Frame", {
		Parent = B.Right,
		Size = UDim2.new(1, 0, 0, 28),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Background" },
	})
	Corner(pill, 6)
	local pillStroke = Stroke(pill, "Stroke", 0.1)
	local label = Create("TextLabel", {
		Parent = pill,
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = "--",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "Text" },
	})
	local chevron = Chevron(pill)
	chevron.Position = UDim2.new(1, -14, 0.5, 0)
	local click = Cover(B.Frame, 2)
	local refresh

	function Dropdown:Display()
		local text = "--"
		if Dropdown.Multi then
			local list = {}
			for _, v in ipairs(Dropdown.Values) do
				if Dropdown.Value[v] then
					table.insert(list, tostring(v))
				end
			end
			if #list > 0 then
				text = table.concat(list, ", ")
			end
		elseif Dropdown.Value ~= nil then
			text = tostring(Dropdown.Value)
		end
		label.Text = text
	end

	function Dropdown:BuildDropdownList()
		Dropdown:Display()
		if refresh then
			refresh()
		end
	end

	function Dropdown:SetValue(val)
		if Dropdown.Multi then
			local n = {}
			if type(val) == "table" then
				for k, v in pairs(val) do
					if type(k) == "number" and type(v) ~= "boolean" then
						if table.find(Dropdown.Values, v) then
							n[v] = true
						end
					elseif v and table.find(Dropdown.Values, k) then
						n[k] = true
					end
				end
			end
			Dropdown.Value = n
		else
			if val == nil then
				Dropdown.Value = nil
			elseif table.find(Dropdown.Values, val) then
				Dropdown.Value = val
			end
		end
		Dropdown:BuildDropdownList()
		Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
		Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
	end

	function Dropdown:SetValues(values)
		if values then
			Dropdown.Values = values
		end
		if Dropdown.Multi then
			for k in pairs(Dropdown.Value) do
				if not table.find(Dropdown.Values, k) then
					Dropdown.Value[k] = nil
				end
			end
		elseif Dropdown.Value ~= nil and not table.find(Dropdown.Values, Dropdown.Value) then
			Dropdown.Value = nil
		end
		Dropdown:BuildDropdownList()
	end

	function Dropdown:OnChanged(fn)
		Dropdown.Changed = fn
	end

	local function isSelected(v)
		if Dropdown.Multi then
			return Dropdown.Value[v] == true
		end
		return Dropdown.Value == v
	end

	local function openList()
		local values = Dropdown.Values
		local n = #values
		local search = n > 8
		local itemH = 30
		local listH = math.clamp(n * (itemH + 2), itemH, 210)
		local width = math.max(pill.AbsoluteSize.X, 200)
		local height = listH + 12 + (search and 38 or 0)
		local T = Library.T
		Dropdown.Open = true
		Tween(chevron, 0.25, { Rotation = 180 })
		Bind(pillStroke, "Color", "Accent")
		local holder, close = OpenPopup(pill, width, height, function()
			Dropdown.Open = false
			refresh = nil
			Tween(chevron, 0.25, { Rotation = 0 })
			Bind(pillStroke, "Color", "Stroke")
		end)
		local top = 6
		local box
		if search then
			local sf = Create("Frame", {
				Parent = holder,
				Position = UDim2.new(0, 6, 0, 6),
				Size = UDim2.new(1, -12, 0, 28),
				BackgroundColor3 = T.Background,
			})
			Corner(sf, 6)
			box = Create("TextBox", {
				Parent = sf,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -20, 1, 0),
				PlaceholderText = "Search...",
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = T.Text,
				PlaceholderColor3 = T.SubText,
			})
			top = 40
		end
		local scroll = Create("ScrollingFrame", {
			Parent = holder,
			Position = UDim2.new(0, 6, 0, top),
			Size = UDim2.new(1, -12, 0, listH),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = T.Accent,
		})
		List(scroll, 2)
		local entries = {}
		for i, value in ipairs(values) do
			local item = Create("TextButton", {
				Parent = scroll,
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, itemH),
			})
			local bg = Create("Frame", {
				Parent = item,
				Size = FULL,
				BackgroundColor3 = T.SurfaceHover,
				BackgroundTransparency = 1,
			})
			Corner(bg, 6)
			local mark = Create("Frame", {
				Parent = item,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.fromOffset(3, 14),
				BackgroundColor3 = T.Accent,
				BackgroundTransparency = 1,
			})
			Corner(mark, 2)
			local text = Create("TextLabel", {
				Parent = item,
				Position = UDim2.new(0, 12, 0, 0),
				Size = UDim2.new(1, Dropdown.Multi and -42 or -20, 1, 0),
				Text = tostring(value),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = T.Text,
			})
			local box2, tick
			if Dropdown.Multi then
				box2 = Create("Frame", {
					Parent = item,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Size = UDim2.fromOffset(16, 16),
					BackgroundColor3 = T.Accent,
					BackgroundTransparency = 1,
				})
				Corner(box2, 4)
				Create("UIStroke", { Parent = box2, Color = T.Stroke, Thickness = 1.5 })
				tick = Create("TextLabel", {
					Parent = box2,
					Size = FULL,
					Text = "✓",
					Font = Enum.Font.GothamBold,
					TextSize = 11,
					TextColor3 = T.OnAccent,
					TextTransparency = 1,
				})
			end
			local entry = { Value = value, Item = item, Bg = bg, Mark = mark, Text = text, Box = box2, Tick = tick }
			entries[i] = entry
			item.MouseEnter:Connect(function()
				Tween(bg, 0.12, { BackgroundTransparency = 0.5 })
			end)
			item.MouseLeave:Connect(function()
				Tween(bg, 0.2, { BackgroundTransparency = 1 })
			end)
			item.MouseButton1Click:Connect(function()
				if Dropdown.Multi then
					local copy = {}
					for k, v in pairs(Dropdown.Value) do
						copy[k] = v
					end
					copy[value] = (not copy[value]) or nil
					Dropdown:SetValue(copy)
				else
					if Dropdown.Value == value and Dropdown.AllowNull then
						Dropdown:SetValue(nil)
					else
						Dropdown:SetValue(value)
					end
					close()
				end
			end)
		end
		local function paint()
			for _, e in ipairs(entries) do
				local sel = isSelected(e.Value)
				Tween(e.Mark, 0.2, { BackgroundTransparency = sel and 0 or 1 })
				Tween(e.Text, 0.2, { TextColor3 = sel and Library.T.Accent or Library.T.Text })
				if e.Box then
					Tween(e.Box, 0.2, { BackgroundTransparency = sel and 0 or 1 })
					Tween(e.Tick, 0.2, { TextTransparency = sel and 0 or 1 })
				end
			end
		end
		refresh = paint
		paint()
		if box then
			box:GetPropertyChangedSignal("Text"):Connect(function()
				local q = box.Text:lower()
				for _, e in ipairs(entries) do
					e.Item.Visible = q == "" or tostring(e.Value):lower():find(q, 1, true) ~= nil
				end
			end)
		end
	end

	Connect(click.MouseButton1Click, function()
		if Dropdown.Open then
			Library:ClosePopup()
		else
			openList()
		end
	end)

	Mix(Dropdown, B, idx)

	local def = config.Default
	if def ~= nil then
		if type(def) == "number" and type(def) ~= "string" and Dropdown.Values[def] ~= nil then
			if Dropdown.Multi then
				Dropdown.Value[Dropdown.Values[def]] = true
			else
				Dropdown.Value = Dropdown.Values[def]
			end
		elseif type(def) == "string" then
			if table.find(Dropdown.Values, def) then
				if Dropdown.Multi then
					Dropdown.Value[def] = true
				else
					Dropdown.Value = def
				end
			end
		elseif type(def) == "table" then
			for k, v in pairs(def) do
				local name
				if type(k) == "number" and type(v) ~= "boolean" then
					name = v
				elseif v then
					name = k
				end
				if name ~= nil and table.find(Dropdown.Values, name) then
					if Dropdown.Multi then
						Dropdown.Value[name] = true
					elseif Dropdown.Value == nil then
						Dropdown.Value = name
					end
				end
			end
		end
	end
	Dropdown:Display()
	return Dropdown
end
local MouseNames = {
	MB1 = Enum.UserInputType.MouseButton1,
	MB2 = Enum.UserInputType.MouseButton2,
	MB3 = Enum.UserInputType.MouseButton3,
}

local function NameFromInput(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		return input.KeyCode.Name
	end
	for name, t in pairs(MouseNames) do
		if input.UserInputType == t then
			return name
		end
	end
end

local function InputMatches(input, name)
	if not name or name == "None" then
		return false
	end
	if MouseNames[name] then
		return input.UserInputType == MouseNames[name]
	end
	return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == name
end

function Elements:AddKeybind(idx, config)
	config = config or {}
	local Keybind = {
		Value = config.Default or "None",
		Mode = config.Mode or "Toggle",
		Toggled = false,
		Picking = false,
		Type = "Keybind",
		Callback = config.Callback or Noop,
		ChangedCallback = config.ChangedCallback or Noop,
	}
	local B = CreateBase(self.Container, config.Title, config.Description, 110)
	local pill = Create("Frame", {
		Parent = B.Right,
		Size = UDim2.new(1, 0, 0, 28),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Theme = { BackgroundColor3 = "Background" },
	})
	Corner(pill, 6)
	local pillStroke = Stroke(pill, "Stroke", 0.1)
	local label = Create("TextLabel", {
		Parent = pill,
		Size = FULL,
		Text = Keybind.Value,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Theme = { TextColor3 = "Accent" },
	})
	local click = Cover(B.Frame, 2)

	function Keybind:GetState()
		if Keybind.Mode == "Always" then
			return true
		end
		return Keybind.Toggled
	end

	function Keybind:SetValue(key, mode)
		Keybind.Value = key or "None"
		if mode then
			Keybind.Mode = mode
		end
		label.Text = Keybind.Value
		Library:SafeCallback(Keybind.ChangedCallback, Keybind.Value)
		Library:SafeCallback(Keybind.Changed, Keybind.Value)
	end

	function Keybind:OnClick(fn)
		Keybind.Clicked = fn
	end

	function Keybind:OnChanged(fn)
		Keybind.Changed = fn
	end

	function Keybind:DoClick()
		Library:SafeCallback(Keybind.Clicked)
		Library:SafeCallback(Keybind.Callback, Keybind.Toggled)
	end

	local function startPick()
		if Keybind.Picking then
			return
		end
		Keybind.Picking = true
		Library.Picking = true
		label.Text = "..."
		Bind(pillStroke, "Color", "Accent")
		task.wait(0.1)
		local conn
		conn = UserInputService.InputBegan:Connect(function(input)
			local name = NameFromInput(input)
			if not name then
				return
			end
			conn:Disconnect()
			if input.KeyCode == Enum.KeyCode.Escape then
				name = "None"
			end
			Keybind:SetValue(name, Keybind.Mode)
			Bind(pillStroke, "Color", "Stroke")
			task.delay(0.1, function()
				Keybind.Picking = false
				Library.Picking = false
			end)
		end)
	end

	Connect(click.MouseButton1Click, startPick)
	Connect(click.MouseButton2Click, function()
		local modes = { "Always", "Toggle", "Hold" }
		local T = Library.T
		local holder, close = OpenPopup(pill, 120, 6 + #modes * 32, nil)
		for i, m in ipairs(modes) do
			local item = Create("TextButton", {
				Parent = holder,
				Position = UDim2.new(0, 6, 0, 6 + (i - 1) * 32),
				Size = UDim2.new(1, -12, 0, 30),
			})
			local bg = Create("Frame", {
				Parent = item,
				Size = FULL,
				BackgroundColor3 = T.SurfaceHover,
				BackgroundTransparency = 1,
			})
			Corner(bg, 6)
			Create("TextLabel", {
				Parent = item,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -20, 1, 0),
				Text = m,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = m == Keybind.Mode and T.Accent or T.Text,
			})
			item.MouseEnter:Connect(function()
				Tween(bg, 0.12, { BackgroundTransparency = 0.5 })
			end)
			item.MouseLeave:Connect(function()
				Tween(bg, 0.2, { BackgroundTransparency = 1 })
			end)
			item.MouseButton1Click:Connect(function()
				Keybind.Mode = m
				if m == "Always" then
					Keybind.Toggled = true
				end
				Library:SafeCallback(Keybind.ChangedCallback, Keybind.Value)
				Library:SafeCallback(Keybind.Changed, Keybind.Value)
				close()
			end)
		end
	end)

	Connect(UserInputService.InputBegan, function(input)
		if Keybind.Picking or Library.Picking or UserInputService:GetFocusedTextBox() then
			return
		end
		if not InputMatches(input, Keybind.Value) then
			return
		end
		if Keybind.Mode == "Toggle" then
			Keybind.Toggled = not Keybind.Toggled
			Keybind:DoClick()
		elseif Keybind.Mode == "Hold" then
			Keybind.Toggled = true
			Keybind:DoClick()
		end
	end)
	Connect(UserInputService.InputEnded, function(input)
		if Keybind.Mode == "Hold" and Keybind.Toggled and InputMatches(input, Keybind.Value) then
			Keybind.Toggled = false
			Keybind:DoClick()
		end
	end)

	Mix(Keybind, B, idx)
	if Keybind.Mode == "Always" then
		Keybind.Toggled = true
	end
	return Keybind
end

function Elements:AddColorpicker(idx, config)
	config = config or {}
	local default = typeof(config.Default) == "Color3" and config.Default or Color3.new(1, 1, 1)
	local Colorpicker = {
		Value = default,
		Transparency = config.Transparency or 0,
		HasAlpha = config.Transparency ~= nil,
		Type = "Colorpicker",
		Callback = config.Callback or Noop,
	}
	local h, s, v = default:ToHSV()
	Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib = h, s, v
	local B = CreateBase(self.Container, config.Title, config.Description, 40)
	local swatch = Create("Frame", {
		Parent = B.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(38, 22),
		BackgroundColor3 = default,
	})
	Corner(swatch, 6)
	Stroke(swatch, "Stroke", 0)
	local click = Cover(B.Frame, 2)
	local refresh

	local function display()
		swatch.BackgroundColor3 = Colorpicker.Value
		swatch.BackgroundTransparency = Colorpicker.HasAlpha and Colorpicker.Transparency or 0
		if refresh then
			refresh()
		end
	end

	function Colorpicker:SetValue(hsv, transparency)
		if type(hsv) == "table" then
			Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib = hsv[1] or hsv.h or 0, hsv[2] or hsv.s or 0, hsv[3] or hsv.v or 1
		end
		if transparency ~= nil then
			Colorpicker.Transparency = transparency
		end
		Colorpicker.Value = Color3.fromHSV(Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib)
		display()
		Library:SafeCallback(Colorpicker.Callback, Colorpicker.Value)
		Library:SafeCallback(Colorpicker.Changed, Colorpicker.Value)
	end

	function Colorpicker:SetValueRGB(color, transparency)
		local ch, cs, cv = color:ToHSV()
		Colorpicker:SetValue({ ch, cs, cv }, transparency)
	end

	function Colorpicker:OnChanged(fn)
		Colorpicker.Changed = fn
	end

	Connect(click.MouseButton1Click, function()
		local T = Library.T
		local alpha = Colorpicker.HasAlpha
		local hexY = alpha and 194 or 172
		local width, height = 232, hexY + 40
		local conns = {}
		local holder = OpenPopup(swatch, width, height, function()
			refresh = nil
			Disconnect(conns)
		end)
		local sv = Create("TextButton", {
			Parent = holder,
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(208, 128),
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromHSV(Colorpicker.Hue, 1, 1),
			ClipsDescendants = true,
		})
		Corner(sv, 6)
		local white = Create("Frame", { Parent = sv, Size = FULL, BackgroundColor3 = Color3.new(1, 1, 1) })
		Corner(white, 6)
		Create("UIGradient", {
			Parent = white,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
		})
		local black = Create("Frame", { Parent = sv, Size = FULL, BackgroundColor3 = Color3.new(0, 0, 0) })
		Corner(black, 6)
		Create("UIGradient", {
			Parent = black,
			Rotation = 90,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
		})
		local cursor = Create("Frame", {
			Parent = sv,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
			ZIndex = 5,
		})
		Corner(cursor, 6)
		Create("UIStroke", { Parent = cursor, Color = Color3.new(1, 1, 1), Thickness = 2 })
		local hue = Create("TextButton", {
			Parent = holder,
			Position = UDim2.fromOffset(12, 150),
			Size = UDim2.fromOffset(208, 12),
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.new(1, 1, 1),
		})
		Corner(hue, 6)
		Create("UIGradient", {
			Parent = hue,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
			}),
		})
		local hueCursor = Create("Frame", {
			Parent = hue,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(6, 18),
			BackgroundColor3 = Color3.new(1, 1, 1),
			ZIndex = 5,
		})
		Corner(hueCursor, 3)
		Create("UIStroke", { Parent = hueCursor, Color = Color3.new(0, 0, 0), Transparency = 0.6, Thickness = 1 })
		local alphaBar, alphaFill, alphaCursor
		if alpha then
			alphaBar = Create("TextButton", {
				Parent = holder,
				Position = UDim2.fromOffset(12, 172),
				Size = UDim2.fromOffset(208, 12),
				BackgroundTransparency = 0,
				BackgroundColor3 = Color3.fromRGB(52, 52, 60),
			})
			Corner(alphaBar, 6)
			alphaFill = Create("Frame", { Parent = alphaBar, Size = FULL, BackgroundColor3 = Colorpicker.Value })
			Corner(alphaFill, 6)
			Create("UIGradient", {
				Parent = alphaFill,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			})
			alphaCursor = Create("Frame", {
				Parent = alphaBar,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(6, 18),
				BackgroundColor3 = Color3.new(1, 1, 1),
				ZIndex = 5,
			})
			Corner(alphaCursor, 3)
			Create("UIStroke", { Parent = alphaCursor, Color = Color3.new(0, 0, 0), Transparency = 0.6, Thickness = 1 })
		end
		local hexFrame = Create("Frame", {
			Parent = holder,
			Position = UDim2.fromOffset(12, hexY),
			Size = UDim2.fromOffset(208, 28),
			BackgroundColor3 = T.Background,
		})
		Corner(hexFrame, 6)
		Create("UIStroke", { Parent = hexFrame, Color = T.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		local hexBox = Create("TextBox", {
			Parent = hexFrame,
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(1, -20, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = T.Text,
			PlaceholderText = "#RRGGBB",
			PlaceholderColor3 = T.SubText,
		})
		refresh = function()
			sv.BackgroundColor3 = Color3.fromHSV(Colorpicker.Hue, 1, 1)
			cursor.Position = UDim2.fromScale(Colorpicker.Sat, 1 - Colorpicker.Vib)
			hueCursor.Position = UDim2.new(Colorpicker.Hue, 0, 0.5, 0)
			if alphaFill then
				alphaFill.BackgroundColor3 = Colorpicker.Value
				alphaCursor.Position = UDim2.new(Colorpicker.Transparency, 0, 0.5, 0)
			end
			if not hexBox:IsFocused() then
				hexBox.Text = "#" .. Colorpicker.Value:ToHex():upper()
			end
		end
		refresh()
		for _, c in ipairs(DragArea(sv, function(p)
			local rx = Ratio(sv, p)
			local ry = math.clamp((p.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
			Colorpicker.Sat, Colorpicker.Vib = rx, 1 - ry
			Colorpicker:SetValue({ Colorpicker.Hue, rx, 1 - ry })
		end)) do
			table.insert(conns, c)
		end
		for _, c in ipairs(DragArea(hue, function(p)
			local hv = math.min(Ratio(hue, p), 0.999)
			Colorpicker:SetValue({ hv, Colorpicker.Sat, Colorpicker.Vib })
		end)) do
			table.insert(conns, c)
		end
		if alphaBar then
			for _, c in ipairs(DragArea(alphaBar, function(p)
				Colorpicker:SetValue({ Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib }, Ratio(alphaBar, p))
			end)) do
				table.insert(conns, c)
			end
		end
		table.insert(conns, hexBox.FocusLost:Connect(function()
			local ok, c = pcall(Color3.fromHex, hexBox.Text)
			if ok and c then
				Colorpicker:SetValueRGB(c)
			end
			refresh()
		end))
	end)

	Mix(Colorpicker, B, idx)
	display()
	return Colorpicker
end

function Library:CreateWindow(config)
	config = config or {}
	if Library.Window then
		Library:Destroy()
		error("[CatalystUI] Destroyed previous window; re-execute to recreate.")
	end
	local Window = {
		Tabs = {},
		Minimized = false,
		Current = nil,
		MinimizeKey = config.MinimizeKey or Enum.KeyCode.LeftControl,
	}
	local tabWidth = config.TabWidth or 160
	local baseSize = Vector2.new(580, 460)
	if typeof(config.Size) == "UDim2" then
		baseSize = Vector2.new(config.Size.X.Offset, config.Size.Y.Offset)
	end
	Library.UseAcrylic = config.Acrylic ~= false
	Library.Acrylic = Library.UseAcrylic
	if config.Theme and ThemeData[config.Theme] then
		Library.Theme = config.Theme
		Library.T = ThemeData[config.Theme]
	end
	if typeof(config.Accent) == "Color3" then
		ThemeData[Library.Theme] = MakeTheme(config.Accent, ThemeData[Library.Theme])
		Library.T = ThemeData[Library.Theme]
	end

	local Root = Create("CanvasGroup", {
		Name = "Window",
		Parent = GUI,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(baseSize.X, baseSize.Y),
		GroupTransparency = 1,
		Theme = { BackgroundColor3 = "Background" },
	})
	Corner(Root, 12)
	Stroke(Root, "Stroke", 0)
	local uiScale = Create("UIScale", { Parent = Root })
	Window.Root = Root

	local autoScale, animScale = 1, 0.94
	local function applyScale()
		uiScale.Scale = autoScale * animScale
	end
	local function updateAuto()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
		autoScale = math.clamp(math.min((vp.X - 24) / baseSize.X, (vp.Y - 24) / baseSize.Y, 1), 0.45, 1)
		applyScale()
	end
	local anim = Instance.new("NumberValue")
	anim.Value = animScale
	Connect(anim.Changed, function(val)
		animScale = val
		applyScale()
	end)
	updateAuto()
	if workspace.CurrentCamera then
		Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateAuto)
	end

	local glow = Create("Frame", {
		Parent = Root,
		Size = UDim2.new(1, 0, 0, 150),
		Theme = { BackgroundColor3 = "Accent" },
	})
	Create("UIGradient", {
		Parent = glow,
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 1) }),
	})

	local top = Create("Frame", { Parent = Root, Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 })
	local titleRow = Create("Frame", {
		Parent = top,
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
	})
	List(titleRow, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	if config.Logo then
		Create("ImageLabel", {
			Parent = titleRow,
			LayoutOrder = 1,
			Size = UDim2.fromOffset(22, 22),
			Image = GetIcon(config.Logo) ~= "" and GetIcon(config.Logo) or config.Logo,
		})
	end
	local titleLabel = Create("TextLabel", {
		Parent = titleRow,
		LayoutOrder = 2,
		Size = UDim2.new(0, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = tostring(config.Title or "Catalyst"),
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		Theme = { TextColor3 = "Text" },
	})
	local subLabel = Create("TextLabel", {
		Parent = titleRow,
		LayoutOrder = 3,
		Size = UDim2.new(0, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = tostring(config.SubTitle or ""),
		TextSize = 12,
		Theme = { TextColor3 = "SubText" },
	})
	Create("Frame", {
		Parent = top,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.3,
		Theme = { BackgroundColor3 = "Stroke" },
	})

	local buttons = Create("Frame", {
		Parent = top,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(72, 30),
		BackgroundTransparency = 1,
	})
	List(buttons, 4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	local function topButton(order, hoverKey)
		local b = Create("TextButton", { Parent = buttons, LayoutOrder = order, Size = UDim2.fromOffset(30, 30) })
		local bg = Create("Frame", {
			Parent = b,
			Size = FULL,
			BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = hoverKey },
		})
		Corner(bg, 8)
		b.MouseEnter:Connect(function()
			Tween(bg, 0.15, { BackgroundTransparency = hoverKey == "Accent" and 0.8 or 0.4 })
		end)
		b.MouseLeave:Connect(function()
			Tween(bg, 0.2, { BackgroundTransparency = 1 })
		end)
		return b
	end
	local minBtn = topButton(1, "SurfaceHover")
	Create("Frame", {
		Parent = minBtn,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(10, 2),
		Theme = { BackgroundColor3 = "SubText" },
	})
	local closeBtn = topButton(2, "Accent")
	Create("TextLabel", {
		Parent = closeBtn,
		Size = FULL,
		Text = "×",
		Font = Enum.Font.GothamMedium,
		TextSize = 20,
		Theme = { TextColor3 = "SubText" },
	})

	local body = Create("Frame", {
		Parent = Root,
		Position = UDim2.new(0, 0, 0, 47),
		Size = UDim2.new(1, 0, 1, -47),
		BackgroundTransparency = 1,
	})
	local sidebar = Create("Frame", {
		Parent = body,
		Size = UDim2.new(0, tabWidth, 1, 0),
		Surface = 0.35,
		Theme = { BackgroundColor3 = "Sidebar" },
	})
	Create("Frame", {
		Parent = sidebar,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundTransparency = 0.3,
		Theme = { BackgroundColor3 = "Stroke" },
	})
	local tabList = Create("ScrollingFrame", {
		Parent = sidebar,
		Size = FULL,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	})
	Pad(tabList, 10, 10, 10, 10)
	List(tabList, 4)
	local pages = Create("Frame", {
		Parent = body,
		Position = UDim2.new(0, tabWidth, 0, 0),
		Size = UDim2.new(1, -tabWidth, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	})

	local grip = Create("TextButton", {
		Parent = Root,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.fromOffset(18, 18),
		ZIndex = 20,
	})
	for _, p in ipairs({ { 11, 5 }, { 5, 11 }, { 11, 11 } }) do
		local dot = Create("Frame", {
			Parent = grip,
			Position = UDim2.fromOffset(p[1], p[2]),
			Size = UDim2.fromOffset(2, 2),
			BackgroundTransparency = 0.3,
			Theme = { BackgroundColor3 = "SubText" },
		})
		Corner(dot, 1)
	end

	function Window:UpdateGlass()
		Tween(Root, 0.3, { BackgroundTransparency = Library.Acrylic and 0.08 or 0 })
	end
	Window:UpdateGlass()

	local dragging, dragStart, startPos = false, nil, nil
	Connect(top.InputBegan, function(input)
		if IsPress(input) then
			dragging = true
			dragStart = Pointer(input)
			startPos = Root.Position
		end
	end)
	Connect(UserInputService.InputChanged, function(input)
		if dragging and IsMove(input) then
			local d = Pointer(input) - dragStart
			Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	Connect(UserInputService.InputEnded, function(input)
		if IsPress(input) then
			dragging = false
		end
	end)

	local resizing, rStart, rSize = false, nil, nil
	Connect(grip.InputBegan, function(input)
		if IsPress(input) then
			resizing = true
			rStart = Pointer(input)
			rSize = baseSize
		end
	end)
	Connect(UserInputService.InputChanged, function(input)
		if resizing and IsMove(input) then
			local d = (Pointer(input) - rStart) / uiScale.Scale
			local new = Vector2.new(math.max(rSize.X + d.X, 460), math.max(rSize.Y + d.Y, 320))
			local delta = (new - baseSize) * uiScale.Scale / 2
			baseSize = new
			Root.Size = UDim2.fromOffset(new.X, new.Y)
			Root.Position = UDim2.new(
				Root.Position.X.Scale,
				Root.Position.X.Offset + delta.X,
				Root.Position.Y.Scale,
				Root.Position.Y.Offset + delta.Y
			)
		end
	end)
	Connect(UserInputService.InputEnded, function(input)
		if IsPress(input) then
			resizing = false
		end
	end)

	function Window:SetTitle(t)
		titleLabel.Text = tostring(t)
	end

	function Window:SetSubTitle(t)
		subLabel.Text = tostring(t)
	end

	function Window:Minimize(state)
		if state == nil then
			state = not Window.Minimized
		end
		Window.Minimized = state
		Library:ClosePopup()
		if state then
			Tween(Root, 0.22, { GroupTransparency = 1 })
			Tween(anim, 0.22, { Value = 0.94 })
			task.delay(0.23, function()
				if Window.Minimized then
					Root.Visible = false
				end
			end)
		else
			Root.Visible = true
			Tween(Root, 0.3, { GroupTransparency = 0 })
			Tween(anim, 0.45, { Value = 1 }, Enum.EasingStyle.Back)
		end
	end

	function Window:Destroy()
		Library:Destroy()
	end

	function Window:Dialog(dc)
		dc = dc or {}
		local dim = Create("TextButton", {
			Parent = Root,
			Size = FULL,
			ZIndex = 100,
			Active = true,
			BackgroundColor3 = Color3.new(0, 0, 0),
		})
		dim.BackgroundTransparency = 1
		local card = Create("CanvasGroup", {
			Parent = dim,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, 330, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			GroupTransparency = 1,
			Theme = { BackgroundColor3 = "Surface" },
		})
		Corner(card, 12)
		Stroke(card, "Stroke", 0.1)
		local cs = Create("UIScale", { Parent = card, Scale = 0.9 })
		Pad(card, 18, 18, 18, 18)
		List(card, 12)
		Create("TextLabel", {
			Parent = card,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 20),
			Text = tostring(dc.Title or "Dialog"),
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			Theme = { TextColor3 = "Text" },
		})
		Create("TextLabel", {
			Parent = card,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(dc.Content or ""),
			TextSize = 13,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Theme = { TextColor3 = "SubText" },
		})
		local row = Create("Frame", {
			Parent = card,
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 1,
		})
		List(row, 8, Enum.FillDirection.Horizontal)
		local list = dc.Buttons or {}
		local n = math.max(#list, 1)
		local closed = false
		local function close()
			if closed then
				return
			end
			closed = true
			Tween(card, 0.2, { GroupTransparency = 1 })
			Tween(cs, 0.2, { Scale = 0.94 })
			Tween(dim, 0.2, { BackgroundTransparency = 1 })
			task.delay(0.22, function()
				dim:Destroy()
			end)
		end
		for i, b in ipairs(list) do
			local primary = i == 1
			local btn = Create("TextButton", {
				Parent = row,
				LayoutOrder = i,
				Size = UDim2.new(1 / n, -8 * (n - 1) / n, 1, 0),
				BackgroundTransparency = 0,
				Text = tostring(b.Title or "OK"),
				Font = Enum.Font.GothamMedium,
				TextSize = 13,
				Theme = {
					BackgroundColor3 = primary and "Accent" or "SurfaceHover",
					TextColor3 = primary and "OnAccent" or "Text",
				},
			})
			Corner(btn, 8)
			btn.MouseEnter:Connect(function()
				Tween(btn, 0.15, { Size = UDim2.new(1 / n, -8 * (n - 1) / n + 4, 1, 2) })
			end)
			btn.MouseLeave:Connect(function()
				Tween(btn, 0.2, { Size = UDim2.new(1 / n, -8 * (n - 1) / n, 1, 0) })
			end)
			btn.MouseButton1Click:Connect(function()
				close()
				Library:SafeCallback(b.Callback)
			end)
		end
		Tween(dim, 0.25, { BackgroundTransparency = 0.5 })
		Tween(card, 0.3, { GroupTransparency = 0 })
		Tween(cs, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		return { Close = close }
	end

	local function paintTab(tab, sel)
		Tween(tab.Bg, 0.25, { BackgroundTransparency = sel and 0.88 or 1 })
		Tween(tab.Bar, 0.3, {
			Size = UDim2.fromOffset(3, sel and 16 or 0),
			BackgroundTransparency = sel and 0 or 1,
		}, Enum.EasingStyle.Back)
		Bind(tab.Label, "TextColor3", sel and "Text" or "SubText")
		if tab.Icon then
			Bind(tab.Icon, "ImageColor3", sel and "Accent" or "SubText")
		end
	end

	function Window:SelectTab(i)
		local tab = Window.Tabs[i]
		if not tab or tab == Window.Current then
			return
		end
		Library:ClosePopup()
		local prev = Window.Current
		Window.Current = tab
		Window.SelectedTab = i
		if prev then
			paintTab(prev, false)
			Tween(prev.Page, 0.15, { GroupTransparency = 1 })
			task.delay(0.16, function()
				if Window.Current ~= prev then
					prev.Page.Visible = false
				end
			end)
		end
		paintTab(tab, true)
		tab.Page.Position = UDim2.new(0, 0, 0, 16)
		tab.Page.GroupTransparency = 1
		tab.Page.Visible = true
		Tween(tab.Page, 0.4, { GroupTransparency = 0, Position = UDim2.new() })
	end

	function Window:AddTab(tc)
		tc = tc or {}
		local Tab = { Name = tc.Title or "Tab", Index = #Window.Tabs + 1, Type = "Tab" }
		local btn = Create("TextButton", {
			Parent = tabList,
			LayoutOrder = Tab.Index,
			Size = UDim2.new(1, 0, 0, 36),
		})
		Tab.Bg = Create("Frame", {
			Parent = btn,
			Size = FULL,
			BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = "Accent" },
		})
		Corner(Tab.Bg, 8)
		Tab.Bar = Create("Frame", {
			Parent = btn,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(3, 0),
			BackgroundTransparency = 1,
			Theme = { BackgroundColor3 = "Accent" },
		})
		Corner(Tab.Bar, 2)
		local img = GetIcon(tc.Icon)
		if img ~= "" then
			Tab.Icon = Create("ImageLabel", {
				Parent = btn,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				Image = img,
				Theme = { ImageColor3 = "SubText" },
			})
		end
		Tab.Label = Create("TextLabel", {
			Parent = btn,
			Position = UDim2.new(0, img ~= "" and 38 or 14, 0, 0),
			Size = UDim2.new(1, img ~= "" and -44 or -20, 1, 0),
			Text = Tab.Name,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Theme = { TextColor3 = "SubText" },
		})
		btn.MouseEnter:Connect(function()
			if Window.Current ~= Tab then
				Tween(Tab.Bg, 0.15, { BackgroundTransparency = 0.94 })
			end
		end)
		btn.MouseLeave:Connect(function()
			if Window.Current ~= Tab then
				Tween(Tab.Bg, 0.2, { BackgroundTransparency = 1 })
			end
		end)
		Tab.Page = Create("CanvasGroup", {
			Parent = pages,
			Size = FULL,
			BackgroundTransparency = 1,
			Visible = false,
			GroupTransparency = 1,
		})
		local scroll = Create("ScrollingFrame", {
			Parent = Tab.Page,
			Size = FULL,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Theme = { ScrollBarImageColor3 = "Accent" },
		})
		Pad(scroll, 14, 16, 16, 16)
		List(scroll, 8)
		Create("TextLabel", {
			Parent = scroll,
			LayoutOrder = -1,
			Size = UDim2.new(1, 0, 0, 30),
			Text = Tab.Name,
			Font = Enum.Font.GothamBold,
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Left,
			Theme = { TextColor3 = "Text" },
		})
		Tab.Container = scroll
		function Tab:Select()
			Window:SelectTab(Tab.Index)
		end
		function Tab:Destroy()
			btn:Destroy()
			Tab.Page:Destroy()
		end
		setmetatable(Tab, Elements)
		table.insert(Window.Tabs, Tab)
		btn.MouseButton1Click:Connect(function()
			Window:SelectTab(Tab.Index)
		end)
		if #Window.Tabs == 1 then
			Window:SelectTab(1)
		end
		return Tab
	end

	Connect(minBtn.MouseButton1Click, function()
		Window:Minimize(true)
	end)
	Connect(closeBtn.MouseButton1Click, function()
		Window:Dialog({
			Title = "Close",
			Content = "Are you sure you want to unload the interface?",
			Buttons = {
				{
					Title = "Yes",
					Callback = function()
						Library:Destroy()
					end,
				},
				{ Title = "No" },
			},
		})
	end)

	Connect(UserInputService.InputBegan, function(input)
		if Library.Picking or UserInputService:GetFocusedTextBox() then
			return
		end
		local key = Library.MinimizeKeybind and Library.MinimizeKeybind.Value or Window.MinimizeKey
		if typeof(key) == "string" then
			if key ~= "None" and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == key then
				Window:Minimize()
			end
		elseif typeof(key) == "EnumItem" and input.KeyCode == key then
			Window:Minimize()
		end
	end)

	if UserInputService.TouchEnabled then
		local fab = Create("TextButton", {
			Parent = GUI,
			Position = UDim2.new(0, 14, 0.5, -22),
			Size = UDim2.fromOffset(44, 44),
			BackgroundTransparency = 0,
			Text = "C",
			Font = Enum.Font.GothamBold,
			TextSize = 18,
			Theme = { BackgroundColor3 = "Accent", TextColor3 = "OnAccent" },
		})
		Corner(fab, 22)
		Connect(fab.MouseButton1Click, function()
			Window:Minimize()
		end)
	end

	Library.Window = Window
	Tween(Root, 0.5, { GroupTransparency = 0 })
	Tween(anim, 0.6, { Value = 1 }, Enum.EasingStyle.Back)
	return Window
end

function Library:Destroy()
	if Library.Unloaded then
		return
	end
	Library.Unloaded = true
	for _, fn in ipairs(Library.Unloads) do
		pcall(fn)
	end
	Library:ClosePopup()
	local window = Library.Window
	if window and window.Root then
		Tween(window.Root, 0.25, { GroupTransparency = 1 })
	end
	for _, c in ipairs(Library.Signals) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(Library.Signals)
	task.delay(0.3, function()
		GUI:Destroy()
	end)
	if genv.CatalystUI == Library then
		genv.CatalystUI = nil
	end
end

genv.CatalystUI = Library
return Library
