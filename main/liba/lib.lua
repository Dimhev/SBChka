local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local PlayerGui = lp:WaitForChild("PlayerGui")

local Crescens = {}

local Theme = {
	Background = Color3.fromRGB(13, 14, 18),
	SnowColor  = Color3.fromRGB(220, 230, 255),
	Header     = Color3.fromRGB(18, 20, 26),
	Card       = Color3.fromRGB(22, 25, 33),
	Border     = Color3.fromRGB(38, 42, 56),
	Accent     = Color3.fromRGB(140, 170, 255), 
	Text       = Color3.fromRGB(240, 240, 245),
	TextMuted  = Color3.fromRGB(140, 145, 160)
}

local function create(className, props)
	local inst = Instance.new(className)
	inst.BorderSizePixel = 0
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	return inst
end

local function round(parent, r)
	return create("UICorner", { CornerRadius = UDim.new(0, r or 6), Parent = parent })
end

local function stroke(parent, color)
	return create("UIStroke", {
		Color = color or Theme.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent
	})
end

local function initSnow(canvas)
	local flakes = {}
	local maxFlakes = 35

	for i = 1, maxFlakes do
		local size = math.random(2, 5)
		local flake = create("Frame", {
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = Theme.SnowColor,
			BackgroundTransparency = math.random(30, 70) / 100,
			Position = UDim2.new(math.random(), 0, math.random(), 0),
			ZIndex = 1,
			Parent = canvas
		})
		round(flake, 10)

		table.insert(flakes, {
			gui = flake,
			speed = math.random(25, 60) / 100,
			swaySpeed = math.random(1, 3),
			swayWidth = math.random(5, 15) / 1000,
			baseX = flake.Position.X.Scale,
			y = flake.Position.Y.Scale,
			seed = math.random() * 100
		})
	end

	RunService.RenderStepped:Connect(function(dt)
		local t = os.clock()
		for _, f in ipairs(flakes) do
			f.y = f.y + (f.speed * dt * 0.3)
			local sway = math.sin(t * f.swaySpeed + f.seed) * f.swayWidth
			
			if f.y > 1.05 then
				f.y = -0.05
				f.baseX = math.random()
			end

			f.gui.Position = UDim2.new(math.clamp(f.baseX + sway, 0, 1), 0, f.y, 0)
		end
	end)
end

function Crescens:CreateWindow(titleText)
	titleText = titleText or "crescens"
	
	local screen = create("ScreenGui", {
		Name = "CrescensUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = PlayerGui
	})

	local main = create("Frame", {
		Name = "Main",
		Size = UDim2.fromOffset(450, 360),
		Position = UDim2.new(0.5, -225, 0.5, -180),
		BackgroundColor3 = Theme.Background,
		ClipsDescendants = true,
		Parent = screen
	})
	round(main, 10)
	stroke(main)

	local snowBox = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = main
	})
	initSnow(snowBox)

	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Theme.Header,
		ZIndex = 2,
		Parent = main
	})
	stroke(header)

	local title = create("TextLabel", {
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -28, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "🌙  " .. titleText,
		TextColor3 = Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = header
	})

	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	local content = create("ScrollingFrame", {
		Position = UDim2.new(0, 0, 0, 43),
		Size = UDim2.new(1, 0, 1, -43),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Border,
		ZIndex = 2,
		Parent = main
	})

	create("UIPadding", {
		PaddingTop = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, 14),
		Parent = content
	})

	create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = content
	})

	local Window = {}

	function Window:CreateButton(name, callback)
		local btn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 0.2,
			Font = Enum.Font.GothamMedium,
			Text = tostring(name or "Button"),
			TextColor3 = Theme.Text,
			TextSize = 12,
			AutoButtonColor = false,
			Parent = content
		})
		round(btn, 6)
		local s = stroke(btn)

		btn.MouseEnter:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Theme.Border}):Play()
			TweenService:Create(s, TweenInfo.new(0.15), {Color = Theme.Accent}):Play()
		end)

		btn.MouseLeave:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Theme.Card}):Play()
			TweenService:Create(s, TweenInfo.new(0.15), {Color = Theme.Border}):Play()
		end)

		btn.Activated:Connect(function()
			if callback then pcall(callback) end
		end)
	end

	function Window:CreateSlider(name, min, max, default, callback)
		min = min or 0
		max = max or 100
		local current = math.clamp(default or min, min, max)

		local card = create("Frame", {
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 0.2,
			Parent = content
		})
		round(card, 6)
		stroke(card)

		local title = create("TextLabel", {
			Position = UDim2.new(0, 12, 0, 6),
			Size = UDim2.new(1, -60, 0, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = tostring(name or "Slider"),
			TextColor3 = Theme.Text,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card
		})

		local valueLabel = create("TextLabel", {
			Position = UDim2.new(1, -50, 0, 6),
			Size = UDim2.new(0, 38, 0, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = tostring(current),
			TextColor3 = Theme.TextMuted,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = card
		})

		local bar = create("Frame", {
			Position = UDim2.new(0, 12, 0, 30),
			Size = UDim2.new(1, -24, 0, 5),
			BackgroundColor3 = Theme.Border,
			Parent = card
		})
		round(bar, 3)

		local fill = create("Frame", {
			Size = UDim2.fromScale((current - min) / (max - min), 1),
			BackgroundColor3 = Theme.Accent,
			Parent = bar
		})
		round(fill, 3)

		local hit = create("TextButton", {
			Position = UDim2.new(0, 0, 0, 20),
			Size = UDim2.new(1, 0, 0, 25),
			BackgroundTransparency = 1,
			Text = "",
			Parent = card
		})

		local sliding = false
		local function update(input)
			local pct = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			local val = math.floor(min + (max - min) * pct + 0.5)
			current = val
			valueLabel.Text = tostring(val)
			fill.Size = UDim2.fromScale(pct, 1)
			if callback then pcall(callback, val) end
		end

		hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				sliding = true
				content.ScrollingEnabled = false
				update(input)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				sliding = false
				content.ScrollingEnabled = true
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
				update(input)
			end
		end)
	end

	function Window:CreateToggle(name, default, callback)
		local state = default or false

		local btn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 0.2,
			Text = "",
			Parent = content
		})
		round(btn, 6)
		stroke(btn)

		local label = create("TextLabel", {
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -60, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = tostring(name),
			TextColor3 = Theme.Text,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = btn
		})

		local switch = create("Frame", {
			Position = UDim2.new(1, -38, 0.5, -8),
			Size = UDim2.fromOffset(26, 16),
			BackgroundColor3 = state and Theme.Accent or Theme.Border,
			Parent = btn
		})
		round(switch, 8)

		local dot = create("Frame", {
			Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = Theme.Background,
			Parent = switch
		})
		round(dot, 6)

		btn.Activated:Connect(function()
			state = not state
			TweenService:Create(switch, TweenInfo.new(0.14), { BackgroundColor3 = state and Theme.Accent or Theme.Border }):Play()
			TweenService:Create(dot, TweenInfo.new(0.14), { Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6) }):Play()
			if callback then pcall(callback, state) end
		end)
	end

	return Window
end

return Crescens
