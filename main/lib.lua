local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local playerGui = lp:WaitForChild("PlayerGui")

local crescens = {}

local theme = {
	background = Color3.fromRGB(13, 14, 18),
	snowColor = Color3.fromRGB(220, 230, 255),
	header = Color3.fromRGB(18, 20, 26),
	card = Color3.fromRGB(22, 25, 33),
	border = Color3.fromRGB(38, 42, 56),
	accent = Color3.fromRGB(140, 170, 255),
	text = Color3.fromRGB(240, 240, 245),
	textMuted = Color3.fromRGB(140, 145, 160)
}

local function create(className, props)
	local inst = Instance.new(className)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
	end
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			inst[k] = v
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function round(parent, r)
	return create("UICorner", {
		CornerRadius = UDim.new(0, r or 6),
		Parent = parent
	})
end

local function stroke(parent, color, transparency)
	return create("UIStroke", {
		Color = color or theme.border,
		Thickness = 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent
	})
end

local function tween(obj, duration, props)
	local anim = TweenService:Create(obj, TweenInfo.new(duration or 0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	anim:Play()
	return anim
end

local function initSnow(canvas)
	local flakes = {}
	local maxFlakes = 35

	for i = 1, maxFlakes do
		local size = math.random(2, 5)
		local flake = create("Frame", {
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = theme.snowColor,
			BackgroundTransparency = math.random(35, 75) / 100,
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

	return RunService.RenderStepped:Connect(function(dt)
		if not canvas.Visible then
			return
		end
		local t = os.clock()
		for i, f in ipairs(flakes) do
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

function crescens:CreateWindow(titleText)
	titleText = tostring(titleText or "crescens")

	local existing = playerGui:FindFirstChild("crescensGui")
	if existing then
		existing:Destroy()
	end

	local connections = {}
	local function bind(signal, fn)
		local conn = signal:Connect(fn)
		table.insert(connections, conn)
		return conn
	end

	local screen = create("ScreenGui", {
		Name = "crescensGui",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui
	})

	local fullSize = UDim2.fromOffset(450, 360)
	local collapsedSize = UDim2.fromOffset(450, 36)

	local main = create("Frame", {
		Name = "main",
		Size = fullSize,
		Position = UDim2.new(0.5, -225, 0.5, -180),
		BackgroundColor3 = theme.background,
		ClipsDescendants = true,
		Parent = screen
	})
	round(main, 10)
	stroke(main)

	local snowBox = create("Frame", {
		Name = "snowBox",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = main
	})
	table.insert(connections, initSnow(snowBox))

	local header = create("Frame", {
		Name = "header",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = theme.header,
		ZIndex = 2,
		Parent = main
	})

	create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = theme.border,
		ZIndex = 3,
		Parent = header
	})

	create("ImageLabel", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Image = "rbxassetid://132049320741473",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 3,
		Parent = header
	})

	create("TextLabel", {
		Position = UDim2.fromOffset(31, 7),
		Size = UDim2.new(1, -72, 0, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = titleText,
		TextColor3 = theme.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
		Parent = header
	})

	local minBtn = create("TextButton", {
		Position = UDim2.new(1, -30, 0, 7),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = theme.card,
		BackgroundTransparency = 0.3,
		Font = Enum.Font.GothamBold,
		Text = "-",
		TextColor3 = theme.textMuted,
		TextSize = 14,
		AutoButtonColor = false,
		ZIndex = 3,
		Parent = header
	})
	round(minBtn, 6)
	local minStroke = stroke(minBtn)

	local content = create("ScrollingFrame", {
		Name = "content",
		Position = UDim2.new(0, 0, 0, 36),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme.accent,
		ScrollBarImageTransparency = 0.4,
		ZIndex = 2,
		Parent = main
	})

	create("UIPadding", {
		PaddingTop = UDim.new(0, 12),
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

	local minimized = false
	minBtn.MouseEnter:Connect(function()
		tween(minBtn, 0.15, { BackgroundColor3 = theme.border, TextColor3 = theme.text })
		tween(minStroke, 0.15, { Color = theme.accent })
	end)

	minBtn.MouseLeave:Connect(function()
		tween(minBtn, 0.15, { BackgroundColor3 = theme.card, TextColor3 = theme.textMuted })
		tween(minStroke, 0.15, { Color = theme.border })
	end)

	minBtn.Activated:Connect(function()
		minimized = not minimized
		minBtn.Text = minimized and "+" or "-"
		if minimized then
			content.Visible = false
			snowBox.Visible = false
			tween(main, 0.22, { Size = collapsedSize })
		else
			content.Visible = true
			snowBox.Visible = true
			tween(main, 0.22, { Size = fullSize })
		end
	end)

	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local p = input.Position
			local bp = minBtn.AbsolutePosition
			local bs = minBtn.AbsoluteSize
			if p.X >= bp.X and p.X <= bp.X + bs.X and p.Y >= bp.Y and p.Y <= bp.Y + bs.Y then
				return
			end
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end)

	bind(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	bind(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			tween(main, 0.08, {
				Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			})
		end
	end)

	screen.Destroying:Connect(function()
		for i, conn in ipairs(connections) do
			conn:Disconnect()
		end
	end)

	local window = {}

	function window:CreateButton(name, callback)
		local btn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = theme.card,
			BackgroundTransparency = 0.2,
			Font = Enum.Font.GothamMedium,
			Text = tostring(name or "button"),
			TextColor3 = theme.text,
			TextSize = 12,
			AutoButtonColor = false,
			Parent = content
		})
		round(btn, 6)
		local s = stroke(btn)

		btn.MouseEnter:Connect(function()
			tween(btn, 0.15, { BackgroundColor3 = theme.border, BackgroundTransparency = 0.1 })
			tween(s, 0.15, { Color = theme.accent })
		end)

		btn.MouseLeave:Connect(function()
			tween(btn, 0.15, { BackgroundColor3 = theme.card, BackgroundTransparency = 0.2 })
			tween(s, 0.15, { Color = theme.border })
		end)

		btn.MouseButton1Down:Connect(function()
			tween(btn, 0.08, { BackgroundTransparency = 0.35 })
		end)

		btn.Activated:Connect(function()
			tween(btn, 0.12, { BackgroundTransparency = 0.1 })
			if callback then
				pcall(callback)
			end
		end)

		return btn
	end

	function window:CreateSlider(name, min, max, default, callback)
		min = min or 0
		max = max or 100
		local range = (max - min) ~= 0 and (max - min) or 1
		local current = math.clamp(default or min, min, max)
		local initialPct = (current - min) / range

		local card = create("Frame", {
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = theme.card,
			BackgroundTransparency = 0.2,
			Parent = content
		})
		round(card, 6)
		local s = stroke(card)

		create("TextLabel", {
			Position = UDim2.new(0, 12, 0, 6),
			Size = UDim2.new(1, -60, 0, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = tostring(name or "slider"),
			TextColor3 = theme.text,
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
			TextColor3 = theme.textMuted,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = card
		})

		local bar = create("Frame", {
			Position = UDim2.new(0, 12, 0, 31),
			Size = UDim2.new(1, -24, 0, 5),
			BackgroundColor3 = theme.border,
			Parent = card
		})
		round(bar, 3)

		local fill = create("Frame", {
			Size = UDim2.fromScale(initialPct, 1),
			BackgroundColor3 = theme.accent,
			Parent = bar
		})
		round(fill, 3)

		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(initialPct, 0.5),
			Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = theme.text,
			ZIndex = 3,
			Parent = bar
		})
		round(knob, 10)

		local hit = create("TextButton", {
			Position = UDim2.new(0, 0, 0, 20),
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			Text = "",
			Parent = card
		})

		local function setValue(val, fireCallback)
			local clamped = math.clamp(math.floor(val + 0.5), min, max)
			local pct = (clamped - min) / range
			current = clamped
			valueLabel.Text = tostring(clamped)
			tween(fill, 0.08, { Size = UDim2.fromScale(pct, 1) })
			tween(knob, 0.08, { Position = UDim2.fromScale(pct, 0.5) })
			if fireCallback and callback then
				pcall(callback, clamped)
			end
		end

		local sliding = false
		local function updateFromInput(input)
			if bar.AbsoluteSize.X <= 0 then
				return
			end
			local pct = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			setValue(min + range * pct, true)
		end

		card.MouseEnter:Connect(function()
			tween(s, 0.15, { Color = theme.accent })
		end)

		card.MouseLeave:Connect(function()
			if not sliding then
				tween(s, 0.15, { Color = theme.border })
			end
		end)

		hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				content.ScrollingEnabled = false
				tween(knob, 0.12, { Size = UDim2.fromOffset(13, 13) })
				tween(s, 0.12, { Color = theme.accent })
				updateFromInput(input)
			end
		end)

		bind(UserInputService.InputEnded, function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				sliding = false
				content.ScrollingEnabled = true
				tween(knob, 0.12, { Size = UDim2.fromOffset(10, 10) })
				tween(s, 0.15, { Color = theme.border })
			end
		end)

		bind(UserInputService.InputChanged, function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromInput(input)
			end
		end)

		local sliderObj = {}
		function sliderObj:Set(val)
			setValue(val, true)
		end
		return sliderObj
	end

	function window:CreateToggle(name, default, callback)
		local state = default or false

		local btn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = theme.card,
			BackgroundTransparency = 0.2,
			Text = "",
			AutoButtonColor = false,
			Parent = content
		})
		round(btn, 6)
		local s = stroke(btn)

		create("TextLabel", {
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -60, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = tostring(name or "toggle"),
			TextColor3 = theme.text,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = btn
		})

		local switch = create("Frame", {
			Position = UDim2.new(1, -38, 0.5, -8),
			Size = UDim2.fromOffset(26, 16),
			BackgroundColor3 = state and theme.accent or theme.border,
			Parent = btn
		})
		round(switch, 8)

		local dot = create("Frame", {
			Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = theme.background,
			Parent = switch
		})
		round(dot, 6)

		local function setState(newState, fireCallback)
			state = newState and true or false
			tween(switch, 0.16, { BackgroundColor3 = state and theme.accent or theme.border })
			tween(dot, 0.16, { Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6) })
			if fireCallback and callback then
				pcall(callback, state)
			end
		end

		btn.MouseEnter:Connect(function()
			tween(btn, 0.15, { BackgroundColor3 = theme.border, BackgroundTransparency = 0.15 })
			tween(s, 0.15, { Color = theme.accent })
		end)

		btn.MouseLeave:Connect(function()
			tween(btn, 0.15, { BackgroundColor3 = theme.card, BackgroundTransparency = 0.2 })
			tween(s, 0.15, { Color = theme.border })
		end)

		btn.Activated:Connect(function()
			setState(not state, true)
		end)

		local toggleObj = {}
		function toggleObj:Set(newState)
			setState(newState, true)
		end
		return toggleObj
	end

	function window:Destroy()
		screen:Destroy()
	end

	return window
end

return crescens
