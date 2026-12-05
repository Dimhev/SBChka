local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer

local Combat = {}
local enabled = false
local hitboxSize = 10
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

local function step()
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

function Combat.SetEnabled(state)
	enabled = state and true or false
	if enabled then
		if not connection then
			connection = RunService.RenderStepped:Connect(step)
		end
	else
		if connection then
			connection:Disconnect()
			connection = nil
		end
		resetPlayers()
	end
end

function Combat.SetSize(size)
	hitboxSize = math.clamp(size or 10, 2, 15)
end

return Combat
