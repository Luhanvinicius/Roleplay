--[[
    INVENTORY GRID COMPONENT (V1.0)
    Full inventory view with UIGridLayout and drag-and-drop support.
    Location: src/StarterGui/Inventory/Components/InventoryGrid.luau
]]

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemModule = require(ReplicatedStorage.Modules.ItemModule)

local InventoryGrid = {}

function InventoryGrid.new(parent)
    local self = {}
    
    local mainFrame = Instance.new("CanvasGroup")
    mainFrame.Name = "InventoryMain"
    mainFrame.Size = UDim2.fromOffset(500, 360) -- Compact Size
    mainFrame.Position = UDim2.fromScale(0.5, 0.4) -- Moved Up
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    mainFrame.BackgroundTransparency = 0.2
    mainFrame.Visible = false
    mainFrame.Parent = parent
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 15)
    Instance.new("UIStroke", mainFrame).Color = Color3.new(0, 0.7, 1); mainFrame.UIStroke.Transparency = 0.5

    -- MODAL TRICK: Releases mouse for dragging anywhere
    local modal = Instance.new("TextButton")
    modal.Size = UDim2.new(0,0,0,0)
    modal.Modal = true
    modal.BackgroundTransparency = 1
    modal.Parent = mainFrame

    local title = Instance.new("TextLabel")
    title.Text = "MEU INVENTÁRIO"
    title.Size = UDim2.new(1, 0, 0, 60)
    title.Font = Enum.Font.GothamBlack
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 20
    title.BackgroundTransparency = 1
    title.Parent = mainFrame

    local gridScroll = Instance.new("ScrollingFrame")
    gridScroll.Size = UDim2.new(1, -30, 1, -100)
    gridScroll.Position = UDim2.fromOffset(15, 75)
    gridScroll.BackgroundTransparency = 1
    gridScroll.ScrollBarThickness = 2
    gridScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
    gridScroll.Parent = mainFrame

    local itemsContainer = Instance.new("Frame")
    itemsContainer.Name = "ItemsContainer"
    itemsContainer.Size = UDim2.fromScale(1, 1)
    itemsContainer.BackgroundTransparency = 1
    itemsContainer.Parent = gridScroll

    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.fromOffset(80, 80)
    gridLayout.CellPadding = UDim2.fromOffset(10, 10)
    gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    gridLayout.Parent = itemsContainer

    local items = {}

    function self:Toggle(state)
        mainFrame.Visible = true
        local targetPos = state and UDim2.fromScale(0.5, 0.4) or UDim2.fromScale(0.5, 0.45)
        local targetTrans = state and 0 or 1
        
        TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = targetPos,
            GroupTransparency = targetTrans
        }):Play()
        if not state then task.delay(0.3, function() mainFrame.Visible = false end) end
    end

    self.HoveredSlot = nil
    self.SlotConns = {} -- Use separate table for connections

    function self:Update(inventoryTable, onDragStart)
        -- ENSURE WE HAVE 20 SLOTS
        local currentSlots = {}
        for _, child in pairs(itemsContainer:GetChildren()) do
            if child:IsA("TextButton") and child.Name:find("Slot_") then
                local id = tonumber(child.Name:split("_")[2])
                currentSlots[id] = child
            end
        end

        for i = 1, 20 do
            local slot = currentSlots[i]
            if not slot then
                slot = Instance.new("TextButton")
                slot.Name = "Slot_" .. i
                slot.Text = ""
                slot.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
                slot.BackgroundTransparency = 0.5
                slot.Parent = itemsContainer
                Instance.new("UICorner", slot).CornerRadius = UDim.new(0, 6)
                Instance.new("UIStroke", slot).Color = Color3.new(1,1,1); slot.UIStroke.Transparency = 0.9

                slot.MouseEnter:Connect(function() self.HoveredSlot = i end)
                slot.MouseLeave:Connect(function() if self.HoveredSlot == i then self.HoveredSlot = nil end end)
            end

            -- CLEAR CONTENT FOR UPDATE
            for _, child in pairs(slot:GetChildren()) do
                if not child:IsA("UICorner") and not child:IsA("UIStroke") then child:Destroy() end
            end
            
            -- Disconnect old connection if it exists
            if self.SlotConns[i] then 
                self.SlotConns[i]:Disconnect() 
                self.SlotConns[i] = nil
            end

            -- RE-POPULATE IF DATA EXISTS
            local data = inventoryTable[i]
            if data and data.ItemId then
                local itemData = ItemModule.Get(data.ItemId)
                if itemData then
                    slot.BackgroundTransparency = 0.1
                    
                    local icon = Instance.new("ImageLabel")
                    icon.Name = "Icon"
                    icon.Size = UDim2.fromScale(0.8, 0.8)
                    icon.Position = UDim2.fromScale(0.5, 0.4)
                    icon.AnchorPoint = Vector2.new(0.5, 0.5)
                    icon.BackgroundTransparency = 1 -- Back to transparent
                    icon.ZIndex = 50 -- Force on top
                    icon.ScaleType = Enum.ScaleType.Fit
                    icon.Image = (itemData and itemData.Icon) or ""
                    icon.Parent = slot
                    
                    local name = Instance.new("TextLabel")
                    name.Name = "ItemName"
                    name.Text = itemData.Name:upper()
                    name.Size = UDim2.new(1, 0, 0, 15)
                    name.Position = UDim2.new(0, 0, 1, -15)
                    name.Font = Enum.Font.GothamMedium
                    name.TextColor3 = Color3.new(0.8, 0.8, 0.8)
                    name.TextSize = 10
                    name.BackgroundTransparency = 1
                    name.Parent = slot
                    
                    local qty = Instance.new("TextLabel")
                    qty.Name = "Qty"
                    qty.Text = "x" .. data.Amount
                    qty.Size = UDim2.fromOffset(25, 15)
                    qty.Position = UDim2.new(1, -25, 0, 5)
                    qty.Font = Enum.Font.GothamBold
                    qty.TextColor3 = Color3.fromRGB(0, 170, 255)
                    qty.TextSize = 11
                    qty.BackgroundTransparency = 1
                    qty.Parent = slot

                    self.SlotConns[i] = slot.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 then
                            onDragStart(data, i)
                        end
                    end)
                end
            else
                slot.BackgroundTransparency = 0.5
            end
        end
        
        -- UPDATE CANVAS SIZE
        gridScroll.CanvasSize = UDim2.fromOffset(0, gridLayout.AbsoluteContentSize.Y + 20)
    end

    return self
end

return InventoryGrid
