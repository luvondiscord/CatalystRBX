local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local folder = "Catalyst"
local path = folder .. "/Logo.png"

if not isfolder(folder) then makefolder(folder) end
if not isfile(path) then
    writefile(path, game:HttpGet("https://raw.githubusercontent.com/luvondiscord/CatalystRBX/main/Logo.png"))
end

local ICON = getcustomasset(path)

local function useless() end

if isfile("Catalyst/skip_catalyst_loading") then
	getgenv().cacware_finishedloading = true
	return
end

local RED = Color3.fromRGB(220, 38, 52)
local RED_LIGHT = Color3.fromRGB(255, 82, 94)
local RED_DARK = Color3.fromRGB(120, 18, 28)

local STEPS = {
	{ "Initializing", 0.25, 0.6 },
	{ "Authenticating", 0.5, 0.7 },
	{ "Loading modules", 0.8, 0.8 },
	{ "Finalizing", 0.95, 0.5 },
}

local function tween(obj, time, props, style, dir)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local parent
pcall(function()
	parent = gethui and gethui()
end)
parent = parent or game:GetService("CoreGui")

local old = parent:FindFirstChild("CatalystLoader")
if old then
	old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "CatalystLoader"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local card = Instance.new("CanvasGroup")
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromOffset(400, 240)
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
	NumberSequenceKeypoint.new(0.55, 1),
	NumberSequenceKeypoint.new(1, 1),
})
glowGradient.Parent = glow

local mark
if ICON ~= "" then
	mark = Instance.new("ImageLabel")
	mark.Image = ICON
	mark.BackgroundTransparency = 1
	mark.Size = UDim2.fromOffset(46, 46)
	mark.ImageTransparency = 1
else
	mark = Instance.new("Frame")
	mark.Size = UDim2.fromOffset(26, 26)
	mark.Rotation = 45
	mark.BackgroundColor3 = RED
	mark.BackgroundTransparency = 1
	mark.BorderSizePixel = 0
	Instance.new("UICorner", mark).CornerRadius = UDim.new(0, 6)
end
mark.AnchorPoint = Vector2.new(0.5, 0.5)
mark.Position = UDim2.new(0.5, 0, 0, 48)
mark.Parent = card

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.AnchorPoint = Vector2.new(0.5, 0)
title.Position = UDim2.new(0.5, 0, 0, 82)
title.Size = UDim2.new(1, 0, 0, 30)
title.Font = Enum.Font.GothamBold
title.Text = "C  A  T  A  L  Y  S  T"
title.TextSize = 22
title.TextColor3 = Color3.fromRGB(240, 240, 244)
title.TextTransparency = 1
title.Parent = card

local tagRow = Instance.new("Frame")
tagRow.BackgroundTransparency = 1
tagRow.AnchorPoint = Vector2.new(0.5, 0)
tagRow.Position = UDim2.new(0.5, 0, 0, 120)
tagRow.Size = UDim2.new(1, 0, 0, 18)
tagRow.Parent = card

local tagLayout = Instance.new("UIListLayout")
tagLayout.FillDirection = Enum.FillDirection.Horizontal
tagLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tagLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tagLayout.Padding = UDim.new(0, 7)
tagLayout.Parent = tagRow

local words = {}
for i, word in ipairs({ "Swift.", "Precise.", "Refined." }) do
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.new(0, 0, 1, 0)
	label.Font = Enum.Font.Gotham
	label.Text = word
	label.TextSize = 13
	label.TextColor3 = RED_LIGHT
	label.TextTransparency = 1
	label.LayoutOrder = i
	label.Parent = tagRow
	words[i] = label
end

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Position = UDim2.new(0, 28, 0, 178)
status.Size = UDim2.new(0.6, 0, 0, 16)
status.Font = Enum.Font.Gotham
status.Text = ""
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextColor3 = Color3.fromRGB(130, 130, 138)
status.Parent = card

local percent = Instance.new("TextLabel")
percent.BackgroundTransparency = 1
percent.AnchorPoint = Vector2.new(1, 0)
percent.Position = UDim2.new(1, -28, 0, 178)
percent.Size = UDim2.new(0.3, 0, 0, 16)
percent.Font = Enum.Font.GothamBold
percent.Text = "0%"
percent.TextSize = 12
percent.TextXAlignment = Enum.TextXAlignment.Right
percent.TextColor3 = RED_LIGHT
percent.Parent = card

local track = Instance.new("Frame")
track.Position = UDim2.new(0, 28, 0, 202)
track.Size = UDim2.new(1, -56, 0, 4)
track.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
track.BorderSizePixel = 0
track.Parent = card
Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = Color3.new(1, 1, 1)
fill.BorderSizePixel = 0
fill.Parent = track
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local fillGradient = Instance.new("UIGradient")
fillGradient.Color = ColorSequence.new(RED_DARK, RED_LIGHT)
fillGradient.Parent = fill

local conn = RunService.Heartbeat:Connect(function(dt)
	strokeGradient.Rotation = (strokeGradient.Rotation + dt * 80) % 360
	local ratio = math.clamp(fill.AbsoluteSize.X / math.max(track.AbsoluteSize.X, 1), 0, 1)
	percent.Text = math.floor(ratio * 100 + 0.5) .. "%"
end)

local done = false
task.spawn(function()
	pcall(useless)
	done = true
end)

tween(card, 0.6, { GroupTransparency = 0 })
tween(scale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
task.wait(0.15)

if mark:IsA("ImageLabel") then
	tween(mark, 0.5, { ImageTransparency = 0 })
else
	tween(mark, 0.5, { BackgroundTransparency = 0 })
end
tween(title, 0.6, { TextTransparency = 0 })
task.wait(0.25)

for _, label in ipairs(words) do
	tween(label, 0.45, { TextTransparency = 0 })
	task.wait(0.22)
end

task.wait(0.1)
tween(status, 0.3, { TextTransparency = 0 })

for index, step in ipairs(STEPS) do
	status.Text = step[1]
	tween(fill, step[3], { Size = UDim2.fromScale(step[2], 1) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	task.wait(step[3] + 0.1)
	if index == #STEPS then
		while not done do
			task.wait(0.05)
		end
	end
end

status.Text = "Ready"
tween(fill, 0.4, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
task.wait(0.5)

getgenv().cacware_finishedloading = true

task.wait(0.25)
tween(card, 0.5, { GroupTransparency = 1 })
tween(scale, 0.5, { Scale = 1.06 })
task.wait(0.55)

conn:Disconnect()
gui:Destroy()
