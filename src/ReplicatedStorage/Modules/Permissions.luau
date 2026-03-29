--[[
    PERMISSIONS CONFIGURATION (ACL V1.0)
    Shared definitions for Tags and Permission mappings.
    Location: src/ReplicatedStorage/Modules/Permissions.luau
]]

local Permissions = {}

-- TAG DEFINITIONS
-- Prefix: Appears in chat/above head
-- Color: HEX color for UI elements
Permissions.Tags = {
    ["admin"] = {
        Prefix = "[ADMIN]",
        Name = "Admin",
        Color = Color3.fromRGB(255, 60, 60), -- Red
        Level = 100, -- Hierarchy
    },
    ["mod"] = {
        Prefix = "[MOD]",
        Name = "Moderador",
        Color = Color3.fromRGB(200, 60, 255), -- Purple
        Level = 50,
    },
    ["police"] = {
        Prefix = "[POLÍCIA]",
        Name = "Policial",
        Color = Color3.fromRGB(60, 150, 255), -- Blue
        Level = 20,
    },
    ["medic"] = {
        Prefix = "[MÉDICO]",
        Name = "Paramédico",
        Color = Color3.fromRGB(60, 255, 120), -- Green
        Level = 15,
    },
    ["civil"] = {
        Prefix = "[CIVIL]",
        Name = "Cidadão",
        Color = Color3.fromRGB(200, 200, 200), -- Grey
        Level = 0,
    },
}

-- PERMISSION MAPPING
-- Permission: Access name
-- Allowed: List of tags permitted to use it
Permissions.Map = {
    ["kick_player"] = {"admin", "mod"},
    ["ban_player"] = {"admin"},
    ["spawn_item"] = {"admin", "mod"},
    ["use_police_tools"] = {"police", "admin"},
    ["open_admin_panel"] = {"admin", "mod"},
    ["revive_player"] = {"medic", "admin", "mod"},
}

return Permissions
