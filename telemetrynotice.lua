local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local FOLDER = "Catalyst"
local FILE = FOLDER .. "/telemetry"
local LOGO = FOLDER .. "/Logo.png"

if not (isfile and writefile and readfile) then
	getgenv().catalyst_telemetry = false
	getgenv().catalyst_telemetry_finished = true
	return
end

if isfile(FILE) then
	getgenv().catalyst_telemetry = readfile(FILE) == "true"
	getgenv().catalyst_telemetry_finished = true
	return
end

if not isfolder(FOLDER) then
	makefolder(FOLDER)
end

local RED = Color3.fromRGB(220, 38, 52)
local RED_LIGHT = Color3.fromRGB(255, 82, 94)
local RED_DARK = Color3.fromRGB(120, 18, 28)

local SECTIONS = {
	{
		heading = "INFORMATION COLLECTED",
		body = "• Roblox username\n• Game name, Place ID, and Server Job ID\n• Catalyst version and assigned role\n• Script executor and device platform\n• Roblox account age\n• Network ping and client FPS\n• Session duration",
	},
	{
		heading = "HOW IT WORKS",
		body = "When enabled, Catalyst sends an execution event when your script runs and periodic heartbeat updates approximately every 5 minutes.\n\nThis data powers execution history, session activity, and performance statistics through the Catalyst dashboard and supported Discord integrations.",
	},
	{
		heading = "WHO CAN SEE IT",
		callout = true,
		body = "Your stats are looked up by Roblox username. Anyone who knows your username can view your telemetry through the Catalyst Discord bot in the server or through the website dashboard. No login is required to look up a username.",
	},
	{
		heading = "YOUR CHOICE",
		body = "Telemetry is entirely optional. Turning it on permits the collection and transmission of the information listed above. Turning it off prevents telemetry from being sent.\n\nYou can use Catalyst regardless of your choice.",
	},
}

local function tween(obj, time, props, style, dir)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local ICON = ""
pcall(function()
	if not isfile(LOGO) then
		writefile(LOGO, game:HttpGet("https://raw.githubusercontent.com/luvondiscord/CatalystRBX/main/Logo.png"))
	end
	ICON = getcustomasset(LOGO)
end)

local parent
pcall(function()
	parent = gethui and gethui()
end)
parent = parent or game:GetService("CoreGui")

local old = parent:FindFirstChild("CatalystTelemetry")
if old then
	old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "CatalystTelemetry"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local card = Instance.new("CanvasGroup")
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromOffset(460, 580)
card.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
card.BorderSizePixel = 0
card.GroupTransparency = 1
card.Parent = gui

local scale = Instance.new("UIScale")
scale.Scale = 0.92
scale.Parent = card

Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1.5
stroke.Color = Color3.new(1, 1, 1)
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = card

local strokeGradient = Instance.new("UIGradient")
strokeGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 34)),
	ColorSequenceKeypoint.new(0.5, RED),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 30, 34)),
})
strokeGradient.Parent = stroke

local glow = Instance.new("Frame")
glow.Size = UDim2.fromScale(1, 1)
glow.BackgroundColor3 = RED
glow.BorderSizePixel = 0
glow.Parent = card

local glowGradient = Instance.new("UIGradient")
glowGradient.Rotation = 90
glowGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.86),
	NumberSequenceKeypoint.new(0.4, 1),
	NumberSequenceKeypoint.new(1, 1),
})
glowGradient.Parent = glow

local mark
if ICON ~= "" then
	mark = Instance.new("ImageLabel")
	mark.Image = ICON
	mark.BackgroundTransparency = 1
	mark.Size = UDim2.fromOffset(40, 40)
else
	mark = Instance.new("Frame")
	mark.Size = UDim2.fromOffset(22, 22)
	mark.Rotation = 45
	mark.BackgroundColor3 = RED
	mark.BorderSizePixel = 0
	Instance.new("UICorner", mark).CornerRadius = UDim.new(0, 5)
end
mark.AnchorPoint = Vector2.new(0.5, 0.5)
mark.Position = UDim2.new(0.5, 0, 0, 38)
mark.Parent = card

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.AnchorPoint = Vector2.new(0.5, 0)
title.Position = UDim2.new(0.5, 0, 0, 66)
title.Size = UDim2.new(1, 0, 0, 26)
title.Font = Enum.Font.GothamBold
title.Text = "C  A  T  A  L  Y  S  T"
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(240, 240, 244)
title.Parent = card

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.AnchorPoint = Vector2.new(0.5, 0)
subtitle.Position = UDim2.new(0.5, 0, 0, 94)
subtitle.Size = UDim2.new(1, 0, 0, 18)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Telemetry & Privacy"
subtitle.TextSize = 13
subtitle.TextColor3 = RED_LIGHT
subtitle.Parent = card

local divider = Instance.new("Frame")
divider.Position = UDim2.new(0, 28, 0, 124)
divider.Size = UDim2.new(1, -56, 0, 1)
divider.BackgroundColor3 = Color3.new(1, 1, 1)
divider.BorderSizePixel = 0
divider.Parent = card

local dividerGradient = Instance.new("UIGradient")
dividerGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, RED_DARK),
	ColorSequenceKeypoint.new(0.5, RED_LIGHT),
	ColorSequenceKeypoint.new(1, RED_DARK),
})
dividerGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.5, 0.2),
	NumberSequenceKeypoint.new(1, 1),
})
dividerGradient.Parent = divider

local scroller = Instance.new("ScrollingFrame")
scroller.BackgroundTransparency = 1
scroller.BorderSizePixel = 0
scroller.Position = UDim2.new(0, 28, 0, 138)
scroller.Size = UDim2.new(1, -56, 0, 350)
scroller.CanvasSize = UDim2.fromOffset(0, 0)
scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroller.ScrollBarThickness = 3
scroller.ScrollBarImageColor3 = RED
scroller.ScrollingDirection = Enum.ScrollingDirection.Y
scroller.Parent = card

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 16)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroller

local scrollPad = Instance.new("UIPadding")
scrollPad.PaddingRight = UDim.new(0, 12)
scrollPad.Parent = scroller

local function text(parentObj, content, size, color, font, order)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.Size = UDim2.new(1, 0, 0, 0)
	label.Font = font
	label.Text = content
	label.TextSize = size
	label.TextColor3 = color
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.LineHeight = 1.2
	label.LayoutOrder = order or 0
	label.Parent = parentObj
	return label
end

for i, section in ipairs(SECTIONS) do
	local block = Instance.new("Frame")
	block.BackgroundTransparency = 1
	block.AutomaticSize = Enum.AutomaticSize.Y
	block.Size = UDim2.new(1, 0, 0, 0)
	block.LayoutOrder = i
	block.Parent = scroller

	local blockLayout = Instance.new("UIListLayout")
	blockLayout.Padding = UDim.new(0, 6)
	blockLayout.SortOrder = Enum.SortOrder.LayoutOrder
	blockLayout.Parent = block

	text(block, section.heading, 12, RED_LIGHT, Enum.Font.GothamBold, 1)

	if section.callout then
		local box = Instance.new("Frame")
		box.AutomaticSize = Enum.AutomaticSize.Y
		box.Size = UDim2.new(1, 0, 0, 0)
		box.BackgroundColor3 = RED
		box.BackgroundTransparency = 0.88
		box.BorderSizePixel = 0
		box.LayoutOrder = 2
		box.Parent = block
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

		local boxStroke = Instance.new("UIStroke")
		boxStroke.Color = RED
		boxStroke.Transparency = 0.55
		boxStroke.Thickness = 1
		boxStroke.Parent = box

		local boxPad = Instance.new("UIPadding")
		boxPad.PaddingTop = UDim.new(0, 10)
		boxPad.PaddingBottom = UDim.new(0, 10)
		boxPad.PaddingLeft = UDim.new(0, 12)
		boxPad.PaddingRight = UDim.new(0, 12)
		boxPad.Parent = box

		text(box, section.body, 13, Color3.fromRGB(235, 235, 240), Enum.Font.Gotham, 1)
	else
		text(block, section.body, 13, Color3.fromRGB(150, 150, 158), Enum.Font.Gotham, 2)
	end
end

local function button(label, primary, xScale, xOffset)
	local b = Instance.new("TextButton")
	b.AutoButtonColor = false
	b.AnchorPoint = Vector2.new(0, 1)
	b.Position = UDim2.new(xScale, xOffset, 1, -24)
	b.Size = UDim2.new(0.5, -34, 0, 42)
	b.BackgroundColor3 = primary and Color3.new(1, 1, 1) or Color3.fromRGB(24, 24, 28)
	b.BorderSizePixel = 0
	b.Text = ""
	b.Parent = card
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Font = Enum.Font.GothamBold
	text.Text = label
	text.TextSize = 14
	text.TextColor3 = primary and Color3.new(1, 1, 1) or Color3.fromRGB(190, 190, 198)
	text.Parent = b

	if primary then
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(RED_DARK, RED_LIGHT)
		g.Parent = b
	else
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(48, 48, 54)
		s.Thickness = 1
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = b
	end

	b.MouseEnter:Connect(function()
		tween(b, 0.2, { Size = UDim2.new(0.5, -30, 0, 44) })
		if not primary then
			tween(b, 0.2, { BackgroundColor3 = Color3.fromRGB(34, 34, 40) })
			tween(text, 0.2, { TextColor3 = Color3.new(1, 1, 1) })
		end
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.2, { Size = UDim2.new(0.5, -34, 0, 42) })
		if not primary then
			tween(b, 0.2, { BackgroundColor3 = Color3.fromRGB(24, 24, 28) })
			tween(text, 0.2, { TextColor3 = Color3.fromRGB(190, 190, 198) })
		end
	end)
	return b
end

local turnOn = button("Turn On", true, 0, 28)
local turnOff = button("Turn Off", false, 0.5, 6)

local conn = RunService.Heartbeat:Connect(function(dt)
	strokeGradient.Rotation = (strokeGradient.Rotation + dt * 80) % 360
end)

local choice = nil
turnOn.MouseButton1Click:Connect(function()
	if choice == nil then
		choice = true
	end
end)
turnOff.MouseButton1Click:Connect(function()
	if choice == nil then
		choice = false
	end
end)

tween(card, 0.6, { GroupTransparency = 0 })
tween(scale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)

while choice == nil do
	task.wait(0.05)
end

pcall(writefile, FILE, tostring(choice))

getgenv().catalyst_telemetry = choice
getgenv().catalyst_telemetry_finished = true

tween(card, 0.4, { GroupTransparency = 1 })
tween(scale, 0.4, { Scale = 1.05 })
task.wait(0.45)

conn:Disconnect()
gui:Destroy()
