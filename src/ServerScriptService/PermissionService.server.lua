--[[
    PERMISSION SERVICE (SERVER-SIDE)
    Access control, DataStore player tags, and remote permission verification.
    Location: src/ServerScriptService/PermissionService.server.lua
]]
print("!!! DEBUG: PERMISSION SERVICE BOOTING !!!")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

print("!!! DEBUG: REQUIRING PERMISSIONS MODULE !!!")
local PermissionModule = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Permissions"))
print("!!! DEBUG: MODULE REQUIRED SUCCESSFUL !!!")
local PermissionEvent = ReplicatedStorage:WaitForChild("PermissionEvent")
local TagDataStore = DataStoreService:GetDataStore("RP_Player_Permissions_V1")

local playerTags = {} -- In-memory cache for speed

-- HELPERS
local function getPlayerTags(player)
    if playerTags[player.UserId] then return playerTags[player.UserId] end
    
    local success, tags = pcall(function()
        return TagDataStore:GetAsync("User_" .. player.UserId)
    end)
    
    -- DEFAULT: Give Owner Admin, everyone else Civil
    local default = {"civil"}
    
    -- SYSTEM OWNER BYPASS (Works in Studio, Live, ID, or NAME)
    local isOwner = 
        player.UserId == game.CreatorId or 
        player.UserId == 375284773 or 
        string.lower(player.Name) == "boomc4luh" or 
        player.UserId <= 0 or 
        player.Name == "Player1"
        
    if isOwner then 
        table.insert(default, "admin") 
    end
    
    local finalTags = (success and tags) or default
    playerTags[player.UserId] = finalTags
    return finalTags
end

local function hasTag(player, targetTag)
    local tags = getPlayerTags(player)
    for _, tag in ipairs(tags) do
        if tag == targetTag then return true end
    end
    return false
end

local function hasPermission(player, permissionName)
    local allowedTags = PermissionModule.Map[permissionName]
    if not allowedTags then return true end -- No mapping = Default Access
    
    for _, tag in ipairs(allowedTags) do
        if hasTag(player, tag) then return true end
    end
    return false
end

-- REMOTE HANDLER
PermissionEvent.OnServerEvent:Connect(function(player, action, params)
    if action == "CHECK" then
        -- params: permission name
        local allowed = hasPermission(player, params)
        PermissionEvent:FireClient(player, "REPLY_CHECK", {Allowed = allowed, Permission = params})
        
    elseif action == "SET_TAG" then
        -- params: {UserId, TagString} (Only Admin can set tags)
        if hasPermission(player, "manage_tags") or hasTag(player, "admin") then
            local targetPlayer = Players:GetPlayerByUserId(params.UserId)
            if targetPlayer then
                local current = getPlayerTags(targetPlayer)
                table.insert(current, params.TagString)
                playerTags[targetPlayer.UserId] = current
                
                -- Persistent Save
                pcall(function() TagDataStore:SetAsync("User_" .. targetPlayer.UserId, current) end)
                print("[PERM] Tag " .. params.TagString .. " set for " .. targetPlayer.Name)
            end
        end
    end
end)

-- INITIAL SETUP
local function onPlayerAdded(player)
    print("!!! DEBUG: onPlayerAdded TRIGERRED FOR: " .. player.Name)
    local tags = getPlayerTags(player)
    
    local tagsStr = table.concat(tags, ",")
    player:SetAttribute("Tags", tagsStr)
    player:SetAttribute("MainTag", tags[#tags]) -- Highest tag
    
    print("[PERM] " .. player.Name .. " carregado. Tags Enviadas: [" .. tagsStr .. "]")
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in pairs(Players:GetPlayers()) do onPlayerAdded(p) end

Players.PlayerRemoving:Connect(function(player)
    playerTags[player.UserId] = nil -- Cleanup
end)

print("[PERM] Permission Service iniciado.")
