--[[
    TAG MANAGEMENT UI (ACL V1.0 - FIVEM STYLE)
    Admin Panel to assign tags to specific UserIds.
    Location: src/StarterGui/PermissionPanel/Components/TagUI.luau
]]

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Permissions = require(ReplicatedStorage.Modules.Permissions)

local TagUI = {}

function TagUI.new(parent, onConfirm)
    local self = {}
    
    local mainFrame = Instance.new("CanvasGroup")
    mainFrame.Name = "PermissionPanel"
    mainFrame.Size = UDim2.fromOffset(400, 300)
    mainFrame.Position = UDim2.fromScale(0.5, 0.45)
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    mainFrame.BackgroundTransparency = 0.2
    mainFrame.Visible = false
    mainFrame.Parent = parent
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 15)
    Instance.new("UIStroke", mainFrame).Color = Color3.new(1, 0.2, 0.2); mainFrame.UIStroke.Thickness = 2 -- ADMIN COLOR

    local title = Instance.new("TextLabel")
    title.Text = "GERENCIADOR DE TAGS"
    title.Size = UDim2.new(1, 0, 0, 60)
    title.Font = Enum.Font.GothamBlack
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 18
    title.BackgroundTransparency = 1
    title.Parent = mainFrame

    -- USERID INPUT
    local idTitle = Instance.new("TextLabel")
    idTitle.Text = "USER ID DO JOGADOR:"
    idTitle.Size = UDim2.new(0.8, 0, 0, 20)
    idTitle.Position = UDim2.fromScale(0.1, 0.25)
    idTitle.Font = Enum.Font.GothamBold
    idTitle.TextColor3 = Color3.new(0.7,0.7,0.7)
    idTitle.TextSize = 11
    idTitle.TextXAlignment = Enum.TextXAlignment.Left
    idTitle.BackgroundTransparency = 1
    idTitle.Parent = mainFrame
    
    local userIdBox = Instance.new("TextBox")
    userIdBox.Name = "IdInput"
    userIdBox.PlaceholderText = "Ex: 12345678"
    userIdBox.Size = UDim2.new(0.8, 0, 0, 40)
    userIdBox.Position = UDim2.fromScale(0.1, 0.32)
    userIdBox.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    userIdBox.TextColor3 = Color3.new(1, 1, 1)
    userIdBox.Font = Enum.Font.GothamMedium
    userIdBox.TextSize = 14
    userIdBox.ClearTextOnFocus = false
    userIdBox.Parent = mainFrame
    Instance.new("UICorner", userIdBox).CornerRadius = UDim.new(0, 8)

    -- TAG SELECT INPUT
    local tagTitle = Instance.new("TextLabel")
    tagTitle.Text = "TAG PARA ATRIBUIR:"
    tagTitle.Size = UDim2.new(0.8, 0, 0, 20)
    tagTitle.Position = UDim2.fromScale(0.1, 0.5)
    tagTitle.Font = Enum.Font.GothamBold
    tagTitle.TextColor3 = Color3.new(0.7,0.7,0.7)
    tagTitle.TextSize = 11
    tagTitle.TextXAlignment = Enum.TextXAlignment.Left
    tagTitle.BackgroundTransparency = 1
    tagTitle.Parent = mainFrame

    local tagBox = Instance.new("TextBox")
    tagBox.Name = "TagInput"
    tagBox.PlaceholderText = "Ex: police, mod, medic"
    tagBox.Size = UDim2.new(0.8, 0, 0, 40)
    tagBox.Position = UDim2.fromScale(0.1, 0.57)
    tagBox.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    tagBox.TextColor3 = Color3.new(1, 1, 1)
    tagBox.Font = Enum.Font.GothamMedium
    tagBox.TextSize = 14
    tagBox.ClearTextOnFocus = false
    tagBox.Parent = mainFrame
    Instance.new("UICorner", tagBox).CornerRadius = UDim.new(0, 8)

    -- CONFIRM BUTTON
    local btn = Instance.new("TextButton")
    btn.Text = "CONFIRMAR ALTERAÇÃO"
    btn.Size = UDim2.new(0.8, 0, 0, 50)
    btn.Position = UDim2.fromScale(0.1, 0.8)
    btn.BackgroundColor3 = Color3.fromRGB(200, 20, 20) -- Admin Action Red
    btn.Font = Enum.Font.GothamBlack
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 14
    btn.Parent = mainFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

    -- CLOSE BUTTON (X)
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "X"
    closeBtn.Size = UDim2.fromOffset(30, 30)
    closeBtn.Position = UDim2.new(1, -40, 0, 10) -- Top Right
    closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.Parent = mainFrame
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)
    
    closeBtn.MouseButton1Click:Connect(function()
        self:Toggle(false)
    end)

    -- SCRIPTS
    btn.MouseButton1Click:Connect(function()
        local id = tonumber(userIdBox.Text)
        local tag = tagBox.Text:lower()
        if id and tag ~= "" then
            onConfirm(id, tag)
            self:Toggle(false)
        end
    end)

    function self:Toggle(state)
        mainFrame.Visible = true
        local targetPos = state and UDim2.fromScale(0.5, 0.45) or UDim2.fromScale(0.5, 0.5)
        local targetTrans = state and 0 or 1
        
        TweenService:Create(mainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = targetPos,
            GroupTransparency = targetTrans
        }):Play()

        if not state then task.delay(0.35, function() mainFrame.Visible = false end) end
    end

    return self
end

return TagUI
