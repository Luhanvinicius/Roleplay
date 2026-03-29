--[[
    PERMISSION PANEL CONTROLLER (V1.0)
    Handles command detection (/tags) and manages the admin interface.
    Location: src/StarterGui/PermissionPanel/PermissionPanel.client.lua
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local TagUI = require(script.Parent.Components.TagUI)
local PermissionEvent = ReplicatedStorage:WaitForChild("PermissionEvent")

local player = Players.LocalPlayer
local gui = script.Parent

-- INITIALIZE UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RP_PermissionPanel"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

local tagPanel = TagUI.new(screenGui, function(id, tag)
    -- ACTION: Request tag change from server
    PermissionEvent:FireServer("SET_TAG", {UserId = id, TagString = tag})
    print("[ADMIN] Solicitando Tag: " .. tag .. " para o UserID: " .. id)
end)

-- COMMAND LISTENER: /tags
player.Chatted:Connect(function(msg)
    if msg:lower() == "/tags" then
        -- Wait for tags to load if needed
        local tags = player:GetAttribute("Tags") or ""
        
        if string.find(tags, "admin") then
            tagPanel:Toggle(true)
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            UserInputService.MouseIconEnabled = true
        else
            print("[INFO] Você não tem permissão para usar /tags. Suas tags atuais: [" .. tags .. "]")
        end
    end
end)

print("[ADMIN] Gerenciador de Tags carregado.")
