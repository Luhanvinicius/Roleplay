# Replication

## The Core Rule

**FilteringEnabled is always on.** The client CANNOT modify the server's DataModel. Changes the client makes to instances are local-only (other clients and the server don't see them).

## What Replicates (Server → Client)

| Container | Replicates to clients? | Notes |
|-----------|----------------------|-------|
| `Workspace` | Yes | All descendants replicate |
| `Lighting` | Yes | Properties + descendants |
| `ReplicatedFirst` | Yes | Loads before anything else |
| `ReplicatedStorage` | Yes | Shared modules and assets |
| `StarterGui` | Yes | Cloned into PlayerGui on spawn |
| `StarterPack` | Yes | Cloned into Backpack on spawn |
| `StarterPlayer` | Yes | StarterPlayerScripts, StarterCharacterScripts |
| `SoundService` | Yes | Ambient sounds |
| `Chat` | Yes | Chat system |
| `Teams` | Yes | Team data |

## What Does NOT Replicate (Server-Only)

| Container | Notes |
|-----------|-------|
| `ServerScriptService` | Server scripts — clients NEVER see these |
| `ServerStorage` | Server assets — clients NEVER see these |

**NEVER put secrets, admin tools, or server logic in ReplicatedStorage.** Exploiters can read everything that replicates.

## Client → Server: Nothing Replicates Automatically

Changes made on the client do NOT reach the server. To send data from client to server, use:
- `RemoteEvent:FireServer()` for one-way messages
- `RemoteFunction:InvokeServer()` for request-response

## Property Replication Direction

| Scenario | What happens |
|----------|-------------|
| Server sets `part.Color` | Change replicates to ALL clients |
| Client sets `part.Color` | Only visible to THAT client. Server and other clients see the old color |
| Server creates an Instance in Workspace | Replicates to all clients |
| Client creates an Instance in Workspace | Only visible to that client |
| Server destroys an Instance | Destroyed for everyone |
| Client destroys a replicated Instance | Only hidden locally, server still has it |

## RunContext (Modern Script Execution)

Instead of Script vs LocalScript, modern Roblox uses `RunContext`:

| RunContext | Where it runs | Equivalent to |
|-----------|---------------|---------------|
| `Server` | Server only | Script |
| `Client` | Each client | LocalScript |
| `Legacy` | Depends on container | Old behavior |

With Rojo, file extensions determine this:
- `*.server.luau` → RunContext.Server
- `*.client.luau` → RunContext.Client
- `*.luau` → ModuleScript (runs where required from)

## Common Replication Mistakes

### Mistake 1: Putting server data in ReplicatedStorage
```luau
-- BAD: Clients can see admin list
local admins = ReplicatedStorage.AdminList -- Exploiters read this

-- GOOD: Keep it in ServerStorage or ServerScriptService
local admins = ServerStorage.AdminList
```

### Mistake 2: Trusting client-side changes
```luau
-- BAD: Client sets their own health (server doesn't see this)
-- In a LocalScript:
humanoid.Health = 999 -- Only visual, server still has the real value

-- GOOD: Use a RemoteEvent to request server-side changes
```

### Mistake 3: Expecting client changes to sync to other clients
```luau
-- BAD: Creating a part on the client thinking others will see it
-- In a LocalScript:
local part = Instance.new("Part")
part.Parent = workspace -- Only THIS client sees it

-- GOOD: Fire a remote, let the server create it
```

## StreamingEnabled

When `workspace.StreamingEnabled = true` (default for new places):
- Clients only receive instances near their character
- Distant parts/models are not loaded on the client
- Use `WaitForChild` or `StreamingTarget` if you need specific instances
- `workspace:GetPartBoundsInRadius()` only returns loaded parts on client
