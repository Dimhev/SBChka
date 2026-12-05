local Crescens = loadstring(game:HttpGet("https://raw.githubusercontent.com/Dimhev/SBChka/main/main/lib.lua"))()

-- Создаем окно (название будет слева сверху)
local Window = Crescens:CreateWindow("crescens.vip")

-- Добавляем элементы
Window:CreateButton("Тест кнопка", function()
    print("🌙 Кнопка работает!")
end)

Window:CreateSlider("Скорость бега", 16, 120, 16, function(val)
    if game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid") then
        game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = val
    end
end)

Window:CreateToggle("Авто-прыжок", false, function(state)
    print("Чекбокс:", state)
end)
