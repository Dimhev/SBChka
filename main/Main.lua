local Crescens = loadstring(game:HttpGet("https://raw.githubusercontent.com/Dimhev/SBChka/main/main/lib.lua"))()

local Window = Crescens:CreateWindow()
local MainTab = Window:CreateTab("Main")

MainTab:CreateButton("Тест кнопка", function()
	print("🌙 Кнопка работает!")
end)
