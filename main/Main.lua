pcall(function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/NewNexer/NexerHub/refs/heads/main/SB/Modules/CleanClientAntiCheat.luau"))()
end)

local Crescens = loadstring(game:HttpGet("https://raw.githubusercontent.com/Dimhev/SBChka/main/main/lib.lua"))()
local Combat = loadstring(game:HttpGet("https://raw.githubusercontent.com/Dimhev/SBChka/main/main/Modules/Combat.lua"))()

local Window = Crescens:CreateWindow("crescens.vip")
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

CombatTab:CreateToggle("Glove Expander", false, function(state)
	Combat.SetGloveEnabled(state)
end)

CombatTab:CreateSlider("Glove Scale", 1, 20, 1, function(val)
	Combat.SetGloveSize(val)
end)
