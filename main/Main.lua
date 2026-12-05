local Win = Crescens:CreateWindow("crescens.vip")

-- Добавляем кнопку
Win:CreateButton("Нажми меня", function()
    print("🌙 Кнопка Crescens сработала!")
end)

-- Добавляем слайдер
Win:CreateSlider("WalkSpeed", 16, 150, 16, function(value)
    if game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid") then
        game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = value
    end
end)

-- Добавляем еще кнопку
Win:CreateButton("Ресет персонажа", function()
    game.Players.LocalPlayer.Character:BreakJoints()
end)
