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

local function initSnow(canvas, getMouseState, bind)
	local flakes = {}
	local maxFlakes = 35
	local radius = 62
	local radiusSq = radius * radius

	for i = 1, maxFlakes do
		local size = math.random(2, 5)
		local baseX = math.random(3, 97) / 100
		local startY = math.random(0, 100) / 100
		local flake = create("Frame", {
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = theme.snowColor,
			BackgroundTransparency = math.random(35, 75) / 100,
			Position = UDim2.new(baseX, 0, startY, 0),
			ZIndex = 1,
			Parent = canvas
		})
		round(flake, 10)

		table.insert(flakes, {
			gui = flake,
			speed = math.random(25, 60) / 100,
			swaySpeed = math.random(1, 3),
			swayWidth = math.random(5, 14) / 1000,
			baseX = baseX,
			y = startY,
			pushX = 0,
			pushY = 0,
			seed = math.random() * 100
		})
	end

	bind(RunService.RenderStepped, function(dt)
		if not canvas.Visible then
			return
		end
		local t = os.clock()
		local damp = math.exp(-4.5 * dt)
		local mousePos, mouseInside = getMouseState()
		local absPos = canvas.AbsolutePosition
		local absSize = canvas.AbsoluteSize
		local canRepel = mouseInside and mousePos and absSize.X > 0 and absSize.Y > 0
		local mx = canRepel and (mousePos.X - absPos.X) or 0
		local my = canRepel and (mousePos.Y - absPos.Y) or 0

		for i, f in ipairs(flakes) do
			f.y = f.y + (f.speed * dt * 0.28)
			local sway = math.sin(t * f.swaySpeed + f.seed) * f.swayWidth

			if f.y > 1.03 then
				f.y = -0.04
				f.baseX = math.random(3, 97) / 100
				f.pushX = 0
				f.pushY = 0
			end

			if canRepel then
				local fx = (f.baseX + sway) * absSize.X + f.pushX
				local fy = f.y * absSize.Y + f.pushY
				local dx = fx - mx
				local dy = fy - my
				local distSq = dx * dx + dy * dy
				if distSq < radiusSq and distSq > 0.01 then
					local dist = math.sqrt(distSq)
					local force = 1 - (dist / radius)
					f.pushX = f.pushX + (dx / dist) * force * dt * 135
					f.pushY = f.pushY + (dy / dist) * force * dt * 135
				end
			end

			f.pushX = math.clamp(f.pushX * damp, -42, 42)
			f.pushY = math.clamp(f.pushY * damp, -42, 42)

			f.gui.Position = UDim2.new(
				math.clamp(f.baseX + sway, 0.02, 0.98),
				f.pushX,
				math.clamp(f.y, -0.05, 1.05),
				f.pushY
			)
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

	local mousePos = nil
	local mouseInside = false

	main.MouseEnter:Connect(function()
		mouseInside = true
	end)

	main.MouseLeave:Connect(function()
		mouseInside = false
	end)

	bind(UserInputService.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			mousePos = input.Position
		end
	end)

	local snowBox = create("Frame", {
		Name = "snowBox",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = main
	})

	local flakes = initSnow(snowBox, function()
		return mousePos, mouseInside
	end, bind)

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
