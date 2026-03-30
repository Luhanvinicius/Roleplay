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

-- COORDINATE UI HELPER
local function showCordsUI(cords)
    local frame = Instance.new("Frame")
    frame.Name = "CordsPanel"
    frame.Size = UDim2.fromOffset(400, 200)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    frame.Parent = screenGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    Instance.new("UIStroke", frame).Color = Color3.new(1, 1, 1)
    
    local title = Instance.new("TextLabel")
    title.Text = "COPIAR COORDENADAS"
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Font = Enum.Font.GothamBold
    title.TextColor3 = Color3.new(1, 1, 1)
    title.BackgroundTransparency = 1
    title.Parent = frame
    
    local box = Instance.new("TextBox")
    box.Text = cords
    box.Size = UDim2.new(0.9, 0, 0, 60)
    box.Position = UDim2.fromScale(0.05, 0.45)
    box.Font = Enum.Font.Code
    box.TextColor3 = Color3.new(1, 1, 1)
    box.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    box.ClearTextOnFocus = false
    box.TextWrapped = true
    box.Parent = frame
    Instance.new("UICorner", box)
    
    local close = Instance.new("TextButton")
    close.Text = "FECHAR"
    close.Size = UDim2.fromOffset(100, 30)
    close.Position = UDim2.new(0.5, -50, 1, -40)
    close.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    close.TextColor3 = Color3.new(1, 1, 1)
    close.Font = Enum.Font.GothamBold
    close.Parent = frame
    Instance.new("UICorner", close)
    
    close.MouseButton1Click:Connect(function() frame:Destroy() end)
    
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    UserInputService.MouseIconEnabled = true
end

-- COMMAND LISTENER: /tags and /cords
player.Chatted:Connect(function(msg)
    print("!!! DEBUG: RECEBI CHAT NO CLIENTE: [" .. msg .. "]")
    local cmd = msg:lower()
    
    -- REMOVE SPACES FOR ACCURACY
    cmd = cmd:gsub("%s+", "")
    print("!!! DEBUG: COMANDO PROCESSADO: [" .. cmd .. "]")

    local tags = player:GetAttribute("Tags") or ""
    local hasAdmin = string.find(tags, "admin")
    
    print("!!! DEBUG: TAGS ATUAIS: [" .. tags .. "] | TEM ADMIN: " .. tostring(hasAdmin))

    if cmd == "/tags" then
        if hasAdmin then
            print("!!! DEBUG: ABRINDO PAINEL DE TAGS")
            tagPanel:Toggle(true)
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            UserInputService.MouseIconEnabled = true
        end
    elseif cmd == "/cords" or cmd == "/coords" then
        if hasAdmin then
            print("!!! DEBUG: PROCESSANDO COMANDO DE COORDENADAS")
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local pos = char.HumanoidRootPart.Position
                local cordsStr = string.format("X: %.2f, Y: %.2f, Z: %.2f", pos.X, pos.Y, pos.Z)
                print("!!! DEBUG: MOSTRANDO UI DE COORDENADAS: " .. cordsStr)
                showCordsUI(cordsStr)
            else
                print("!!! DEBUG: ERRO - PERSONAGEM OU HRT NÃO ENCONTRADOS")
            end
        end
    end
end)

print("[ADMIN] Gerenciador de Tags e Coordenadas carregado com DEBUG.")
