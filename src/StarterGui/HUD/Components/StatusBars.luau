--[[
    STATUS BARS COMPONENT (HUD V2.8 - FOOLPROOF ICONS)
    Circular status indicators with HIGH-QUALITY SYMBOLS (UTF-8).
    GUARANTEED TO SHOW ON ALL SYSTEMS WITHOUT LOADING.
    Location: src/StarterGui/HUD/Components/StatusBars.luau
]]

local TweenService = game:GetService("TweenService")

local StatusBars = {}

-- CONFIG
local COLORS = {
    Health = Color3.fromRGB(230, 60, 60),
    Armor = Color3.fromRGB(0, 150, 255),
    Hunger = Color3.fromRGB(255, 170, 0),
    Thirst = Color3.fromRGB(0, 180, 240),
    Stamina = Color3.fromRGB(255, 255, 255)
}

-- HIGH-QUALITY UTF-8 SYMBOLS (Professional RP Standard)
local ICONS = {
    Health = "❤",
    Armor = "🛡",
    Hunger = "🍴",
    Thirst = "💧",
    Stamina = "⚡"
}

function StatusBars.new(parent)
    local self = {}
    
    local container = Instance.new("Frame")
    container.Name = "StatusBarsContainer"
    container.Size = UDim2.fromOffset(300, 50)
    container.Position = UDim2.new(1, -40, 0, 40) -- TOP RIGHT
    container.AnchorPoint = Vector2.new(1, 0)
    container.BackgroundTransparency = 1
    container.Parent = parent
    
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right -- Align to Right
    layout.Padding = UDim.new(0, 12)
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.Parent = container

    local bars = {}

    local function createStatusCircle(name, color, symbol)
        local frame = Instance.new("Frame")
        frame.Name = name .. "Status"
        frame.Size = UDim2.fromOffset(42, 42)
        frame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
        frame.BackgroundTransparency = 0.4
        frame.Parent = container
        Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)
        
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 2.5
        stroke.Color = color
        stroke.Transparency = 0.5
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = frame
        
        -- Fill Frame
        local fill = Instance.new("Frame")
        fill.Name = "Fill"
        fill.Size = UDim2.fromScale(1, 1)
        fill.BackgroundColor3 = color
        fill.BackgroundTransparency = 0.6
        fill.ZIndex = 2
        fill.Parent = frame
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        -- Icon (Modern Text Symbols)
        local icon = Instance.new("TextLabel")
        icon.Name = "Icon"
        icon.Text = symbol
        icon.Size = UDim2.fromScale(0.8, 0.8)
        icon.Position = UDim2.fromScale(0.5, 0.5)
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        icon.Font = Enum.Font.GothamMedium
        icon.TextColor3 = Color3.new(1, 1, 1)
        icon.TextSize = 18 -- Bold and clean
        icon.BackgroundTransparency = 1
        icon.ZIndex = 10 
        icon.Parent = frame
        
        bars[name] = { Fill = fill, Stroke = stroke }
        return frame
    end

    createStatusCircle("Health", COLORS.Health, ICONS.Health)
    createStatusCircle("Armor", COLORS.Armor, ICONS.Armor)
    createStatusCircle("Hunger", COLORS.Hunger, ICONS.Hunger)
    createStatusCircle("Thirst", COLORS.Thirst, ICONS.Thirst)
    createStatusCircle("Stamina", COLORS.Stamina, ICONS.Stamina)

    function self:Update(name, percentage)
        local bar = bars[name]
        if bar then
            local p = math.clamp(percentage / 100, 0, 1)
            TweenService:Create(bar.Fill, TweenInfo.new(0.4), {BackgroundTransparency = 1 - (p * 0.7)}):Play()
            TweenService:Create(bar.Stroke, TweenInfo.new(0.4), {Transparency = 1 - p}):Play()
            
            -- BLINK ON CRITICAL
            if percentage < 20 then
                 bar.Stroke.Color = Color3.new(1,1,1)
                 task.delay(0.2, function() bar.Stroke.Color = COLORS[name] end)
            end
        end
    end

    return self
end

return StatusBars
