--[[
    ITEM MODULE (V1.0)
    Central library of all items in the game.
    Location: src/ReplicatedStorage/Modules/ItemModule.luau
]]

local ItemModule = {}

ItemModule.Items = {
    ["apple"] = {
        Id = "apple",
        Name = "Maçã",
        Icon = "rbxassetid://15444648435", 
        Type = "FOOD",
        Description = "Recupera 10 de fome.",
        MaxStack = 10,
    },
    ["water"] = {
        Id = "water",
        Name = "Água",
        Icon = "rbxassetid://15444648286", 
        Type = "DRINK",
        Description = "Recupera 15 de sede.",
        MaxStack = 5,
    },
    ["bread"] = {
        Id = "bread",
        Name = "Pão",
        Icon = "rbxassetid://15394145620", 
        Type = "FOOD",
        Description = "Recupera 20 de fome.",
        MaxStack = 5,
    },
    ["radio"] = {
        Id = "radio",
        Name = "Rádio",
        Icon = "rbxassetid://10882456071", 
        Type = "TOOL",
        Description = "Comunicação rápida.",
        MaxStack = 1,
    },
    ["garbage_bag"] = {
        Id = "garbage_bag",
        Name = "Saco de Lixo",
        Icon = "rbxassetid://91893916034813",
        Type = "QUEST",
        Description = "Lixo coletado das ruas.",
        MaxStack = 50,
    },
}

function ItemModule.Get(id)
    return ItemModule.Items[id]
end

return ItemModule
