--[[
    HOTBAR COMPONENT (INVENTORY V1.0)
    Sleek 1-5 slot display with item visualization.
    Location: src/StarterGui/Inventory/Components/Hotbar.luau
]]

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemModule = require(ReplicatedStorage.Modules.ItemModule)

local Hotbar = {}

function Hotbar.new(parent)
    local self = {}
    local container = Instance.new("Frame")
    container.Name = "HotbarContainer"
    container.Size = UDim2.fromOffset(360, 70)
    container.Position = UDim2.new(0.5, 0, 1, -40)
    container.AnchorPoint = Vector2.new(0.5, 1)
    container.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    container.BackgroundTransparency = 0.4
    container.Parent = parent
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 10)
    Instance.new("UIStroke", container).Color = Color3.new(1,1,1); container.UIStroke.Transparency = 0.8

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.Parent = container

    local slots = {}
    self.HoveredSlot = nil

    local function createSlot(id)
        local slot = Instance.new("TextButton") -- Changed to Button for modal/hover
        slot.Name = "Slot" .. id
        slot.Text = ""
        slot.Size = UDim2.fromOffset(60, 60)
        slot.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
        slot.BackgroundTransparency = 0.3
        slot.Parent = container
        Instance.new("UICorner", slot).CornerRadius = UDim.new(0, 8)
        
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 2
        stroke.Color = Color3.fromRGB(0, 170, 255)
        stroke.Transparency = 1 -- Start transparent
        stroke.Parent = slot

        slot.MouseEnter:Connect(function() 
            self.HoveredSlot = id 
            TweenService:Create(stroke, TweenInfo.new(0.2), {Transparency = 0.4}):Play()
        end)
        slot.MouseLeave:Connect(function() 
            if self.HoveredSlot == id then self.HoveredSlot = nil end
            TweenService:Create(stroke, TweenInfo.new(0.2), {Transparency = 1}):Play()
        end)
        
        local icon = Instance.new("ImageLabel")
        icon.Name = "Icon"
        icon.Size = UDim2.fromScale(0.75, 0.75)
        icon.Position = UDim2.fromScale(0.5, 0.4) -- Centered slightly higher
        icon.AnchorPoint = Vector2.new(0.5, 0.5)
        icon.BackgroundTransparency = 1
        icon.ZIndex = 10 -- Higher depth
        icon.Visible = false
        icon.Parent = slot
        
        local num = Instance.new("TextLabel")
        num.Text = tostring(id)
        num.Size = UDim2.fromOffset(15, 15)
        num.Position = UDim2.fromOffset(5, 5)
        num.Font = Enum.Font.GothamBold
        num.TextColor3 = Color3.new(1, 1, 1)
        num.TextSize = 10
        num.BackgroundTransparency = 1
        num.Parent = slot
        
        local qty = Instance.new("TextLabel")
        qty.Name = "Qty"
        qty.Text = ""
        qty.Size = UDim2.new(1, -5, 0, 15)
        qty.Position = UDim2.new(0, 0, 1, -15)
        qty.Font = Enum.Font.GothamMedium
        qty.TextColor3 = Color3.fromRGB(0, 170, 255)
        qty.TextSize = 11
        qty.TextXAlignment = Enum.TextXAlignment.Right
        qty.BackgroundTransparency = 1
        qty.Parent = slot
        
        slots[id] = { Frame = slot, Stroke = stroke, Icon = icon, Qty = qty }
    end

    for i = 1, 5 do createSlot(i) end

    function self:UpdateSlot(id, data, onDragStart)
        local slot = slots[id]
        if not slot then return end
        
        -- CLEAR OLD CONNECTIONS
        if slot.Conn then slot.Conn:Disconnect() end
        
        if data and data.ItemId then
            local itemData = ItemModule.Get(data.ItemId)
            if itemData then
                slot.Icon.Image = itemData.Icon
                slot.Icon.Visible = true
                slot.Qty.Text = data.Amount > 1 and "x" .. data.Amount or ""
                
                slot.Conn = slot.Frame.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        onDragStart(data, id)
                    end
                end)
                return
            end
        end
        slot.Icon.Visible = false
        slot.Qty.Text = ""
    end

    function self:Highlight(id)
        for idx, slot in pairs(slots) do
            local transparency = (idx == id) and 0.4 or 1
            TweenService:Create(slot.Stroke, TweenInfo.new(0.2), {Transparency = transparency}):Play()
            if idx == id then
               slot.Frame:TweenSize(UDim2.fromOffset(64, 64), "Out", "Quart", 0.2, true)
            else
               slot.Frame:TweenSize(UDim2.fromOffset(60, 60), "Out", "Quart", 0.2, true)
            end
        end
    end

    return self
end

return Hotbar
