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
        Icon = "rbxassetid://10882455117", -- Verified Apple
        Type = "FOOD",
        Description = "Recupera 10 de fome.",
        MaxStack = 10,
    },
    ["water"] = {
        Id = "water",
        Name = "Água",
        Icon = "rbxassetid://10882455855", -- Verified Water
        Type = "DRINK",
        Description = "Recupera 15 de sede.",
        MaxStack = 5,
    },
    ["bread"] = {
        Id = "bread",
        Name = "Pão",
        Icon = "rbxassetid://10882455323", -- Verified Bread
        Type = "FOOD",
        Description = "Recupera 20 de fome.",
        MaxStack = 5,
    },
    ["radio"] = {
        Id = "radio",
        Name = "Rádio",
        Icon = "rbxassetid://10882456071", -- Verified Radio
        Type = "TOOL",
        Description = "Comunicação rápida.",
        MaxStack = 1,
    },
}

function ItemModule.Get(id)
    return ItemModule.Items[id]
end

return ItemModule
