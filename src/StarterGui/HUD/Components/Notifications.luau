--[[
    NOTIFICATIONS COMPONENT (HUD V1.0)
    Handles a floating message queue at the top of the screen.
    Location: src/StarterGui/HUD/Components/Notifications.luau
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Notifications = {}

function Notifications.new(parent)
    local self = {}
    local container = Instance.new("Frame")
    container.Name = "NotificationsContainer"
    container.Size = UDim2.new(0.4, 0, 0.5, 0)
    container.Position = UDim2.new(0.5, 0, 0.05, 0)
    container.AnchorPoint = Vector2.new(0.5, 0)
    container.BackgroundTransparency = 1
    container.Parent = parent
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.VerticalAlignment = Enum.VerticalAlignment.Top
    layout.Parent = container

    function self:Notify(message, type, duration)
        duration = duration or 3
        local color = Color3.fromRGB(30,30,35)
        local accent = Color3.fromRGB(0, 170, 255)
        
        if type == "SUCCESS" then accent = Color3.fromRGB(0, 255, 120) 
        elseif type == "ERROR" then accent = Color3.fromRGB(255, 60, 60)
        elseif type == "WARNING" then accent = Color3.fromRGB(255, 200, 0) end

        local msgFrame = Instance.new("Frame")
        msgFrame.Name = "Notification"
        msgFrame.Size = UDim2.fromScale(0, 0) -- Starts small
        msgFrame.BackgroundColor3 = color
        msgFrame.BackgroundTransparency = 0.2
        msgFrame.Parent = container
        Instance.new("UICorner", msgFrame).CornerRadius = UDim.new(0, 6)
        
        local accentBar = Instance.new("Frame")
        accentBar.Size = UDim2.new(0, 4, 1, 0)
        accentBar.BackgroundColor3 = accent
        accentBar.BorderSizePixel = 0
        accentBar.Parent = msgFrame
        Instance.new("UICorner", accentBar).CornerRadius = UDim.new(0, 6)
        
        local label = Instance.new("TextLabel")
        label.Text = message:upper()
        label.Size = UDim2.new(1, -20, 1, 0)
        label.Position = UDim2.fromOffset(15, 0)
        label.Font = Enum.Font.GothamMedium
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextSize = 14
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.BackgroundTransparency = 1
        label.Parent = msgFrame

        -- ANIMATION
        msgFrame:TweenSize(UDim2.fromOffset(math.clamp(label.TextBounds.X + 40, 200, 400), 40), "Out", "Quart", 0.4, true)
        
        task.delay(duration, function()
            local fade = TweenService:Create(msgFrame, TweenInfo.new(1.5), {BackgroundTransparency = 1})
            local fadeTxt = TweenService:Create(label, TweenInfo.new(1.5), {TextTransparency = 1})
            local fadeAcc = TweenService:Create(accentBar, TweenInfo.new(1.5), {BackgroundTransparency = 1})
            
            fade:Play() fadeTxt:Play() fadeAcc:Play()
            task.wait(1.5)
            msgFrame:Destroy()
        end)
    end

    return self
end

return Notifications
