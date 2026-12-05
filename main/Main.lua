local Crescens = loadstring(game:HttpGet("https://raw.githubusercontent.com/Dimhev/SBChka/main/main/lib.lua"))()
local Combat = loadstring(game:HttpGet("https://raw.githubusercontent.com/Dimhev/SBChka/main/main/Modules/Combat.lua"))()

local Window = Crescens:CreateWindow()
local MainTab = Window:CreateTab("Main")
local CombatTab = Window:CreateTab("Combat")

MainTab:CreateButton("test", function()
	print("test norm")
end)

CombatTab:CreateToggle("Hitbox Expander", false, function(state)
	Combat.SetEnabled(state)
end)

CombatTab:CreateSlider("Hitbox Size", 2, 15, 10, function(val)
	Combat.SetSize(val)
end)
