local royaleIds = {
    [9431156611] = true,
    [101960002094215] = true,
    [9426795465] = true
}

local isRoyale = royaleIds[game.PlaceId] or false
local mode = isRoyale and "Slap Royale" or "Slap Battles"

pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/NewNexer/NexerHub/refs/heads/main/SB/Modules/CleanClientAntiCheat.luau"))(mode)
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

CombatTab:CreateSlider("Hitbox Size", 2, 15, 8, function(val)
    Combat.SetSize(val)
end)

if not isRoyale then
    CombatTab:CreateToggle("Glove Expander", false, function(state)
        Combat.SetGloveEnabled(state)
    end)

    CombatTab:CreateSlider("Glove Scale", 1, 10, 1, function(val)
        Combat.SetGloveSize(val)
    end)
end
