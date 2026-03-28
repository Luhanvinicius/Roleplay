# Roxlit Context Packs

> Last updated: 2025-06 | Roblox Engine v638+

These files contain curated Roblox/Luau documentation to help you write correct code. **Read the relevant file before writing code** that touches that system.

## Available Packs

| File | Topic |
|------|-------|
| `datastore.md` | DataStoreService: throttling, session locking, retry patterns |
| `remote-events.md` | RemoteEvent/RemoteFunction: security, validation, rate limiting |
| `player-lifecycle.md` | PlayerAdded, CharacterAdded, respawn, death, BindToClose |
| `workspace-physics.md` | Parts, CFrame, terrain, collision groups, physics, vehicles (use community chassis first!) |
| `replication.md` | What replicates, FilteringEnabled rules, RunContext |
| `services-reference.md` | Service properties, enums, valid ranges |
| `studio-ui.md` | Studio UI: panel locations, testing modes, localized names, troubleshooting |

## How to Use

1. When asked to implement something involving a topic above, read that file first
2. Follow the patterns shown — they handle edge cases that commonly cause bugs
3. Pay attention to "NEVER" and "ALWAYS" callouts — these prevent the most common mistakes
4. When in doubt, prefer the server-authoritative pattern
