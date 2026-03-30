--[[
    JOB CONTROLLER (CLIENT-SIDE)
    Interaction points and player interface for jobs.
    Location: src/StarterPlayer/StarterPlayerScripts/JobController.client.lua
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JobEvent = ReplicatedStorage:WaitForChild("JobEvent")

local player = Players.LocalPlayer

local StarterGui = game:GetService("StarterGui")

-- Listen for Notifications from JobService
JobEvent.OnClientEvent:Connect(function(action, data)
    if action == "NOTIFY" then
        print("[HUD - JOB] " .. data.Text)
        
        -- High visibility core notification
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = "SISTEMA DE EMPREGO",
                Text = data.Text,
                Duration = 5,
                Button1 = "OK"
            })
        end)
    end
end)

print("[JOB] Cliente de mensagens iniciado (Com notificações Core).")
