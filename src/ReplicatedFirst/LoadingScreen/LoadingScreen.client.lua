--[[
    RP MUNDIAL - LOADING SCREEN (REPLICATED FIRST)
    Sleek, modern loading screen with preloading and tips.
    Location: src/ReplicatedFirst/LoadingScreen/LoadingScreen.client.lua
]]

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- CONFIG
local SERVER_NAME = "RP MUNDIAL"
local THEME_COLOR = Color3.fromRGB(0, 170, 255)
local TIPS = {
    "USE /ME E /DO PARA UMA MELHOR EXPERIÊNCIA DE ROLEPLAY.",
    "RESPEITE AS REGRAS DO SERVIDOR PARA EVITAR PUNIÇÕES.",
    "PRECISA DE AJUDA? USE O COMANDO /CALLADMIN.",
    "VOCÊ PODE ADQUIRIR VIP EM NOSSA LOJA OFICIAL.",
    "SIGA O NOSSO DISCORD PARA FICAR POR DENTRO DAS NOVIDADES."
}

-- REMOVE DEFAULT SCREEN
ReplicatedFirst:RemoveDefaultLoadingScreen()

-- UI CREATION
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LoadingScreen"
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 1000 -- Top of everything
screenGui.Parent = playerGui

local bg = Instance.new("Frame")
bg.Name = "Background"
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
bg.ZIndex = 1
bg.Parent = screenGui

-- Logo Centered
local logo = Instance.new("TextLabel")
logo.Name = "Logo"
logo.Text = SERVER_NAME
logo.Font = Enum.Font.GothamBlack
logo.TextColor3 = THEME_COLOR
logo.TextSize = 64
logo.Size = UDim2.fromOffset(400, 100)
logo.Position = UDim2.fromScale(0.5, 0.4)
logo.AnchorPoint = Vector2.new(0.5, 0.5)
logo.BackgroundTransparency = 1
logo.Parent = bg

-- Progress Bar Container
local barContainer = Instance.new("Frame")
barContainer.Name = "ProgressBarContainer"
barContainer.Size = UDim2.fromOffset(400, 6)
barContainer.Position = UDim2.fromScale(0.5, 0.55)
barContainer.AnchorPoint = Vector2.new(0.5, 0.5)
barContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
barContainer.BorderSizePixel = 0
barContainer.Parent = bg

local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0, 3)
barCorner.Parent = barContainer

local barFill = Instance.new("Frame")
barFill.Name = "Fill"
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = THEME_COLOR
barFill.BorderSizePixel = 0
barFill.Parent = barContainer

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 3)
fillCorner.Parent = barFill

local fillGlow = Instance.new("ImageLabel")
fillGlow.Name = "Glow"
fillGlow.BackgroundTransparency = 1
fillGlow.Image = "rbxassetid://6015520468" -- Glow texture
fillGlow.ImageColor3 = THEME_COLOR
fillGlow.Size = UDim2.new(1, 20, 1, 20)
fillGlow.Position = UDim2.fromOffset(-10, -10)
fillGlow.Parent = barFill

-- Loading Text
local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "Status"
statusLabel.Text = "CARREGANDO ASSETS..."
statusLabel.Font = Enum.Font.GothamMedium
statusLabel.TextColor3 = Color3.new(1, 1, 1)
statusLabel.TextSize = 14
statusLabel.Transparency = 0.5
statusLabel.Size = UDim2.fromOffset(400, 30)
statusLabel.Position = UDim2.fromScale(0.5, 0.58)
statusLabel.AnchorPoint = Vector2.new(0.5, 0.5)
statusLabel.BackgroundTransparency = 1
statusLabel.Parent = bg

-- Tips Label
local tipLabel = Instance.new("TextLabel")
tipLabel.Name = "Tip"
tipLabel.Text = "DICA: " .. TIPS[math.random(#TIPS)]
tipLabel.Font = Enum.Font.Gotham
tipLabel.TextColor3 = Color3.new(1, 1, 1)
tipLabel.TextSize = 12
tipLabel.Transparency = 0.2
tipLabel.Size = UDim2.fromOffset(600, 30)
tipLabel.Position = UDim2.new(0.5, 0, 1, -50)
tipLabel.AnchorPoint = Vector2.new(0.5, 0.5)
tipLabel.BackgroundTransparency = 1
tipLabel.Parent = bg

-- PRELOADING LOGIC
local assetsToLoad = game.Workspace:GetChildren() -- Simple example: Preload objects in Workspace
local totalAssets = #assetsToLoad
local loaded = 0

task.spawn(function()
    for i, asset in ipairs(assetsToLoad) do
        ContentProvider:PreloadAsync({asset})
        loaded = i
        local progress = loaded / totalAssets
        
        -- Smooth Fill
        TweenService:Create(barFill, TweenInfo.new(0.1), {Size = UDim2.fromScale(progress, 1)}):Play()
        statusLabel.Text = "CONFIGURANDO AMBIENTE: " .. math.floor(progress * 100) .. "%"
        task.wait(0.01)
    end
end)

-- Randomized Tips Animation
task.spawn(function()
    while screenGui.Parent do
        task.wait(5)
        TweenService:Create(tipLabel, TweenInfo.new(1), {TextTransparency = 1}):Play()
        task.wait(1)
        tipLabel.Text = "DICA: " .. TIPS[math.random(#TIPS)]
        TweenService:Create(tipLabel, TweenInfo.new(1), {TextTransparency = 0.2}):Play()
    end
end)

-- MINIMUM WAIT & EXIT
task.wait(3) -- Ensure at least 3 seconds for look/feel
if loaded < totalAssets then
    repeat task.wait(0.1) until loaded >= totalAssets
end

statusLabel.Text = "PRONTO PARA JOGAR!"
task.wait(1)

-- Fade Out
local fadeInfo = TweenInfo.new(1.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
TweenService:Create(logo, fadeInfo, {TextTransparency = 1}):Play()
TweenService:Create(bg, fadeInfo, {BackgroundTransparency = 1}):Play()
TweenService:Create(barContainer, fadeInfo, {BackgroundTransparency = 1}):Play()
TweenService:Create(barFill, fadeInfo, {BackgroundTransparency = 1}):Play()
TweenService:Create(statusLabel, fadeInfo, {TextTransparency = 1}):Play()
TweenService:Create(tipLabel, fadeInfo, {TextTransparency = 1}):Play()

task.wait(1.5)
screenGui:Destroy()

print("[LOADING] Sucesso. Entrando na Play Screen...")
