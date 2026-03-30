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
local JobEvent = ReplicatedStorage:WaitForChild("JobEvent")
local InventoryEvent = ReplicatedStorage:WaitForChild("InventoryEvent")

-- INITIALIZE UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RP_Inventory"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.Enabled = false -- Start Off
screenGui.Parent = player:WaitForChild("PlayerGui")

local hotbar = Hotbar.new(screenGui)
local invGrid = InventoryGrid.new(screenGui)

-- WAIT FOR GAME START (Force Off)
screenGui.Enabled = false

task.spawn(function()
    print("[INV] Aguardando clique em 'JOGAR' para iniciar...")
    if not player:GetAttribute("InGame") then
        repeat task.wait(0.5) until player:GetAttribute("InGame") == true
    end
    
    -- SMALL DELAY FOR FADE-OUT
    task.wait(1.5)
    screenGui.Enabled = true
    print("[INV] Inventário ativado após 'JOGAR'!")
end)

-- DATA (FIXED SLOTS SYSTEM: 20 Slots)
local inventory = {}
for i = 1, 20 do inventory[i] = nil end -- Initialize 20 empty slots

local hotbarItems = {nil, nil, nil, nil, nil}
local isOpening = false
local draggingItem = nil

-- SYNC: MODIFIED FOR BULK DELIVERY
ReplicatedStorage.InventoryEvent.OnClientEvent:Connect(function(action, data)
    if action == "ADD_ITEM" then
        local found = false
        -- 1. Check Hotbar first for existing stack
        for i = 1, 5 do
            if hotbarItems[i] and hotbarItems[i].ItemId == data.ItemId then
                hotbarItems[i].Amount += data.Amount or 1
                found = true
                break
            end
        end
        -- 2. Check Inventory if not in hotbar
        if not found then
            for i = 1, 20 do
                if inventory[i] and inventory[i].ItemId == data.ItemId then
                    inventory[i].Amount += data.Amount or 1
                    found = true
                    break
                end
            end
        end
        -- 3. If NO existing stack, use first empty slot in inventory
        if not found then
            for i = 1, 20 do
                if not inventory[i] then
                    inventory[i] = {ItemId = data.ItemId, Amount = data.Amount or 1}
                    break
                end
            end
        end
        
        refresh()
    elseif action == "REMOVE_ITEM" then
        local removed = false
        -- Search Inventory
        for i = 1, 20 do
            if inventory[i] and inventory[i].ItemId == data.ItemId then
                inventory[i].Amount -= data.Amount or 1
                if inventory[i].Amount <= 0 then inventory[i] = nil end
                removed = true
                break
            end
        end
        -- Search Hotbar if not found in inventory
        if not removed then
            for i = 1, 5 do
                if hotbarItems[i] and hotbarItems[i].ItemId == data.ItemId then
                    hotbarItems[i].Amount -= data.Amount or 1
                    if hotbarItems[i].Amount <= 0 then hotbarItems[i] = nil end
                    break
                end
            end
        end
        refresh()
    elseif action == "REQUEST_FULL_DELIVERY" then
        local count = 0
        -- Search and destroy all bags in inventory
        for i = 1, 20 do
            if inventory[i] and inventory[i].ItemId == "garbage_bag" then
                count += (inventory[i].Amount or 1)
                inventory[i] = nil
            end
        end
        -- Search and destroy all bags in hotbar
        for i = 1, 5 do
            if hotbarItems[i] and hotbarItems[i].ItemId == "garbage_bag" then
                count += (hotbarItems[i].Amount or 1)
                hotbarItems[i] = nil
            end
        end
        
        if count > 0 then
            JobEvent:FireServer("DELIVER_ALL_BAGS", count)
            refresh()
        else
            -- Use the JobEvent to notify user via server/HUD if possible
            print("[INV] Você não tem lixo para entregar!")
        end
    end
end)

-- Job Acceptance Confirmation
JobEvent.OnClientEvent:Connect(function(action, data)
    if action == "NOTIFY" then
        print("[HUD - JOB] Notificação: " .. data.Text)
    end
end)

-- UPDATE VISUALS
local function refresh()
    invGrid:Update(inventory, function(itemData, index)
        draggingItem = {Data = itemData, OriginalIndex = index, Source = "INVENTORY"}
    end)
    for i = 1, 5 do 
        hotbar:UpdateSlot(i, hotbarItems[i], function(itemData, index)
            draggingItem = {Data = itemData, OriginalIndex = index, Source = "HOTBAR"}
        end) 
    end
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
    
    if keyNum then
        if isOpening then
            -- NEW HIGH-RELIABILITY HOVER EQUIP
            local hoverSlot = invGrid.HoveredSlot
            
            if hoverSlot and inventory[hoverSlot] then
                local invItem = inventory[hoverSlot]
                local hotItem = hotbarItems[keyNum]
                
                hotbarItems[keyNum] = invItem
                inventory[hoverSlot] = hotItem
                refresh()
                print("[INV] Slot " .. hoverSlot .. " movido para Hotbar " .. keyNum)
            end
        else
            -- NORMAL USE LOGIC
            hotbar:Highlight(keyNum)
            local item = hotbarItems[keyNum]
            if item then
                local itemData = ItemModule.Get(item.ItemId)
                print("[INV] Usando item: " .. item.ItemId)
                ReplicatedStorage.InventoryEvent:FireServer("USE", item.ItemId)
                
                if itemData and itemData.Type ~= "TOOL" then
                    item.Amount -= 1
                    if item.Amount <= 0 then hotbarItems[keyNum] = nil end
                    refresh()
                end
            end
        end
    end
end)


-- DRAG AND DROP (Inventory to Hotbar & GROUND)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 and draggingItem then
        local targetSlot = invGrid.HoveredSlot
        local targetHotbar = hotbar.HoveredSlot
        
        if targetHotbar then
            -- DROP TO HOTBAR
            local oldItem = hotbarItems[targetHotbar]
            
            if oldItem and oldItem.ItemId == draggingItem.Data.ItemId then
                -- STACK INSTEAD OF SWAP
                hotbarItems[targetHotbar].Amount += draggingItem.Data.Amount
                if draggingItem.Source == "INVENTORY" then inventory[draggingItem.OriginalIndex] = nil end
                if draggingItem.Source == "HOTBAR" then hotbarItems[draggingItem.OriginalIndex] = nil end
                print("[INV] Item empilhado na Hotbar!")
            else
                -- NORMAL SWAP
                hotbarItems[targetHotbar] = {ItemId = draggingItem.Data.ItemId, Amount = draggingItem.Data.Amount}
                if draggingItem.Source == "INVENTORY" then
                    inventory[draggingItem.OriginalIndex] = oldItem
                elseif draggingItem.Source == "HOTBAR" then
                    hotbarItems[draggingItem.OriginalIndex] = oldItem
                end
                print("[INV] Item movido para Hotbar Slot " .. targetHotbar)
            end
            refresh()
            
        elseif targetSlot then
            -- DROP TO INVENTORY
            local oldItem = inventory[targetSlot]
            
            if oldItem and oldItem.ItemId == draggingItem.Data.ItemId then
                -- STACK INSTEAD OF SWAP
                inventory[targetSlot].Amount += draggingItem.Data.Amount
                if draggingItem.Source == "INVENTORY" then inventory[draggingItem.OriginalIndex] = nil end
                if draggingItem.Source == "HOTBAR" then hotbarItems[draggingItem.OriginalIndex] = nil end
                print("[INV] Item empilhado na Mochila!")
            else
                -- NORMAL SWAP
                inventory[targetSlot] = {ItemId = draggingItem.Data.ItemId, Amount = draggingItem.Data.Amount}
                if draggingItem.Source == "INVENTORY" then
                    inventory[draggingItem.OriginalIndex] = oldItem
                elseif draggingItem.Source == "HOTBAR" then
                    hotbarItems[draggingItem.OriginalIndex] = oldItem
                end
                print("[INV] Item movido para Mochila Slot " .. targetSlot)
            end
            refresh()
            
        elseif isOpening and not targetHotbar and not targetSlot then
            -- DROP TO GROUND
            print("[INV] Dropando item no chão!")
            ReplicatedStorage.InventoryEvent:FireServer("DROP", {ItemId = draggingItem.Data.ItemId, Amount = draggingItem.Data.Amount})
            if draggingItem.Source == "INVENTORY" then inventory[draggingItem.OriginalIndex] = nil end
            if draggingItem.Source == "HOTBAR" then hotbarItems[draggingItem.OriginalIndex] = nil end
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
            ghost.Size = UDim2.fromOffset(60, 60)
            ghost.Image = itemData and itemData.Icon or ""
            ghost.BackgroundTransparency = 0.5
            ghost.Active = false -- Ensure it doesn't block mouse events
            ghost.ZIndex = 100
            ghost.Parent = screenGui
        end
        local mousePos = UserInputService:GetMouseLocation()
        local guiInset = game:GetService("GuiService"):GetGuiInset()
        ghost.Position = UDim2.fromOffset(mousePos.X - 30, mousePos.Y - 30 - guiInset.Y)
    end
end)

refresh()
task.delay(1, refresh)
print("[INV] Sistema de arrastar e soltar (HOVER MODE) ativado.")
