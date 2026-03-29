--[[
    LOOT HANDLER (SERVER-SIDE)
    Spawns physical items in the world and handles picking them up.
    Location: src/ServerScriptService/LootHandler.server.lua
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InventoryEvent = ReplicatedStorage:WaitForChild("InventoryEvent")
local ItemModule = require(ReplicatedStorage.Modules.ItemModule)

local DROPPED_ITEMS_FOLDER = Instance.new("Folder")
DROPPED_ITEMS_FOLDER.Name = "DroppedItems"
DROPPED_ITEMS_FOLDER.Parent = workspace

-- CREATE PHYSICAL DROP
local function createDrop(player, itemId, amount)
    local char = player.Character
    if not char then return end
    
    local itemData = ItemModule.Get(itemId)
    if not itemData then return end
    
    local drop = Instance.new("Part")
    drop.Name = "Drop_" .. itemId
    drop.Size = Vector3.new(1.2, 1.2, 1.2)
    drop.Position = char.PrimaryPart.Position + (char.PrimaryPart.CFrame.LookVector * 4)
    drop.CanCollide = true
    drop.Anchored = false
    drop.Material = Enum.Material.Glass
    drop.Color = Color3.fromRGB(0, 170, 255)
    drop.Parent = DROPPED_ITEMS_FOLDER
    
    -- VISUAL (Icon)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(50, 50)
    gui.AlwaysOnTop = true
    gui.Adornee = drop
    gui.Parent = drop
    
    local icon = Instance.new("ImageLabel")
    icon.Image = itemData.Icon
    icon.Size = UDim2.fromScale(1, 1)
    icon.BackgroundTransparency = 1
    icon.Parent = gui
    
    -- PROXIMITY PROMPT
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "PEGAR " .. itemData.Name:upper()
    prompt.ObjectText = "ITEM"
    prompt.HoldDuration = 0.5
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.Parent = drop
    
    prompt.Triggered:Connect(function(picker)
        -- ADD TO INVENTORY (Logic)
        InventoryEvent:FireClient(picker, "ADD_ITEM", {ItemId = itemId, Amount = amount})
        drop:Destroy()
        print("[SERVER] " .. picker.Name .. " pegou " .. amount .. "x " .. itemId)
    end)
end

-- REMOTE EVENT HANDLER (Integrated into InventoryEvent)
InventoryEvent.OnServerEvent:Connect(function(player, action, params)
    if action == "DROP" then
        -- params: {ItemId, Amount}
        createDrop(player, params.ItemId, params.Amount)
        print("[SERVER] " .. player.Name .. " dropou " .. params.Amount .. "x " .. params.ItemId)
    end
end)
