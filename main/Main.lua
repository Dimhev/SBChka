local Crescens = loadstring(game:HttpGet("https://raw.githubusercontent.com/Dimhev/SBChka/main/main/lib.lua"))()
local Combat = loadstring(game:HttpGet("https://raw.githubusercontent.com/Dimhev/SBChka/main/main/Modules/Combat.lua"))()

local Window = Crescens:CreateWindow()
local MainTab = Window:CreateTab("Main")
local CombatTab = Window:CreateTab("Combat")

MainTab:CreateButton("Тест кнопка", function()
	print("🌙 Кнопка работает!")
end)

CombatTab:CreateToggle("Hitbox Expander", false, function(state)
	Combat.SetEnabled(state)
end)

CombatTab:CreateSlider("Hitbox Size", 2, 20, 9, function(val)
	Combat.SetSize(val)
end)
