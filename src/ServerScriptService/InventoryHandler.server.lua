--[[
    INVENTORY HANDLER (SERVER-SIDE)
    Processes item usage and updates player attributes (Stats).
    Location: src/ServerScriptService/InventoryHandler.server.lua
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InventoryEvent = ReplicatedStorage:WaitForChild("InventoryEvent")
local ItemModule = require(ReplicatedStorage.Modules.ItemModule)

InventoryEvent.OnServerEvent:Connect(function(player, action, itemId)
    if action == "USE" then
        local itemData = ItemModule.Get(itemId)
        if not itemData then return end
        
        print("[SERVER] Jogador " .. player.Name .. " usou: " .. itemData.Name)
        
        -- PROCESS EFFECTS
        if itemData.Type == "FOOD" then
            -- Logic to recover Hunger (Fome)
            -- Note: We'll update the client's attributes or values
            player:SetAttribute("Hunger", math.min((player:GetAttribute("Hunger") or 100) + 15, 100))
        elseif itemData.Type == "DRINK" then
            player:SetAttribute("Thirst", math.min((player:GetAttribute("Thirst") or 100) + 20, 100))
        end
        
        -- Feedback to player (Notification via HUD)
        -- We could trigger a client-side function if needed
    end
end)
