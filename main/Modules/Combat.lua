local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer

local Combat = {}
local enabled = false
local hitboxSize = 9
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
					root.Massless = false
				end
			end)
		end
	end
end

local function step()
	local rainbow = Color3.fromHSV((os.clock() * 0.25) % 1, 0.8, 1)
	local targetSize = Vector3.new(hitboxSize, hitboxSize, hitboxSize)

	for i, v in ipairs(Players:GetPlayers()) do
		if v ~= localPlayer then
			pcall(function()
				local char = v.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChild("Humanoid")

				if root and hum then
					if hum.Sit then
						root.Size = Vector3.new(2, 2, 1)
						root.Transparency = 1
						root.Massless = false
					else
						if root.Size ~= targetSize then
							root.Size = targetSize
						end
						root.Massless = true
						root.CanCollide = false
						root.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0, 0, 100, 100)
						root.Transparency = 0.7
						root.Material = Enum.Material.Neon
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
	hitboxSize = math.clamp(size or 9, 2, 20)
end

return Combat
