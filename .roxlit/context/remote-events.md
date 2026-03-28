# RemoteEvent & RemoteFunction

## The #1 Rule

**The server MUST validate ALL input from the client.** Exploiters can fire any RemoteEvent with any arguments. Never trust the client.

## OnServerEvent: First Argument is Always Player

```luau
-- SERVER
remote.OnServerEvent:Connect(function(player: Player, arg1, arg2)
    -- `player` is injected by the engine — the client cannot spoof it
    -- arg1, arg2... are what the client sent — NEVER trust them
end)

-- CLIENT
remote:FireServer(arg1, arg2) -- Do NOT send the player, it's automatic
```

## Type Checking Arguments

Exploiters can send any Luau type. Always validate:

```luau
remote.OnServerEvent:Connect(function(player: Player, targetName: unknown, amount: unknown)
    -- Validate types
    if typeof(targetName) ~= "string" then return end
    if typeof(amount) ~= "number" then return end

    -- Validate ranges
    if amount ~= amount then return end -- NaN check
    if amount <= 0 or amount > 100 then return end
    if math.floor(amount) ~= amount then return end -- Integer check
    if #targetName > 50 then return end -- Length check

    -- Now safe to use
end)
```

## Rate Limiting

Prevent exploiters from spamming remotes:

```luau
local lastFired: { [Player]: number } = {}
local COOLDOWN = 0.5 -- seconds

remote.OnServerEvent:Connect(function(player: Player, ...)
    local now = os.clock()
    if lastFired[player] and now - lastFired[player] < COOLDOWN then
        return -- Too fast, ignore
    end
    lastFired[player] = now

    -- Process the event...
end)

-- Clean up on leave
Players.PlayerRemoving:Connect(function(player: Player)
    lastFired[player] = nil
end)
```

## Complete Pattern: Damage System

```luau
-- SERVER (ServerScriptService)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local damageRemote = Instance.new("RemoteEvent")
damageRemote.Name = "RequestDamage"
damageRemote.Parent = ReplicatedStorage

local MAX_DAMAGE = 50
local MAX_RANGE = 20
local COOLDOWN = 0.3

local lastAttack: { [Player]: number } = {}

damageRemote.OnServerEvent:Connect(function(player: Player, targetPlayer: unknown)
    -- 1. Rate limit
    local now = os.clock()
    if lastAttack[player] and now - lastAttack[player] < COOLDOWN then
        return
    end
    lastAttack[player] = now

    -- 2. Validate argument type (exploiters could send anything)
    if typeof(targetPlayer) ~= "Instance" or not targetPlayer:IsA("Player") then
        return
    end
    local target: Player = targetPlayer :: Player

    -- 3. Validate target exists and is alive
    local targetChar = target.Character
    local attackerChar = player.Character
    if not targetChar or not attackerChar then return end

    local targetHumanoid = targetChar:FindFirstChildOfClass("Humanoid")
    local attackerHumanoid = attackerChar:FindFirstChildOfClass("Humanoid")
    if not targetHumanoid or targetHumanoid.Health <= 0 then return end
    if not attackerHumanoid or attackerHumanoid.Health <= 0 then return end

    -- 4. Validate range (server-side distance check)
    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
    local attackerRoot = attackerChar:FindFirstChild("HumanoidRootPart")
    if not targetRoot or not attackerRoot then return end

    local distance = (targetRoot.Position - attackerRoot.Position).Magnitude
    if distance > MAX_RANGE then return end

    -- 5. Apply damage (server-authoritative)
    targetHumanoid:TakeDamage(MAX_DAMAGE)
end)

Players.PlayerRemoving:Connect(function(player: Player)
    lastAttack[player] = nil
end)
```

## RemoteFunction Caveats

- `InvokeClient` is **dangerous**: if the client errors or disconnects, the server thread hangs forever
- NEVER use `InvokeClient` in production. Use RemoteEvent + RemoteEvent for two-way communication
- `InvokeServer` is safe: the server always responds (or errors, which you can pcall)

```luau
-- SAFE: Client invokes server
local result = remoteFunc:InvokeServer(someArg)

-- DANGEROUS: Server invokes client — AVOID
-- remoteFunc:InvokeClient(player, someArg) -- Can hang forever
```

## Anti-Patterns

- **NEVER create RemoteEvents from the client**: Exploiters control client-created instances
- **NEVER use RemoteEvent.Name to determine action**: Use separate remotes or validate a string action parameter
- **NEVER pass functions through remotes**: Functions cannot cross the network boundary
- **NEVER assume argument count**: Exploiters can send more or fewer arguments than expected
