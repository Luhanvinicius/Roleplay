--[[
    MAIN HUD CONTROLLER (V1.0)
    Integrates all HUD components and handles real-time player logic.
    Location: src/StarterGui/HUD/HUD.client.lua
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

-- COMPONENTS (Rojo should point these correctly)
-- Using require with script.Parent for clean modularization
local StatusBars = require(script.Parent.Components.StatusBars)
local Notifications = require(script.Parent.Components.Notifications)
local Info = require(script.Parent.Components.Info)

local player = Players.LocalPlayer
local gui = script.Parent

-- INITIALIZE UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RP_HUD"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- FORCE LAYERING
screenGui.Enabled = false -- Start Off
screenGui.Parent = player:WaitForChild("PlayerGui")

local status = StatusBars.new(screenGui)
local notify = Notifications.new(screenGui)
local info = Info.new(screenGui)

-- WAIT FOR GAME START (Force Off)
screenGui.Enabled = false

task.spawn(function()
    print("[HUD] Aguardando clique em 'JOGAR' para iniciar...")
    if not player:GetAttribute("InGame") then
        repeat task.wait(0.5) until player:GetAttribute("InGame") == true
    end
    
    -- SMALL DELAY FOR FADE
    task.wait(1.5)
    screenGui.Enabled = true
    print("[HUD] Sistema ativado após 'JOGAR'!")
    
    -- NOTIFICATION TEST (Initial Welcome - Moved here)
    task.delay(2, function()
        notify:Notify("BEM-VINDO, " .. player.Name:upper() .. "!", "SUCCESS")
        notify:Notify("SIGA AS REGRAS DO SERVIDOR.", "INFO")
    end)
end)

-- PLAYER STATUS VARIABLES
local hunger = player:GetAttribute("Hunger") or 100
local thirst = player:GetAttribute("Thirst") or 100
local stamina = 100
local maxStamina = 100
local job = player:GetAttribute("Job") or "Cidadão"

-- LOGIC: DECREASE STATUS OVER TIME
task.spawn(function()
    while true do
        task.wait(60) -- 1 minute
        hunger = math.max((player:GetAttribute("Hunger") or hunger) - 1, 0)
        thirst = math.max((player:GetAttribute("Thirst") or thirst) - 1.5, 0)
        
        player:SetAttribute("Hunger", hunger)
        player:SetAttribute("Thirst", thirst)
        
        if hunger < 20 then notify:Notify("VOCÊ ESTÁ COM FOME!", "WARNING") end
        if thirst < 20 then notify:Notify("VOCÊ ESTÁ COM SEDE!", "WARNING") end
        
        if hunger == 0 or thirst == 0 then
            local char = player.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.Health -= 5 -- Starving damage
            end
        end
    end
end)

-- LOGIC: STAMINA
RunService.Heartbeat:Connect(function(dt)
    local char = player.Character
    if not char then return end
    local humanoid = char:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local isSprinting = humanoid.MoveDirection.Magnitude > 0 and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
    
    if isSprinting and stamina > 0 then
        stamina = math.max(stamina - (20 * dt), 0)
        humanoid.WalkSpeed = 24
    else
        stamina = math.min(stamina + (10 * dt), maxStamina)
        if stamina < 5 then humanoid.WalkSpeed = 12 else humanoid.WalkSpeed = 16 end
    end
    
    -- Update HUD
    hunger = player:GetAttribute("Hunger") or hunger
    thirst = player:GetAttribute("Thirst") or thirst
    local armor = player:GetAttribute("Armor") or 0
    status:Update("Health", humanoid.Health)
    status:Update("Armor", armor)
    status:Update("Hunger", hunger)
    status:Update("Thirst", thirst)
    status:Update("Stamina", stamina)
end)

-- LOGIC: MONEY & INFO
local function updatePlayerInfo()
    local leaderstats = player:FindFirstChild("leaderstats")
    local cash = leaderstats and leaderstats:FindFirstChild("Dinheiro") and (leaderstats.Dinheiro.Value) or 0
    local bank = leaderstats and leaderstats:FindFirstChild("Banco") and (leaderstats.Banco.Value) or 0
    local currentJob = player:GetAttribute("Job") or "Cidadão"
    
    info:UpdatePlayer(player.Name, player.UserId, currentJob, cash, bank)
end

-- Update every 5 seconds or on attribute change
task.spawn(function()
    while true do
        updatePlayerInfo()
        
        -- Get real-time game hour
        local hour = math.floor(Lighting.ClockTime)
        local minute = math.floor((Lighting.ClockTime - hour) * 60)
        local timeStr = string.format("%02d:%02d", hour, minute)
        
        info:UpdateLocation("SAN ANDREAS", "RUA DOS ALFACE", timeStr)
        
        task.wait(5)
    end
end)

-- HUD Controller Ready
print("[HUD] Sistema iniciado e aguardando sessão ativa.")
