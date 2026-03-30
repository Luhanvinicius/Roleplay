--[[
    JOB UI COMPONENT (V1.0)
    Visual layout for the job selection menu.
    Location: src/StarterGui/JobMenu/Components/JobUI.luau
]]

local JobUI = {}
JobUI.__index = JobUI

function JobUI.new(screenGui, onSelect)
    local self = setmetatable({}, JobUI)
    
    local main = Instance.new("Frame")
    main.Name = "JobMain"
    main.Size = UDim2.fromOffset(450, 350)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    main.Visible = false
    main.Parent = screenGui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
    Instance.new("UIStroke", main).Color = Color3.fromRGB(0, 170, 255)
    
    local title = Instance.new("TextLabel")
    title.Text = "CENTRO DE EMPREGOS"
    title.Size = UDim2.new(1, 0, 0, 50)
    title.Font = Enum.Font.GothamBold
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 22
    title.BackgroundTransparency = 1
    title.Parent = main
    
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(0.9, 0, 0.7, 0)
    scroll.Position = UDim2.fromScale(0.05, 0.2)
    scroll.BackgroundTransparency = 1
    scroll.CanvasSize = UDim2.fromScale(0, 0)
    scroll.ScrollBarThickness = 4
    scroll.Parent = main
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.Parent = scroll
    
    function self:AddJob(id, name, description, salary)
        local item = Instance.new("TextButton")
        item.Name = id
        item.Size = UDim2.new(1, -10, 0, 70)
        item.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
        item.Text = ""
        item.Parent = scroll
        Instance.new("UICorner", item)
        
        local jobName = Instance.new("TextLabel")
        jobName.Text = name:upper()
        jobName.Size = UDim2.new(0.7, 0, 0, 30)
        jobName.Position = UDim2.fromOffset(15, 10)
        jobName.Font = Enum.Font.GothamBold
        jobName.TextColor3 = Color3.new(1, 1, 1)
        jobName.TextSize = 18
        jobName.TextXAlignment = Enum.TextXAlignment.Left
        jobName.BackgroundTransparency = 1
        jobName.Parent = item
        
        local jobDesc = Instance.new("TextLabel")
        jobDesc.Text = description
        jobDesc.Size = UDim2.new(0.7, 0, 0, 20)
        jobDesc.Position = UDim2.fromOffset(15, 35)
        jobDesc.Font = Enum.Font.GothamMedium
        jobDesc.TextColor3 = Color3.fromRGB(150, 150, 150)
        jobDesc.TextSize = 13
        jobDesc.TextXAlignment = Enum.TextXAlignment.Left
        jobDesc.BackgroundTransparency = 1
        jobDesc.Parent = item
        
        local payLabel = Instance.new("TextLabel")
        payLabel.Text = "R$" .. salary
        payLabel.Size = UDim2.new(0.3, 0, 1, 0)
        payLabel.Position = UDim2.fromScale(0.7, 0)
        payLabel.Font = Enum.Font.GothamBold
        payLabel.TextColor3 = Color3.fromRGB(0, 255, 120)
        payLabel.TextSize = 16
        payLabel.BackgroundTransparency = 1
        payLabel.Parent = item
        
        item.MouseButton1Click:Connect(function()
            onSelect(id)
            self:Toggle(false)
        end)
    end
    
    function self:Toggle(state)
        main.Visible = state
        if state then
            game:GetService("UserInputService").MouseBehavior = Enum.MouseBehavior.Default
            game:GetService("UserInputService").MouseIconEnabled = true
        end
    end
    
    local close = Instance.new("TextButton")
    close.Text = "FECHAR"
    close.Size = UDim2.fromOffset(100, 30)
    close.Position = UDim2.new(0.5, -50, 1, -40)
    close.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    close.TextColor3 = Color3.new(1, 1, 1)
    close.Font = Enum.Font.GothamBold
    close.Parent = main
    Instance.new("UICorner", close)
    
    close.MouseButton1Click:Connect(function() self:Toggle(false) end)
    
    return self
end

return JobUI
