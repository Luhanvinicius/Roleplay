--[[
    CHARACTER HANDLER (SERVER-SIDE)
    Roleplay character management - REMOVED AS PER REQUEST
    Location: src/ServerScriptService/CharacterHandler.server.lua
]]

local Players = game:GetService("Players")

print("[SERVER] Personagem Creation Logic Removida.")

Players.PlayerAdded:Connect(function(player)
    -- Default spawning handles this automatically in Roblox
    print("[SERVER] " .. player.Name .. " entrou no jogo.")
end)
