--[[
    ADMIN PANEL (CLIENT-SIDE)
    UI for developer tools (Coordinate display).
    Location: src/StarterGui/AdminPanel/AdminPanel.client.lua
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminEvent = ReplicatedStorage:WaitForChild("AdminEvent")

local player = Players.LocalPlayer

local function createPanel(cords)
    local screenGui = player.PlayerGui:FindFirstChild("AdminPanel")
    if not screenGui then
        screenGui = Instance.new("ScreenGui")
        screenGui.Name = "AdminPanel"
        screenGui.Parent = player.PlayerGui
    end
    
    -- Main Frame
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(400, 200)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    frame.Parent = screenGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    Instance.new("UIStroke", frame).Color = Color3.new(1, 1, 1)
    
    local title = Instance.new("TextLabel")
    title.Text = "MENU DE COORDENADAS"
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Font = Enum.Font.GothamBold
    title.TextColor3 = Color3.new(1, 1, 1)
    title.BackgroundTransparency = 1
    title.Parent = frame
    
    local tip = Instance.new("TextLabel")
    tip.Text = "COPIE E ENVIE PARA O ANTIGRAVITY"
    tip.Size = UDim2.new(1, 0, 0, 20)
    tip.Position = UDim2.fromOffset(0, 40)
    tip.Font = Enum.Font.GothamMedium
    tip.TextColor3 = Color3.fromRGB(0, 170, 255)
    tip.TextSize = 12
    tip.BackgroundTransparency = 1
    tip.Parent = frame
    
    -- TextBox for Copying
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
    
    close.MouseButton1Click:Connect(function() 
        screenGui:Destroy() 
    end)
end

-- COMMAND LISTENER: /cords or /coords
player.Chatted:Connect(function(msg)
    local cmd = msg:lower()
    if cmd == "/cords" or cmd == "/coords" then
        local tags = player:GetAttribute("Tags") or ""
        
        if string.find(tags, "admin") then
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local pos = char.HumanoidRootPart.Position
                local cordsStr = string.format("X: %.2f, Y: %.2f, Z: %.2f", pos.X, pos.Y, pos.Z)
                createPanel(cordsStr)
                print("[ADMIN] Mostrando coordenadas.")
            end
        else
            print("[INFO] Você não tem permissão para usar /cords.")
        end
    end
end)

print("[ADMIN] Módulo de Coordenadas carregado para " .. player.Name .. ".")
