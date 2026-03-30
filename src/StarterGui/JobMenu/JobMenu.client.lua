--[[
    JOB MENU CONTROLLER (CLIENT-SIDE)
    Handles command detection and managing the job selection UI.
    Location: src/StarterGui/JobMenu/JobMenu.client.lua
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JobUI = require(script.Parent.Components.JobUI)
local JobEvent = ReplicatedStorage:WaitForChild("JobEvent")

local player = Players.LocalPlayer

-- INITIALIZE UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RP_JobMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local menu = JobUI.new(screenGui, function(jobId)
    -- ACTION: Select job via RemoteEvent
    JobEvent:FireServer("JOIN", jobId)
    print("[HUD - JOB] Selecionado: " .. jobId)
end)

-- ADD JOBS (Start with Garbage)
menu:AddJob("garbage", "Lixeiro", "Colete lixo pela cidade e entregue para ganhar dinheiro.", "50")

-- COMMAND LISTENER: Just in case
player.Chatted:Connect(function(msg)
    if msg:lower() == "/empregos" then
        menu:Toggle(true)
    end
end)

-- LISTEN FOR SERVER OPEN REQUEST
JobEvent.OnClientEvent:Connect(function(action, data)
    if action == "OPEN_MENU" then
        menu:Toggle(true)
    end
end)

print("[JOB] Menu de Empregos carregado.")
