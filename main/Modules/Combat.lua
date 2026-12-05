local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer

local Combat = {}
local enabled = false
local hitboxSize = 10
local gloveEnabled = false
local gloveScale = 1
local connection = nil

local function resetPlayers()
	for i, v in ipairs(Players:GetPlayers()) do
		if v ~= localPlayer then
			pcall(function()
				local char = v.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root then
					root.Size = Vector3.new(2, 2, 1)
					root.Transparency = 1
				end
			end)
		end
	end
end

local function restoreGlove(glove)
	local origSize = glove:GetAttribute("origSize")
	local origTrans = glove:GetAttribute("origTrans")
	if origSize then
		if glove.Size ~= origSize then
			glove.Size = origSize
		end
		if origTrans ~= nil and glove.Transparency ~= origTrans then
			glove.Transparency = origTrans
		end
		glove.Massless = false
	end
end

local function resetGlovesIn(container)
	if not container then
		return
	end
	for i, tool in ipairs(container:GetChildren()) do
		if tool:IsA("Tool") then
			local glove = tool:FindFirstChild("Glove")
			if glove and glove:IsA("BasePart") then
				restoreGlove(glove)
			end
		end
	end
end

local function resetAllGloves()
	resetGlovesIn(localPlayer.Character)
	resetGlovesIn(localPlayer:FindFirstChildOfClass("Backpack"))
end

local function stepHitbox()
	local rainbow = Color3.fromHSV((os.clock() * 0.08) % 1, 0.8, 1)
	local targetSize = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
	local defaultSize = Vector3.new(2, 2, 1)

	for i, v in ipairs(Players:GetPlayers()) do
		if v ~= localPlayer then
			pcall(function()
				local char = v.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChild("Humanoid")

				if root and hum then
					if hum.Sit then
						if root.Size ~= defaultSize then
							root.Size = defaultSize
							root.Transparency = 1
						end
					else
						if root.Size ~= targetSize then
							root.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 100, 100)
							root.Size = targetSize
							root.CanCollide = false
							root.Transparency = 0.85
							root.Material = Enum.Material.Neon
						end
						root.Color = rainbow
					end
				end
			end)
		end
	end
end

local function processGlovesIn(container)
	if not container then
		return
	end
	for i, tool in ipairs(container:GetChildren()) do
		if tool:IsA("Tool") then
			local glove = tool:FindFirstChild("Glove")
			if glove and glove:IsA("BasePart") then
				local origSize = glove:GetAttribute("origSize")
				if not origSize then
					origSize = glove.Size
					glove:SetAttribute("origSize", origSize)
					glove:SetAttribute("origTrans", glove.Transparency)
				end

				if gloveScale > 1 then
					local targetSize = origSize * gloveScale
					if glove.Size ~= targetSize then
						glove.Size = targetSize
					end
					glove.CanCollide = false
					glove.Massless = true
					glove.Transparency = 0.65
				else
					restoreGlove(glove)
				end
			end
		end
	end
end

local function stepGlove()
	processGlovesIn(localPlayer.Character)
	processGlovesIn(localPlayer:FindFirstChildOfClass("Backpack"))
end

local function step()
	if enabled then
		stepHitbox()
	end
	if gloveEnabled then
		stepGlove()
	end
end

local function updateConnection()
	if enabled or gloveEnabled then
		if not connection then
			connection = RunService.RenderStepped:Connect(step)
		end
	else
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end
end

function Combat.SetEnabled(state)
	enabled = state and true or false
	if not enabled then
		resetPlayers()
	end
	updateConnection()
end

function Combat.SetSize(size)
	hitboxSize = math.clamp(size or 10, 2, 15)
end

function Combat.SetGloveEnabled(state)
	gloveEnabled = state and true or false
	if not gloveEnabled then
		resetAllGloves()
	end
	updateConnection()
end

function Combat.SetGloveSize(scale)
	gloveScale = math.clamp(scale or 1, 1, 20)
end

return Combat
