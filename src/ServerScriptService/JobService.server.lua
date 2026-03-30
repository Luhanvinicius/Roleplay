--[[
    JOB SERVICE (SERVER-SIDE)
    Main logic for joining, leaving, and performing job tasks via Server-Side Prompts.
    Location: src/ServerScriptService/JobService.server.lua
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- MODULES
local JobModule = require(ReplicatedStorage.Modules.JobModule)
local JobEvent = ReplicatedStorage:WaitForChild("JobEvent")
local InventoryEvent = ReplicatedStorage:WaitForChild("InventoryEvent")

-- HELPER: Setup Server-Side Prompt Listeners
local function onPromptTriggered(obj, player)
    local parent = obj.Parent
    if not parent then return end
    
    print("[SERVER-JOB] Prompt Triggered: " .. parent.Name .. " by " .. player.Name)
    
    if parent.Name == "JobJoin_Garbage" then
        -- OPEN MENU instead of direct join
        JobEvent:FireClient(player, "OPEN_MENU")
        print("[JOB] " .. player.Name .. " abriu o menu de empregos.")
        
    elseif parent.Name == "JobLeave" then
        -- LEAVE LOGIC
        player:SetAttribute("Job", "Cidadão")
        player:SetAttribute("JobId", "unemployed")
        player:SetAttribute("MainTag", "civil")
        JobEvent:FireClient(player, "NOTIFY", {Text = "Você saiu do trabalho.", Type = "INFO"})
        print("[JOB] " .. player.Name .. " saiu do job.")
        
    elseif parent.Name == "TrashBin" then
        -- COLLECT LOGIC (WITH DISAPPEAR 10S)
        if player:GetAttribute("JobId") == "garbage" then
            -- Reward
            InventoryEvent:FireClient(player, "ADD_ITEM", {ItemId = "garbage_bag", Amount = 1})
            JobEvent:FireClient(player, "NOTIFY", {Text = "Lixo coletado!", Type = "INFO"})
            
            -- Disappear Logic
            obj.Enabled = false
            parent.Transparency = 1
            if parent:FindFirstChild("BillboardGui") then parent.BillboardGui.Enabled = false end
            
            task.delay(10, function()
                parent.Transparency = 0
                obj.Enabled = true
                if parent:FindFirstChild("BillboardGui") then parent.BillboardGui.Enabled = true end
            end)
        else
            JobEvent:FireClient(player, "NOTIFY", {Text = "Você não é um lixeiro!", Type = "ERROR"})
        end
        
    elseif parent.Name == "GarbageDeposit" then
        -- DELIVER LOGIC
        if player:GetAttribute("JobId") == "garbage" then
            -- Request client to report and empty all bags
            InventoryEvent:FireClient(player, "REQUEST_FULL_DELIVERY")
            print("[JOB] Solicitando esvaziamento de inventário para " .. player.Name)
        else
            JobEvent:FireClient(player, "NOTIFY", {Text = "Você não é um lixeiro!", Type = "ERROR"})
        end
    end
end

local function setupServerPrompts()
    -- Hook existing ones
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Name == "JobPrompt" then
            obj.Triggered:Connect(function(player) onPromptTriggered(obj, player) end)
        end
    end
    
    -- Watch for new ones
    Workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("ProximityPrompt") and obj.Name == "JobPrompt" then
            obj.Triggered:Connect(function(player) onPromptTriggered(obj, player) end)
        end
    end)
end

-- Initialize the handler
task.spawn(setupServerPrompts)

-- RemoteEvent handler (For Menu Selections & Delivery Finalize)
JobEvent.OnServerEvent:Connect(function(player, action, params)
    if action == "JOIN" then
        local jobId = params
        local jobData = JobModule.Get(jobId)
        
        if jobData then
            player:SetAttribute("Job", jobData.Name)
            player:SetAttribute("JobId", jobData.Id)
            player:SetAttribute("MainTag", jobData.Tag)
            
            print("[JOB] " .. player.Name .. " entrou no job via menu: " .. jobData.Name)
            -- USER REQUEST: EMPREGO ACEITO COM SUCESSO
            JobEvent:FireClient(player, "NOTIFY", {Text = "EMPREGO ACEITO COM SUCESSO! (" .. jobData.Name:upper() .. ")", Type = "SUCCESS"})
        end
    elseif action == "DELIVER_ALL_BAGS" then
        local count = params
        if player:GetAttribute("JobId") == "garbage" and count > 0 then
            local leaderstats = player:FindFirstChild("leaderstats")
            local cash = leaderstats and leaderstats:FindFirstChild("Dinheiro")
            
            if cash then
                local pay = count * 50
                cash.Value += pay
                JobEvent:FireClient(player, "NOTIFY", {Text = "ENTREGA REALIZADA! Você entregou " .. count .. " sacos e ganhou R$" .. pay, Type = "SUCCESS"})
                print("[JOB] " .. player.Name .. " entregou " .. count .. " sacos e recebeu R$" .. pay)
            end
        end
    end
end)

print("[JOB] Sistema de empregos (SERVER PROMPTS) iniciado com segurança.")
