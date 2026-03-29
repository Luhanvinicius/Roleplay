--[[
    INVENTORY CONTROLLER (V1.0)
    Main logic for managing items, drag-drop, and keybinds.
    Location: src/StarterGui/Inventory/Inventory.client.lua
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- COMPONENTS
local Hotbar = require(script.Parent.Components.Hotbar)
local InventoryGrid = require(script.Parent.Components.InventoryGrid)
local ItemModule = require(ReplicatedStorage.Modules.ItemModule)

local player = Players.LocalPlayer
local gui = script.Parent

-- INITIALIZE UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RP_Inventory"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.Enabled = false -- Start Off
screenGui.Parent = player:WaitForChild("PlayerGui")

local hotbar = Hotbar.new(screenGui)
local invGrid = InventoryGrid.new(screenGui)

-- WAIT FOR GAME START
task.spawn(function()
    if not player:GetAttribute("InGame") then
        repeat task.wait(0.5) until player:GetAttribute("InGame") == true
    end
    screenGui.Enabled = true
    print("[INV] Inventário habilitado!")
end)

-- DATA (FIXED SLOTS SYSTEM: 20 Slots)
local inventory = {}
for i = 1, 20 do inventory[i] = nil end -- Initialize 20 empty slots

-- Populate with some starting items for testing
inventory[1] = {ItemId = "apple", Amount = 5}
inventory[2] = {ItemId = "water", Amount = 3}
inventory[3] = {ItemId = "bread", Amount = 2}
inventory[4] = {ItemId = "radio", Amount = 1}

local hotbarItems = {nil, nil, nil, nil, nil}
local isOpening = false
local draggingItem = nil

-- SYNC: ADD ITEM FROM SERVER (LOOT)
ReplicatedStorage.InventoryEvent.OnClientEvent:Connect(function(action, data)
    if action == "ADD_ITEM" then
        -- Find first empty slot
        for i = 1, 20 do
            if not inventory[i] then
                inventory[i] = data
                break
            end
        end
        refresh()
    end
end)

-- UPDATE VISUALS
local function refresh()
    invGrid:Update(inventory, function(itemData, index)
        draggingItem = {Data = itemData, OriginalIndex = index, Source = "INVENTORY"}
    end)
    for i = 1, 5 do hotbar:UpdateSlot(i, hotbarItems[i]) end
end

-- KEYBIND: B (Inventory)
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.B then
        isOpening = not isOpening
        invGrid:Toggle(isOpening)
        
        -- FREE MOUSE ALWAYS (User Request)
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
        
        if isOpening then refresh() end
    end
    
    -- KEYBIND: 1-5 (Hotbar)
    local keyMap = {["One"] = 1, ["Two"] = 2, ["Three"] = 3, ["Four"] = 4, ["Five"] = 5}
    local keyNum = keyMap[input.KeyCode.Name]
    
    if keyNum and not isOpening then
        hotbar:Highlight(keyNum)
        local item = hotbarItems[keyNum]
        if item then
            local itemData = ItemModule.Get(item.ItemId)
            print("[INV] Usando item: " .. item.ItemId)
            ReplicatedStorage.InventoryEvent:FireServer("USE", item.ItemId)
            
            -- Tool check: Don't consume if it's a tool
            if itemData and itemData.Type ~= "TOOL" then
                item.Amount -= 1
                if item.Amount <= 0 then hotbarItems[keyNum] = nil end
                refresh()
            end
        end
    end
end)

-- DRAG AND DROP (Inventory to Hotbar & GROUND)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 and draggingItem then
        local foundSlot = nil
        local mousePos = UserInputService:GetMouseLocation()
        local inUI = false
        
        -- Detect UI Frames (simplified)
        local frameCheck = (isOpening and screenGui:FindFirstChild("InventoryMain")) or screenGui:FindFirstChild("HotbarContainer")
        
        -- DETECT HOTBAR SLOTS
        for i = 1, 5 do
            local slotFrame = screenGui.HotbarContainer:FindFirstChild("Slot"..i)
            if slotFrame then
                local absPos = slotFrame.AbsolutePosition
                local absSize = slotFrame.AbsoluteSize
                if mousePos.X >= absPos.X and mousePos.X <= absPos.X + absSize.X and
                   mousePos.Y >= absPos.Y and mousePos.Y <= absPos.Y + absSize.Y then
                   foundSlot = i
                   inUI = true
                   break
                end
            end
        end

        -- ACTION: EQUIP TO HOTBAR
        if foundSlot then
            hotbarItems[foundSlot] = {ItemId = draggingItem.Data.ItemId, Amount = draggingItem.Data.Amount}
            if draggingItem.Source == "INVENTORY" then inventory[draggingItem.OriginalIndex] = nil end
            refresh()
            
        -- ACTION: DROP TO GROUND (If outside UI)
        elseif not inUI and isOpening then
            print("[INV] Dropando item no chão!")
            ReplicatedStorage.InventoryEvent:FireServer("DROP", {ItemId = draggingItem.Data.ItemId, Amount = draggingItem.Data.Amount})
            if draggingItem.Source == "INVENTORY" then inventory[draggingItem.OriginalIndex] = nil end
            refresh()
        end
        draggingItem = nil
        if screenGui:FindFirstChild("DragGhost") then screenGui.DragGhost:Destroy() end
    end
end)

-- UPDATE DRAG GHOST POSITION
RunService.RenderStepped:Connect(function()
    if draggingItem then
        local ghost = screenGui:FindFirstChild("DragGhost")
        if not ghost then
            local itemData = ItemModule.Get(draggingItem.Data.ItemId)
            ghost = Instance.new("ImageLabel")
            ghost.Name = "DragGhost"
            ghost.Size = UDim2.fromOffset(50, 50)
            ghost.Image = itemData and itemData.Icon or ""
            ghost.BackgroundTransparency = 1
            ghost.ZIndex = 100
            ghost.Parent = screenGui
        end
        local mousePos = UserInputService:GetMouseLocation()
        ghost.Position = UDim2.fromOffset(mousePos.X - 25, mousePos.Y - 25)
    end
end)

refresh()
print("[INV] Sistema carregado.")
