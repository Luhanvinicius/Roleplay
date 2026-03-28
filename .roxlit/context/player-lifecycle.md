# Player Lifecycle

## The Complete Flow

```
Player joins server
  └─ Players.PlayerAdded fires
       └─ player.CharacterAdded fires (character spawns)
            └─ Character has: Humanoid, HumanoidRootPart, Head, etc.
                 └─ Humanoid.Died fires (player dies)
                      └─ Character is destroyed after RespawnTime
                           └─ player.CharacterAdded fires again (respawn)

Player leaves server
  └─ Players.PlayerRemoving fires
       └─ Save data, clean up state
```

## PlayerAdded: Handle Existing Players

Players might already be in the server when your script runs (especially in Studio):

```luau
local Players = game:GetService("Players")

local function onPlayerAdded(player: Player)
    -- Setup logic here
    print(`{player.Name} joined`)

    -- Connect CharacterAdded
    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character)
    end)

    -- Handle character that already exists (rare, but possible)
    if player.Character then
        onCharacterAdded(player, player.Character)
    end
end

-- Connect for future players
Players.PlayerAdded:Connect(onPlayerAdded)

-- Handle players already in the server
for _, player in Players:GetPlayers() do
    task.spawn(onPlayerAdded, player)
end
```

## CharacterAdded: Safe Access to Parts

```luau
local function onCharacterAdded(player: Player, character: Model)
    -- WaitForChild is necessary — parts load asynchronously
    local humanoid = character:WaitForChild("Humanoid") :: Humanoid
    local rootPart = character:WaitForChild("HumanoidRootPart") :: BasePart

    -- Set properties
    humanoid.MaxHealth = 200
    humanoid.Health = 200

    -- Handle death
    humanoid.Died:Connect(function()
        print(`{player.Name} died`)
        -- Do NOT access character parts here — they may already be destroying
    end)
end
```

## NEVER Access Character Parts Without Checking

```luau
-- BAD: Character might be nil (player is respawning)
local root = player.Character.HumanoidRootPart -- Error if Character is nil

-- GOOD: Check at every step
local character = player.Character
if not character then return end
local root = character:FindFirstChild("HumanoidRootPart")
if not root then return end
-- Now safe to use root
```

## Respawn Handling

```luau
-- Change respawn time
Players.RespawnTime = 5 -- seconds (default is 5)

-- Do something specific on respawn (not first spawn)
local hasSpawned: { [Player]: boolean } = {}

player.CharacterAdded:Connect(function(character)
    if hasSpawned[player] then
        -- This is a respawn
        print(`{player.Name} respawned`)
    else
        -- First spawn
        hasSpawned[player] = true
    end
end)
```

## Animation Loading

```luau
local function onCharacterAdded(player: Player, character: Model)
    local humanoid = character:WaitForChild("Humanoid") :: Humanoid
    local animator = humanoid:WaitForChild("Animator") :: Animator

    -- Load animation
    local animAsset = Instance.new("Animation")
    animAsset.AnimationId = "rbxassetid://123456789"
    local animTrack = animator:LoadAnimation(animAsset)

    -- Play it
    animTrack:Play()

    -- Stop it later
    task.delay(3, function()
        animTrack:Stop()
    end)
end
```

## BindToClose: Save Data on Server Shutdown

The server shuts down when all players leave, during updates, or when force-closed. You have ~30 seconds:

```luau
local Players = game:GetService("Players")

Players.PlayerRemoving:Connect(function(player: Player)
    savePlayerData(player)
end)

-- BindToClose handles the case where the server shuts down
-- while players are still connected (Players.PlayerRemoving
-- might not fire for all players during a shutdown)
game:BindToClose(function()
    for _, player in Players:GetPlayers() do
        task.spawn(savePlayerData, player)
    end
    task.wait(3) -- Give saves time to complete
end)
```

## Anti-Patterns

- **NEVER assume Character exists**: Always nil-check `player.Character`
- **NEVER store references to character parts long-term**: The character is destroyed on death and a new one is created
- **NEVER use `player.Character = nil` to kill**: Use `humanoid.Health = 0` or `humanoid:TakeDamage()`
- **NEVER skip WaitForChild for character parts**: Parts load asynchronously, even HumanoidRootPart
