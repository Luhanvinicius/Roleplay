--[[
    INFO COMPONENT (HUD V2.5 - COMPLETE)
    Sleek top-left player card (Title, Job, Cash, Bank) and bottom-right location.
    Location: src/StarterGui/HUD/Components/Info.luau
]]

local Info = {}

function Info.new(parent)
    local self = {}
    
    -- TOP LEFT: Player Info Card
    -- Moved slightly down (65 instead of 40) to avoid Roblox UI overlap
    local playerFrame = Instance.new("Frame")
    playerFrame.Name = "PlayerInfo"
    playerFrame.Size = UDim2.fromOffset(280, 85)
    playerFrame.Position = UDim2.fromOffset(40, 65)
    playerFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    playerFrame.BackgroundTransparency = 0.5
    playerFrame.Parent = parent
    
    local iStroke = Instance.new("UIStroke")
    iStroke.Thickness = 1
    iStroke.Color = Color3.new(1, 1, 1)
    iStroke.Transparency = 0.8
    iStroke.Parent = playerFrame
    
    local iCorner = Instance.new("UICorner")
    iCorner.CornerRadius = UDim.new(0, 8)
    iCorner.Parent = playerFrame
    
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Name = "Name"
    nameLbl.Size = UDim2.new(1, -20, 0, 30)
    nameLbl.Position = UDim2.fromOffset(10, 5)
    nameLbl.Font = Enum.Font.GothamBlack
    nameLbl.TextColor3 = Color3.new(1, 1, 1)
    nameLbl.TextSize = 16
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.BackgroundTransparency = 1
    nameLbl.Parent = playerFrame
    
    local jobLbl = Instance.new("TextLabel")
    jobLbl.Name = "Job"
    jobLbl.Size = UDim2.new(1, -20, 0, 20)
    jobLbl.Position = UDim2.fromOffset(10, 32)
    jobLbl.Font = Enum.Font.GothamBold
    jobLbl.TextColor3 = Color3.fromRGB(0, 170, 255)
    jobLbl.TextSize = 12
    jobLbl.TextXAlignment = Enum.TextXAlignment.Left
    jobLbl.BackgroundTransparency = 1
    jobLbl.Parent = playerFrame
    
    local statsLbl = Instance.new("TextLabel")
    statsLbl.Name = "Stats"
    statsLbl.Size = UDim2.new(1, -20, 0, 20)
    statsLbl.Position = UDim2.fromOffset(10, 54)
    statsLbl.Font = Enum.Font.GothamMedium
    statsLbl.TextColor3 = Color3.new(1, 1, 1)
    statsLbl.TextSize = 12
    statsLbl.TextXAlignment = Enum.TextXAlignment.Left
    statsLbl.BackgroundTransparency = 1
    statsLbl.Parent = playerFrame
    
    -- BOTTOM RIGHT: Location
    local locFrame = Instance.new("Frame")
    locFrame.Name = "LocationInfo"
    locFrame.Size = UDim2.fromOffset(300, 50)
    locFrame.Position = UDim2.new(1, -40, 1, -40)
    locFrame.AnchorPoint = Vector2.new(1, 1)
    locFrame.BackgroundTransparency = 1
    locFrame.Parent = parent
    
    local cityLbl = Instance.new("TextLabel")
    cityLbl.Name = "City"
    cityLbl.Size = UDim2.new(1, 0, 0.5, 0)
    cityLbl.Font = Enum.Font.GothamBold
    cityLbl.TextColor3 = Color3.new(1, 1, 1)
    cityLbl.TextSize = 16
    cityLbl.TextXAlignment = Enum.TextXAlignment.Right
    cityLbl.BackgroundTransparency = 1
    cityLbl.Parent = locFrame
    
    local timeLbl = Instance.new("TextLabel")
    timeLbl.Name = "Time"
    timeLbl.Size = UDim2.new(1, 0, 0.5, 0)
    timeLbl.Position = UDim2.fromScale(0, 0.5)
    timeLbl.Font = Enum.Font.Gotham
    timeLbl.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    timeLbl.TextSize = 14
    timeLbl.TextXAlignment = Enum.TextXAlignment.Right
    timeLbl.BackgroundTransparency = 1
    timeLbl.Parent = locFrame

    function self:UpdatePlayer(name, id, job, cash, bank)
        nameLbl.Text = name:upper() .. " | ID " .. id
        jobLbl.Text = "EMPREGO: " .. job:upper()
        statsLbl.Text = "MOEDA: R$ " .. cash .. " | BANCO: R$ " .. bank
    end
    
    function self:UpdateLocation(city, street, timeStr)
        cityLbl.Text = city:upper() .. " (" .. street:upper() .. ")"
        timeLbl.Text = timeStr
    end

    return self
end

return Info
