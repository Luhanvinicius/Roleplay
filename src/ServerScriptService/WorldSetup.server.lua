-- MODULES
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local JobEvent = ReplicatedStorage:WaitForChild("JobEvent")

local function addPrompt(parent, objectText, actionText, actionName, hold)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "JobPrompt"
    prompt.ObjectText = objectText
    prompt.ActionText = actionText
    prompt.HoldDuration = hold or 0
    prompt.MaxActivationDistance = 15
    prompt.RequiresLineOfSight = false
    prompt.Parent = parent
    
    -- We'll fire the existing JobEvent or allow JobService to find these prompts
    return prompt
end

local function createHologram(name, position, color, text, promptText, meshId, isPhysical)
    local part = Instance.new("Part")
    part.Name = name
    part.Position = position
    part.Size = Vector3.new(4, 1, 4)
    part.Anchored = true
    part.CanCollide = true
    part.Parent = Workspace
    
    if isPhysical then
        -- REAL PHYSICAL OBJECT (NOT HOLOGRAM)
        part.Color = Color3.fromRGB(120, 120, 120) -- Metallic Gray
        part.Material = Enum.Material.Metal
        part.Transparency = 0
    else
        -- HOLOGRAM STYLE
        part.Color = color
        part.Material = Enum.Material.Neon
        part.Transparency = meshId and 0.8 or 0.5
    end
    
    if meshId then
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshId = meshId
        mesh.Scale = isPhysical and Vector3.new(1, 1, 1) or Vector3.new(4, 4, 4)
        mesh.Parent = part
    end
    
    addPrompt(part, text, promptText, name)
    
    -- Visual Floating Logic (Billboard Label)
    if not isPhysical or text then -- Always show label if text is provided
        -- Text UI
        local bbVal = Instance.new("BillboardGui")
        bbVal.Size = UDim2.fromOffset(250, 50)
        -- Higher offset for the physical mesh
        bbVal.StudsOffset = isPhysical and Vector3.new(0, 8, 0) or (meshId and Vector3.new(0, 6, 0) or Vector3.new(0, 5, 0))
        bbVal.AlwaysOnTop = true
        bbVal.Parent = part
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextSize = 25
        label.Font = Enum.Font.GothamBlack
        label.Text = text:upper()
        label.Parent = bbVal
        
        if not isPhysical then
            -- Only add rotating parts for non-physical holograms
            if not meshId then
                local float = Instance.new("Part")
                float.Name = "FloatPart"
                float.Position = position + Vector3.new(0, 3, 0)
                float.Size = Vector3.new(1.5, 1.5, 1.5)
                float.Anchored = true
                float.CanCollide = false
                float.Material = Enum.Material.Neon
                float.Color = color
                float.Transparency = 0.4
                float.Parent = part
                
                task.spawn(function()
                    while part.Parent do
                        float.CFrame = float.CFrame * CFrame.Angles(0, math.rad(2), 0)
                        task.wait()
                    end
                end)
            end
        end
    end
    
    return part
end

-- SPAWN POINTS (USER COORDINATES)
local jobCenter = Vector3.new(-118.63, 22.31, -74.21)
local depositCenter = Vector3.new(134.04, 21.61, -685.83)

-- 1. CENTRO DE EMPREGOS: PEGUE SEU JOB (Azul)
createHologram("JobJoin_Garbage", jobCenter, Color3.fromRGB(0, 170, 255), "Centro de Empregos", "PEGAR EMPREGO")

-- 2. CENTRO DE EMPREGOS: PEDIR DEMISSÃO (Vermelho) - À direita do primeiro
createHologram("JobLeave", jobCenter + Vector3.new(6, 0, 0), Color3.fromRGB(255, 60, 60), "Se Demitir", "SAIR DO TRABALHO")

-- 3. DEPÓSITO DE LIXO: ENTREGA (Verde Metálico)
createHologram("GarbageDeposit", depositCenter, Color3.fromRGB(0, 255, 120), "Entrega da Coleta", "ENTREGAR LIXO", "rbxassetid://14718394543", true)

-- 4. LIXOS ESPALHADOS (Atrás do depósito)
for i = 1, 15 do
    local bin = Instance.new("Part")
    bin.Name = "TrashBin"
    -- Scatter behind (Negative Z or X depending on world orientation, we'll use a local spread)
    bin.Position = depositCenter + Vector3.new(math.random(-50, 50), 0.5, math.random(15, 60)) 
    bin.Size = Vector3.new(3, 3, 3)
    bin.Anchored = true
    bin.CanCollide = true
    bin.Material = Enum.Material.SmoothPlastic
    bin.Color = Color3.fromRGB(20, 20, 20)
    bin.Parent = Workspace
    
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshId = "rbxassetid://92598630"
    mesh.Scale = Vector3.new(5, 5, 5)
    mesh.Parent = bin
    
    addPrompt(bin, "LIXEIRA", "COLETAR", "COLLECT", 0.5)

    local bbVal = Instance.new("BillboardGui")
    bbVal.Size = UDim2.fromOffset(50, 50)
    bbVal.StudsOffset = Vector3.new(0, 6, 0)
    bbVal.AlwaysOnTop = true
    bbVal.Parent = bin
    
    local icon = Instance.new("ImageLabel")
    icon.Name = "Icon"
    icon.Size = UDim2.fromScale(0.8, 0.8)
    icon.BackgroundTransparency = 1
    icon.Image = "rbxassetid://10882456487" 
    icon.Parent = bbVal
end

print("[WORLD] Hologramas e pontos de trabalho criados com PROMPTS NO SERVIDOR.")
