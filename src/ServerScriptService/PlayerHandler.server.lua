local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local PlayerDataStore = DataStoreService:GetDataStore("RP_PlayerStats_V1")

-- CONSTANTS
local START_CASH = 500
local START_BANK = 1000

local function onPlayerAdded(player)
    -- Leaderstats (Money, etc.)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player
    
    local cash = Instance.new("IntValue")
    cash.Name = "Dinheiro"
    cash.Parent = leaderstats
    
    local bank = Instance.new("IntValue")
    bank.Name = "Banco"
    bank.Parent = leaderstats
    
    -- LOAD DATA (DataStore)
    local userId = player.UserId
    local success, data = pcall(function()
        return PlayerDataStore:GetAsync("User_" .. userId)
    end)
    
    if success and data then
        cash.Value = data.Dinheiro or START_CASH
        bank.Value = data.Banco or START_BANK
        print("[DATA] Dados carregados para: " .. player.Name)
    else
        cash.Value = START_CASH
        bank.Value = START_BANK
        if not success then
            warn("[DATA] Erro ao carregar dados de " .. player.Name .. ": " .. tostring(data))
        end
    end
    
    -- Setup Attributes
    player:SetAttribute("Job", "Cidadão")
    player:SetAttribute("Hunger", 100)
    player:SetAttribute("Thirst", 100)
    player:SetAttribute("Armor", 0)
    
    print("[SERVER] Sessão inicializada para: " .. player.Name)
end

local function savePlayerData(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then return end
    
    local cash = leaderstats:FindFirstChild("Dinheiro")
    local bank = leaderstats:FindFirstChild("Banco")
    
    if cash and bank then
        local dataToSave = {
            Dinheiro = cash.Value,
            Banco = bank.Value
        }
        
        local success, err = pcall(function()
            PlayerDataStore:SetAsync("User_" .. player.UserId, dataToSave)
        end)
        
        if success then
            print("[DATA] Dados salvos com sucesso: " .. player.Name)
        else
            warn("[DATA] Erro ao salvar dados de " .. player.Name .. ": " .. tostring(err))
        end
    end
end

-- AUTOSAVE LOOP (Every 5 minutes)
task.spawn(function()
    while true do
        task.wait(300) -- 5 minutes
        print("[DATA] Iniciando Autosave global...")
        for _, player in pairs(Players:GetPlayers()) do
            savePlayerData(player)
            task.wait(0.5) -- Slight delay between players to avoid throttling
        end
    end
end)

-- CONNECTIONS
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(savePlayerData)

-- Handle existing players (Rojo sync)
for _, player in pairs(Players:GetPlayers()) do
    onPlayerAdded(player)
end

game:BindToClose(function()
    print("[SERVER] Servidor fechando! Salvando todos os jogadores...")
    for _, player in pairs(Players:GetPlayers()) do
        savePlayerData(player)
    end
    task.wait(2) -- Give time for last requests
end)
