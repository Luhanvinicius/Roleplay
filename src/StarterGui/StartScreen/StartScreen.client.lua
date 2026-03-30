--[[
    RP MUNDIAL - PLAY SCREEN (V1.5.0 - Character Creation & Logic)
    Includes: Settings, Credits, Character Selection, and Full Creation Flow.
    Rojo Compatible: src/StarterGui/StartScreen/StartScreen.client.lua
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- CONFIGURAÇÃO PRINCIPAL
local VERSION = "v1.5.0"
local SERVER_NAME = "RP MUNDIAL"
local THEME_COLOR = Color3.fromRGB(0, 170, 255) 
local SECONDARY_COLOR = Color3.fromRGB(30, 30, 40)
local ACCENT_COLOR = Color3.fromRGB(240, 240, 240)
local BACKGROUND_COLOR = Color3.fromRGB(10, 10, 15)

-- SONS
local SOUND_HOVER = "rbxassetid://6895079853"
local SOUND_CLICK = "rbxassetid://130113322"
local MUSIC_ID = "rbxassetid://133498554139200" 

local bgMusic = Instance.new("Sound")
bgMusic.Name = "BackgroundMusic"
bgMusic.SoundId = MUSIC_ID
bgMusic.Volume = 0 
bgMusic.Looped = true
bgMusic.Parent = game:GetService("SoundService")

local musicOn = true
local function toggleMusic(enabled)
    musicOn = enabled
    if musicOn then
        bgMusic:Resume()
        TweenService:Create(bgMusic, TweenInfo.new(1), {Volume = 0.5}):Play()
    else
        TweenService:Create(bgMusic, TweenInfo.new(1), {Volume = 0}):Play()
        task.delay(1, function() if not musicOn then bgMusic:Pause() end end)
    end
end

-- UI ROOT
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StartScreen"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.Parent = script.Parent

-- Blur Effect
local blur = Instance.new("BlurEffect")
blur.Size = 24
blur.Enabled = true
blur.Parent = Lighting

-- Background Overlay
local bg = Instance.new("Frame")
bg.Name = "Background"
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = BACKGROUND_COLOR
bg.BackgroundTransparency = 0.3
bg.ZIndex = 1
bg.Parent = screenGui

local bgGradient = Instance.new("UIGradient")
bgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, BACKGROUND_COLOR),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 25, 35))
})
bgGradient.Rotation = 45
bgGradient.Parent = bg

-- HELPER: Play SFX
local function playSFX(id, volume)
    local sfx = Instance.new("Sound")
    sfx.SoundId = id
    sfx.Volume = volume or 0.5
    sfx.Parent = game:GetService("SoundService")
    sfx:Play()
    Debris:AddItem(sfx, 2)
end

-- HELPER: Create App Style Button
local function createStyledButton(name, text, size, color)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Text = text:upper()
    btn.Size = size
    btn.BackgroundColor3 = color or SECONDARY_COLOR
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextColor3 = ACCENT_COLOR
    btn.TextSize = 14
    btn.AutoButtonColor = false
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = THEME_COLOR
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Transparency = 0.8
    stroke.Parent = btn

    btn.MouseEnter:Connect(function()
        playSFX(SOUND_HOVER, 0.4)
        TweenService:Create(btn, TweenInfo.new(0.3), {
            BackgroundColor3 = btn.BackgroundColor3:Lerp(Color3.new(1,1,1), 0.1),
            Size = size + UDim2.fromOffset(8, 2)
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.3), {Transparency = 0.4}):Play()
    end)
    
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.3), {
            BackgroundColor3 = color or SECONDARY_COLOR,
            Size = size
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.3), {Transparency = 0.8}):Play()
    end)
    
    btn.MouseButton1Down:Connect(function()
        playSFX(SOUND_CLICK, 0.6)
    end)
    
    return btn
end

-- NAVIGATION HANDLER
local currentView = nil
local function switchView(target)
    if currentView == target then return end
    
    local animInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    
    local oldView = currentView
    if oldView then
        TweenService:Create(oldView, animInfo, {GroupTransparency = 1, Position = UDim2.fromScale(0.5, 0.6)}):Play()
        task.delay(0.5, function() 
            if oldView and oldView ~= currentView then oldView.Visible = false end 
        end)
    end
    
    currentView = target
    if target then
        target.Visible = true
        target.Position = UDim2.fromScale(0.5, 0.4)
        target.GroupTransparency = 1
        TweenService:Create(target, animInfo, {GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5)}):Play()
    end
end

-- ==========================================
-- VIEW: MAIN MENU
-- ==========================================
local menuView = Instance.new("CanvasGroup")
menuView.Name = "MenuView"
menuView.Size = UDim2.fromScale(1, 1)
menuView.BackgroundTransparency = 1
menuView.AnchorPoint = Vector2.new(0.5, 0.5)
menuView.Position = UDim2.fromScale(0.5, 0.5)
menuView.Parent = screenGui

local logo = Instance.new("TextLabel")
logo.Text = SERVER_NAME
logo.Font = Enum.Font.GothamBlack
logo.TextColor3 = THEME_COLOR
logo.TextSize = 64
logo.Size = UDim2.fromOffset(400, 80)
logo.Position = UDim2.fromScale(0.5, 0.2)
logo.AnchorPoint = Vector2.new(0.5, 0.5)
logo.BackgroundTransparency = 1
logo.Parent = menuView

local buttonsFrame = Instance.new("Frame")
buttonsFrame.Size = UDim2.fromOffset(300, 400)
buttonsFrame.Position = UDim2.fromScale(0.5, 0.55)
buttonsFrame.AnchorPoint = Vector2.new(0.5, 0.5)
buttonsFrame.BackgroundTransparency = 1
buttonsFrame.Parent = menuView

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 15)
list.HorizontalAlignment = Enum.HorizontalAlignment.Center
list.VerticalAlignment = Enum.VerticalAlignment.Center
list.Parent = buttonsFrame

local playBtn = createStyledButton("Play", "JOGAR", UDim2.fromOffset(280, 60), THEME_COLOR)
playBtn.TextSize = 22
playBtn.Parent = buttonsFrame

local settingsBtn = createStyledButton("Settings", "Configurações", UDim2.fromOffset(240, 45))
settingsBtn.Parent = buttonsFrame

local creditsBtn = createStyledButton("Credits", "Créditos", UDim2.fromOffset(240, 45))
creditsBtn.Parent = buttonsFrame

local exitBtn = createStyledButton("Exit", "Sair", UDim2.fromOffset(240, 45))
exitBtn.Parent = buttonsFrame

-- ==========================================
-- VIEW: SETTINGS
-- ==========================================
local settingsView = Instance.new("CanvasGroup")
settingsView.Name = "SettingsView"
settingsView.Size = UDim2.fromOffset(500, 400)
settingsView.AnchorPoint = Vector2.new(0.5, 0.5)
settingsView.Position = UDim2.fromScale(0.5, 0.6)
settingsView.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
settingsView.Visible = false
settingsView.Parent = screenGui
Instance.new("UICorner", settingsView).CornerRadius = UDim.new(0, 12)

local sTitle = Instance.new("TextLabel")
sTitle.Text = "CONFIGURAÇÕES"
sTitle.Font = Enum.Font.GothamBold
sTitle.TextSize = 24
sTitle.TextColor3 = THEME_COLOR
sTitle.Size = UDim2.new(1, 0, 0, 60)
sTitle.BackgroundTransparency = 1
sTitle.Parent = settingsView

local musicToggle = createStyledButton("MusicToggle", "Música: ON", UDim2.fromOffset(440, 50))
musicToggle.Position = UDim2.fromOffset(30, 100)
musicToggle.Parent = settingsView

local blurToggle = createStyledButton("BlurToggle", "Efeito Blur: ON", UDim2.fromOffset(440, 50))
blurToggle.Position = UDim2.fromOffset(30, 165)
blurToggle.Parent = settingsView

local backBtnS = createStyledButton("Back", "VOLTAR", UDim2.fromOffset(440, 50), Color3.fromRGB(80, 40, 40))
backBtnS.Position = UDim2.fromOffset(30, 320)
backBtnS.Parent = settingsView

musicToggle.MouseButton1Click:Connect(function()
    musicOn = not musicOn
    toggleMusic(musicOn)
    musicToggle.Text = "Música: " .. (musicOn and "ON" or "OFF")
    print("[SETTINGS] Música " .. (musicOn and "ativada" or "desativada"))
end)

backBtnS.MouseButton1Click:Connect(function() switchView(menuView) end)
blurToggle.MouseButton1Click:Connect(function()
    local blurOn = not blur.Enabled
    blur.Enabled = blurOn
    blurToggle.Text = "Efeito Blur: " .. (blurOn and "ON" or "OFF")
end)

-- ==========================================
-- VIEW: CREDITS
-- ==========================================
local creditsView = Instance.new("CanvasGroup")
creditsView.Name = "CreditsView"
creditsView.Size = UDim2.fromOffset(500, 300)
creditsView.AnchorPoint = Vector2.new(0.5, 0.5)
creditsView.Position = UDim2.fromScale(0.5, 0.6)
creditsView.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
creditsView.Visible = false
creditsView.Parent = screenGui
Instance.new("UICorner", creditsView).CornerRadius = UDim.new(0, 12)

local cTitle = Instance.new("TextLabel")
cTitle.Text = "CRÉDITOS"
cTitle.Font = Enum.Font.GothamBold
cTitle.TextSize = 24
cTitle.TextColor3 = THEME_COLOR
cTitle.Size = UDim2.new(1, 0, 0, 60)
cTitle.BackgroundTransparency = 1
cTitle.Parent = creditsView

local cContent = Instance.new("TextLabel")
cContent.Text = "Desenvolvido por: EQUIPE RP MUNDIAL\nDesign: Antigravity UI\nScripts: Luau Modernized\n\nObrigado por jogar!"
cContent.Font = Enum.Font.GothamMedium
cContent.TextSize = 16
cContent.TextColor3 = ACCENT_COLOR
cContent.Position = UDim2.fromOffset(30, 80)
cContent.Size = UDim2.new(1, -60, 0, 120)
cContent.BackgroundTransparency = 1
cContent.Parent = creditsView

local backBtnC = createStyledButton("Back", "VOLTAR", UDim2.fromOffset(440, 50), Color3.fromRGB(80, 40, 40))
backBtnC.Position = UDim2.fromOffset(30, 220)
backBtnC.Parent = creditsView
backBtnC.MouseButton1Click:Connect(function() switchView(menuView) end)

-- ==========================================
-- FINAL STARTUP
-- ==========================================
function startGame()
    local fadeTime = 1.5
    local info = TweenInfo.new(fadeTime, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    
    TweenService:Create(bgMusic, info, {Volume = 0}):Play()
    TweenService:Create(menuView, info, {GroupTransparency = 1}):Play()
    TweenService:Create(bg, info, {BackgroundTransparency = 1}):Play()
    TweenService:Create(blur, info, {Size = 0}):Play()
    
    task.wait(fadeTime)
    blur.Enabled = false
    
    if humanoid then humanoid.WalkSpeed = 16 humanoid.JumpPower = 50 end
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) -- Disable default backpack
    player:SetAttribute("InGame", true) -- Activate HUD and other game systems
    bgMusic:Destroy()
    screenGui:Destroy()
end

settingsBtn.MouseButton1Click:Connect(function() switchView(screenGui:FindFirstChild("SettingsView") or settingsView) end)
creditsBtn.MouseButton1Click:Connect(function() switchView(screenGui:FindFirstChild("CreditsView") or creditsView) end)
playBtn.MouseButton1Click:Connect(function() startGame() end)
exitBtn.MouseButton1Click:Connect(function() player:Kick("Saiu") end)

-- Initial State Locking
if humanoid then humanoid.WalkSpeed = 0 humanoid.JumpPower = 0 end
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)

-- WAIT FOR LOADING SCREEN
local playerGui = player:WaitForChild("PlayerGui")
local loadingScreen = playerGui:WaitForChild("LoadingScreen", 5) 

bg.BackgroundTransparency = 1
menuView.GroupTransparency = 1
blur.Size = 0

if loadingScreen then
    repeat task.wait(0.5) until not playerGui:FindFirstChild("LoadingScreen")
end

-- FADE IN ON START
TweenService:Create(bg, TweenInfo.new(1.5), {BackgroundTransparency = 0.3}):Play()
TweenService:Create(menuView, TweenInfo.new(1.5), {GroupTransparency = 0}):Play()
TweenService:Create(blur, TweenInfo.new(1.5), {Size = 24}):Play()
bgMusic:Play()
TweenService:Create(bgMusic, TweenInfo.new(3), {Volume = 0.5}):Play()
