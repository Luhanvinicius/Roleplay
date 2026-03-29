--[[
    TAG HANDLER (CLIENT-SIDE)
    Displays player tags [Admin, Police, etc.] above heads with custom colors.
    Location: src/StarterPlayer/StarterPlayerScripts/TagHandler.client.lua
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Permissions = require(ReplicatedStorage.Modules.Permissions)

local function applyTag(player, char)
    local head = char:WaitForChild("Head")
    
    -- Cleanup Old Tag
    if head:FindFirstChild("HeadTag") then head.HeadTag:Destroy() end
    
    local mainTag = player:GetAttribute("MainTag") or "civil"
    local tagConfig = Permissions.Tags[mainTag] or {
        Prefix = "[" .. mainTag:upper() .. "]",
        Color = Color3.fromRGB(200, 200, 200)
    }
    
    local gui = Instance.new("BillboardGui")
    gui.Name = "HeadTag"
    gui.Size = UDim2.fromOffset(200, 50)
    gui.StudsOffset = Vector3.new(0, 2.5, 0)
    gui.AlwaysOnTop = true
    gui.Adornee = head
    gui.Parent = head
    
    local label = Instance.new("TextLabel")
    label.Text = tagConfig.Prefix .. " " .. player.Name
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBlack
    label.TextColor3 = tagConfig.Color
    label.TextSize = 14
    label.TextStrokeTransparency = 0 -- Strong outline
    label.TextStrokeColor3 = Color3.new(0,0,0)
    label.Parent = gui
end

-- LISTEN TO PLAYERS
local function onPlayerReady(player)
    player.CharacterAdded:Connect(function(char)
        task.wait(0.5) -- Ensure attributes loaded
        applyTag(player, char)
    end)
    if player.Character then applyTag(player, player.Character) end
    
    -- Update if attribute changes
    player:GetAttributeChangedSignal("MainTag"):Connect(function()
        if player.Character then applyTag(player, player.Character) end
    end)
end

Players.PlayerAdded:Connect(onPlayerReady)
for _, p in pairs(Players:GetPlayers()) do onPlayerReady(p) end

print("[TAG] Tag Handler iniciado.")
