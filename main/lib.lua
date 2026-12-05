local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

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

local function initSnow(canvas, screen, bind)
	local flakes = {}
	local maxFlakes = 38
	local radius = 84
	local softCore = 18
	local stiffness = 5.0
	local damping = 5.6
	local repelAccel = 340
	local wakeFactor = 0.55

	for i = 1, maxFlakes do
		local depth = math.random()
		local size = math.floor(2 + depth * 3 + 0.5)
		local baseX = math.random(4, 96) / 100
		local startY = math.random(0, 100) / 100
		local baseTransparency = 0.72 - depth * 0.38

		local flake = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = theme.snowColor,
			BackgroundTransparency = baseTransparency,
			Position = UDim2.fromScale(baseX, startY),
			ZIndex = 1,
			Parent = canvas
		})
		round(flake, 10)

		table.insert(flakes, {
			gui = flake,
			depth = depth,
			baseTransparency = baseTransparency,
			speed = 0.065 + depth * 0.095,
			swaySpeed = 0.8 + math.random() * 1.4,
			swayWidth = 0.006 + depth * 0.009,
			baseX = baseX,
			y = startY,
			ox = 0,
			oy = 0,
			vx = 0,
			vy = 0,
			seed = math.random() * math.pi * 2
		})
	end

	local smoothMx, smoothMy = nil, nil
	local mouseVx, mouseVy = 0, 0
	local wasNear = false

	bind(RunService.RenderStepped, function(rawDt)
		if not canvas.Visible then
			wasNear = false
			return
		end

		local absSize = canvas.AbsoluteSize
		if absSize.X <= 0 or absSize.Y <= 0 then
			return
		end

		local dt = math.clamp(rawDt, 1e-4, 0.05)
		local t = os.clock()
		local absPos = canvas.AbsolutePosition

		local rawMouse = UserInputService:GetMouseLocation()
		if not screen.IgnoreGuiInset then
			local topLeftInset = GuiService:GetGuiInset()
			rawMouse = rawMouse - topLeftInset
		end

		local rawMx = rawMouse.X - absPos.X
		local rawMy = rawMouse.Y - absPos.Y
		local isNear = rawMx >= -radius and rawMx <= absSize.X + radius
			and rawMy >= -radius and rawMy <= absSize.Y + radius

		if isNear then
			if not wasNear or not smoothMx then
				smoothMx = rawMx
				smoothMy = rawMy
				mouseVx = 0
				mouseVy = 0
			else
				local prevMx, prevMy = smoothMx, smoothMy
				local mAlpha = 1 - math.exp(-22 * dt)
				smoothMx = smoothMx + (rawMx - smoothMx) * mAlpha
				smoothMy = smoothMy + (rawMy - smoothMy) * mAlpha

				local instVx = (smoothMx - prevMx) / dt
				local instVy = (smoothMy - prevMy) / dt
				local vAlpha = 1 - math.exp(-14 * dt)
				mouseVx = math.clamp(mouseVx + (instVx - mouseVx) * vAlpha, -650, 650)
				mouseVy = math.clamp(mouseVy + (instVy - mouseVy) * vAlpha, -650, 650)
			end
		else
			local vDecay = math.exp(-10 * dt)
			mouseVx = mouseVx * vDecay
			mouseVy = mouseVy * vDecay
		end
		wasNear = isNear

		local drag = math.exp(-damping * dt)
		local radiusSq = radius * radius
		local softSq = softCore * softCore

		for i, f in ipairs(flakes) do
			f.y = f.y + f.speed * dt
			if f.y > 1.05 then
				f.y = -0.05
				f.baseX = math.random(4, 96) / 100
				f.ox = 0
				f.oy = 0
				f.vx = 0
				f.vy = 0
			end

			local sway = math.sin(t * f.swaySpeed + f.seed) * f.swayWidth
			local natX = (f.baseX + sway) * absSize.X
			local natY = f.y * absSize.Y

			local forceX = 0
			local forceY = 0

			if isNear and smoothMx then
				local fx = natX + f.ox
				local fy = natY + f.oy
				local dx = fx - smoothMx
				local dy = fy - smoothMy
				local distSq = dx * dx + dy * dy

				if distSq < radiusSq then
					local dist = math.sqrt(distSq)
					local u = 1 - (dist / radius)
					local falloff = u * u * (3 - 2 * u)
					local invSoftDist = 1 / math.sqrt(distSq + softSq)
					local response = 0.7 + f.depth * 0.55

					local push = repelAccel * falloff * response
					forceX = (dx * invSoftDist) * push + mouseVx * wakeFactor * falloff * response
					forceY = (dy * invSoftDist) * push + mouseVy * wakeFactor * falloff * response
				end
			end

			local ax = -stiffness * f.ox + forceX
			local ay = -stiffness * f.oy + forceY

			f.vx = (f.vx + ax * dt) * drag
			f.vy = (f.vy + ay * dt) * drag
			f.ox = f.ox + f.vx * dt
			f.oy = f.oy + f.vy * dt

			local finalX = (natX + f.ox) / absSize.X
			local finalY = (natY + f.oy) / absSize.Y

			f.gui.Position = UDim2.fromScale(finalX, finalY)

			local edgeFade = 1
			if finalY < 0.08 then
				edgeFade = math.clamp((finalY + 0.04) / 0.12, 0, 1)
			elseif finalY > 0.90 then
				edgeFade = math.clamp((1.04 - finalY) / 0.14, 0, 1)
			end
			f.gui.BackgroundTransparency = 1 - (1 - f.baseTransparency) * edgeFade
		end
	end)

	return flakes
end

function crescens:CreateWindow(titleText)
	titleText = tostring(titleText or "Crescens")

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

	local fullSize = UDim2.fromOffset(530, 370)
	local collapsedSize = UDim2.fromOffset(530, 36)

	local main = create("Frame", {
		Name = "main",
		Size = fullSize,
		Position = UDim2.new(0.5, -265, 0.5, -185),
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

	local flakes = initSnow(snowBox, screen, bind)

	local header = create("Frame", {
		Name = "header",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = theme.header,
		ZIndex = 2,
		Parent = main
	})
	round(header, 10)

	local headerBottomFix = create("Frame", {
		Position = UDim2.new(0, 0, 1, -12),
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundColor3 = theme.header,
		ZIndex = 2,
		Parent = header
	})

	local headerLine = create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = theme.border,
		ZIndex = 3,
		Parent = header
	})

	create("ImageLabel", {
		Position = UDim2.fromOffset(9, 9),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Image = "rbxassetid://132049320741473",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 3,
		Parent = header
	})

	create("TextLabel", {
		Position = UDim2.fromOffset(33, 8),
		Size = UDim2.new(1, -74, 0, 20),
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

	local body = create("Frame", {
		Name = "body",
		Position = UDim2.new(0, 0, 0, 36),
		Size = UDim2.new(1, 0, 1, -36),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = main
	})

	local sidebar = create("Frame", {
		Name = "sidebar",
		Size = UDim2.new(0, 134, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = body
	})

	create("Frame", {
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = theme.border,
		ZIndex = 3,
		Parent = sidebar
	})

	local sidebarList = create("ScrollingFrame", {
		Size = UDim2.new(1, -1, 1, 0),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ZIndex = 3,
		Parent = sidebar
	})

	create("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 10),
		Parent = sidebarList
	})

	create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = sidebarList
	})

	local pagesContainer = create("Frame", {
		Name = "pages",
		Position = UDim2.new(0, 134, 0, 0),
		Size = UDim2.new(1, -134, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = body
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
			body.Visible = false
			snowBox.Visible = false
			headerBottomFix.Visible = false
			headerLine.Visible = false
			tween(main, 0.2, { Size = collapsedSize })
		else
			body.Visible = true
			snowBox.Visible = true
			headerBottomFix.Visible = true
			headerLine.Visible = true
			tween(main, 0.2, { Size = fullSize })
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

	local tabs = {}
	local activeTab = nil
	local defaultTab = nil

	screen.Destroying:Connect(function()
		for i, conn in ipairs(connections) do
			conn:Disconnect()
		end
		table.clear(connections)
		table.clear(flakes)
		table.clear(tabs)
	end)

	local function selectTab(target)
		activeTab = target
		for i, item in ipairs(tabs) do
			local isTarget = item == target
			item.page.Visible = isTarget
			tween(item.btn, 0.15, {
				BackgroundTransparency = isTarget and 0.15 or 1
			})
			tween(item.stroke, 0.15, {
				Transparency = isTarget and 0 or 1,
				Color = isTarget and theme.border or theme.border
			})
			tween(item.indicator, 0.15, {
				BackgroundTransparency = isTarget and 0 or 1
			})
			tween(item.label, 0.15, {
				TextColor3 = isTarget and theme.text or theme.textMuted
			})
		end
	end

	local function attachControls(targetObj, page)
		function targetObj:CreateButton(name, callback)
			local btn = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundColor3 = theme.card,
				BackgroundTransparency = 0.2,
				Font = Enum.Font.GothamMedium,
				Text = tostring(name or "button"),
				TextColor3 = theme.text,
				TextSize = 12,
				AutoButtonColor = false,
				Parent = page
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

		function targetObj:CreateSlider(name, min, max, default, callback)
			min = min or 0
			max = max or 100
			local range = (max - min) ~= 0 and (max - min) or 1
			local current = math.clamp(default or min, min, max)
			local initialPct = (current - min) / range

			local card = create("Frame", {
				Size = UDim2.new(1, 0, 0, 48),
				BackgroundColor3 = theme.card,
				BackgroundTransparency = 0.2,
				Parent = page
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
					page.ScrollingEnabled = false
					tween(knob, 0.12, { Size = UDim2.fromOffset(13, 13) })
					tween(s, 0.12, { Color = theme.accent })
					updateFromInput(input)
				end
			end)

			bind(UserInputService.InputEnded, function(input)
				if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					sliding = false
					page.ScrollingEnabled = true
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

		function targetObj:CreateToggle(name, default, callback)
			local state = default or false

			local btn = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundColor3 = theme.card,
				BackgroundTransparency = 0.2,
				Text = "",
				AutoButtonColor = false,
				Parent = page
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
	end

	local window = {}

	function window:CreateTab(tabName)
		local tabBtn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundColor3 = theme.card,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 3,
			Parent = sidebarList
		})
		round(tabBtn, 6)
		local tabStroke = stroke(tabBtn, theme.border, 1)

		local indicator = create("Frame", {
			Position = UDim2.new(0, 6, 0.5, -6),
			Size = UDim2.fromOffset(3, 12),
			BackgroundColor3 = theme.accent,
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = tabBtn
		})
		round(indicator, 2)

		local tabLabel = create("TextLabel", {
			Position = UDim2.new(0, 15, 0, 0),
			Size = UDim2.new(1, -20, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = tostring(tabName or "tab"),
			TextColor3 = theme.textMuted,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
			Parent = tabBtn
		})

		local page = create("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = theme.accent,
			ScrollBarImageTransparency = 0.4,
			Visible = false,
			ZIndex = 2,
			Parent = pagesContainer
		})

		create("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
			Parent = page
		})

		create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
			Parent = page
		})

		local entry = {
			btn = tabBtn,
			stroke = tabStroke,
			indicator = indicator,
			label = tabLabel,
			page = page
		}
		table.insert(tabs, entry)

		tabBtn.MouseEnter:Connect(function()
			if activeTab ~= entry then
				tween(tabBtn, 0.12, { BackgroundTransparency = 0.55 })
				tween(tabLabel, 0.12, { TextColor3 = theme.text })
			end
		end)

		tabBtn.MouseLeave:Connect(function()
			if activeTab ~= entry then
				tween(tabBtn, 0.12, { BackgroundTransparency = 1 })
				tween(tabLabel, 0.12, { TextColor3 = theme.textMuted })
			end
		end)

		tabBtn.Activated:Connect(function()
			selectTab(entry)
		end)

		if not activeTab then
			selectTab(entry)
		end

		local tabObj = {}
		attachControls(tabObj, page)
		return tabObj
	end

	local function ensureDefaultTab()
		if not defaultTab then
			defaultTab = window:CreateTab("main")
		end
		return defaultTab
	end

	function window:CreateButton(name, callback)
		return ensureDefaultTab():CreateButton(name, callback)
	end

	function window:CreateSlider(name, min, max, default, callback)
		return ensureDefaultTab():CreateSlider(name, min, max, default, callback)
	end

	function window:CreateToggle(name, default, callback)
		return ensureDefaultTab():CreateToggle(name, default, callback)
	end

	function window:Destroy()
		screen:Destroy()
	end

	return window
end

return crescens
