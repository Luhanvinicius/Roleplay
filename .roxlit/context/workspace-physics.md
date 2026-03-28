# Workspace & Physics

## Part Properties

| Property | Type | Notes |
|----------|------|-------|
| `Size` | Vector3 | Min 0.05 per axis, max 2048 |
| `Position` | Vector3 | World position of the part's center |
| `CFrame` | CFrame | Position + orientation (preferred over Position) |
| `Anchored` | boolean | If true, physics doesn't affect this part |
| `CanCollide` | boolean | If true, other parts collide with it |
| `CanQuery` | boolean | If true, raycasts can hit it |
| `CanTouch` | boolean | If true, .Touched event fires |
| `Transparency` | number | 0 = opaque, 1 = invisible |
| `Material` | Enum.Material | SmoothPlastic, Wood, Metal, Glass, etc. |
| `Color` | Color3 | Use Color3.fromRGB() or Color3.fromHex() |
| `Massless` | boolean | If true, doesn't contribute to assembly mass |

## Part Shapes — Default Orientations

Roblox shapes have specific default orientations. Getting these wrong causes wheels to stand upright, headlights to face sideways, etc.

**Cylinder** (`Enum.PartType.Cylinder`):
- Default `Orientation = (0, 0, 0)`: axis along **X** — circular faces point **left/right** (±X)
- For **wheels**: use `(0, 0, 0)` — circular face visible from the side. This is already correct by default
- For **headlights facing forward**: use `(0, -90, 0)` — circular face points along Z (forward)
- For **pipes/columns standing upright**: use `(0, 0, 90)` — circular face points up/down

```luau
-- WHEEL (circular face points sideways ±X) — default orientation is correct
wheel.Shape = Enum.PartType.Cylinder
wheel.Orientation = Vector3.new(0, 0, 0)

-- HEADLIGHT (circular face points forward ±Z)
headlight.Shape = Enum.PartType.Cylinder
headlight.Orientation = Vector3.new(0, -90, 0)

-- COLUMN/PIPE (circular face points up ±Y)
pipe.Shape = Enum.PartType.Cylinder
pipe.Orientation = Vector3.new(0, 0, 90)
```

**Wedge** (`Enum.PartType.Wedge`):
- Slope faces **+Z** direction by default

**NEVER guess cylinder orientation — refer to this table.** The most common mistake is rotating wheels to `(0, -90, 90)` which makes them stand upright like columns.

## Placement — NEVER Build at Origin

The SpawnLocation is typically at or near `(0, 0, 0)`. **NEVER place new objects at the origin** — they will overlap with the spawn point.

Always offset new constructions. For vehicles, furniture, buildings, etc., place them at least 20-30 studs away from the spawn:

```luau
-- BAD: Right on top of spawn
model:PivotTo(CFrame.new(0, 0, 0))

-- GOOD: Offset from spawn
model:PivotTo(CFrame.new(30, 0, 20))
```

## Sounds and Asset IDs

**NEVER invent or guess Roblox asset IDs.** Using a wrong ID causes `Failed to load sound: Asset type does not match requested type` at runtime.

### How to find valid asset IDs

**Search the web** for the sound you need. Use queries like:
- `roblox car horn sound id site:robloxsong.com`
- `roblox explosion sound effect id`
- `roblox [description] sound id free`

Reliable sources for Roblox sound IDs:
- `robloxsong.com` — searchable database of audio IDs
- `create.roblox.com` — official Roblox Creator Hub / Toolbox
- `robloxden.com/music-codes` — categorized sound effects

**ALWAYS search for real IDs — NEVER make one up.** If you cannot find a valid ID, create the Sound instance without SoundId and tell the user to find one in Studio's Toolbox.

```luau
-- BAD: Invented asset ID — will fail
sound.SoundId = "rbxassetid://5765826065"

-- GOOD: Searched and found a verified ID
sound.SoundId = "rbxassetid://VERIFIED_ID_FROM_SEARCH"

-- ALSO GOOD: If you can't find one, leave it for the user
local sound = Instance.new("Sound")
sound.Name = "Horn"
sound.Parent = vehicleSeat
-- Tell the user: "Find a horn sound in Studio's Toolbox and paste the asset ID"
```

This rule applies to ALL asset types: sounds, images, meshes, animations. Never guess any `rbxassetid://` ID.

## Vehicles — Use Existing Community Chassis Systems

**NEVER build a vehicle physics system from scratch.** Vehicle physics in Roblox is extremely complex — suspension, steering, torque balance, stability, wheel friction — and the community has spent YEARS building open-source systems that handle all of this.

### Step 1: Search for an Existing Chassis System

Before writing a single line of vehicle code, **search the web** for existing open-source chassis systems:

- Search: `roblox open source vehicle chassis system site:devforum.roblox.com`
- Search: `roblox A-Chassis tutorial`
- Search: `roblox free car model with chassis`

**A-Chassis** is the most popular and battle-tested community vehicle system. It handles:
- Suspension (spring constraints)
- Steering with proper Ackermann geometry
- Torque curves and gear ratios
- Anti-roll, stability
- Sounds (engine, horn, brakes)
- Mobile/gamepad input
- Everything that takes weeks to build from scratch

Other options: Egomoose chassis, community free models on the Toolbox with working physics.

### Step 2: Tell the User About Licensing

**Always mention licensing** when recommending community systems:
- Most Roblox community chassis systems are shared freely on DevForum or Toolbox
- Check the original post/model for license terms (most are "free to use, credit appreciated")
- If unclear, tell the user to check the original source before using in a published game
- NEVER claim a community system is yours — always credit the original creator

### Step 3: Chassis = Base, You Build Everything Else

The open-source chassis handles the hard part: making the car **drive** (physics, suspension, steering, torque). Everything else is YOUR job:

- **Body/appearance**: build the car body, doors, windows, spoilers with `run_code`
- **Lights**: headlights, taillights, brake lights, turn signals (PointLight, SpotLight, Neon material)
- **Sounds**: engine, horn, brakes, wind (Sound instances with proper RollOff)
- **Tuning**: adjust speed, torque, suspension stiffness, gear ratios in the chassis config
- **Game-specific features**: weapons, boost/nitro, damage system, fuel, custom UI (speedometer, minimap)
- **Visual effects**: exhaust particles, tire smoke, speed lines

The chassis is the foundation. The user's vision for THEIR car (semi-realistic, arcade, combat vehicle, etc.) is built on top.

### Common Mistakes When Customizing Vehicles

Even with a community chassis, the AI gets these wrong constantly when adding/modifying parts:

- **VehicleSeat faces -Z** (LookVector = -Z). The vehicle front MUST align with the seat's -Z. If the seat faces backwards, the controls are inverted.
- **Cabin walls need CanCollide = false**. If the seat is inside an enclosed cabin, the player's character can't reach it. Set `CanCollide = false` on cabin parts (keep `Transparency = 0` so they're still visible).
- **Wheel cylinders**: axis along X by default. `Orientation = (0, 0, 0)` = correct for wheels. `(0, -90, 0)` = wrong (faces forward like a headlight).
- **Headlight cylinders**: `Orientation = (0, -90, 0)` = circular face points forward. Add a `SpotLight` or `PointLight` inside.
- **ALL vehicle parts must be Anchored = false** — anchored parts block physics movement.
- **Log everything with Debug.print()** when adding custom scripts to vehicles.

## CFrame: ALWAYS Use for Positioning Assemblies

When parts are welded together (an "assembly"), setting `Position` only moves that one part and breaks welds. Use `CFrame` instead:

```luau
-- BAD: Breaks welds in assemblies
part.Position = Vector3.new(0, 10, 0)

-- GOOD: Moves the entire assembly correctly
part.CFrame = CFrame.new(0, 10, 0)

-- Move a model (set PrimaryPart first!)
model.PrimaryPart = model:FindFirstChild("MainPart")
model:PivotTo(CFrame.new(0, 10, 0))
```

## Common CFrame Operations

```luau
-- Create at position
local cf = CFrame.new(10, 5, -20)

-- Create at position, looking at target
local cf = CFrame.lookAt(Vector3.new(0, 10, 0), Vector3.new(10, 0, 0))

-- Rotate (angles in radians)
local cf = CFrame.Angles(0, math.rad(90), 0) -- 90° around Y axis

-- Combine position + rotation
local cf = CFrame.new(10, 5, 0) * CFrame.Angles(0, math.rad(45), 0)

-- Relative offset (move 5 studs forward in the part's facing direction)
local newCf = part.CFrame * CFrame.new(0, 0, -5) -- -Z is forward

-- Get look direction
local lookVector = part.CFrame.LookVector -- Unit vector pointing forward

-- Lerp between two CFrames (smooth interpolation)
local result = cf1:Lerp(cf2, 0.5) -- Halfway between cf1 and cf2
```

## Raycasting

```luau
local origin = Vector3.new(0, 50, 0)
local direction = Vector3.new(0, -100, 0) -- Downward

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { character } -- Ignore the player's character

local result = workspace:Raycast(origin, direction, params)
if result then
    local hitPart = result.Instance
    local hitPosition = result.Position
    local hitNormal = result.Normal
    local hitMaterial = result.Material
end
```

## Collision Groups

```luau
local PhysicsService = game:GetService("PhysicsService")

-- Register groups (do this once, usually in a server script)
PhysicsService:RegisterCollisionGroup("Players")
PhysicsService:RegisterCollisionGroup("Bullets")

-- Set collision rules
PhysicsService:CollisionGroupSetCollidable("Players", "Bullets", false) -- Bullets pass through players

-- Assign parts to groups
part.CollisionGroup = "Players"
bullet.CollisionGroup = "Bullets"
```

## Terrain

```luau
local terrain = workspace.Terrain

-- Fill a region with material
local region = Region3.new(
    Vector3.new(-50, 0, -50), -- Min corner
    Vector3.new(50, 10, 50)   -- Max corner
)
terrain:FillRegion(region:ExpandToGrid(4), 4, Enum.Material.Grass)

-- Fill a sphere
terrain:FillBall(Vector3.new(0, 10, 0), 20, Enum.Material.Water)

-- Read terrain at a position
local material, occupancy = terrain:ReadVoxels(region:ExpandToGrid(4), 4)
```

## PrimaryPart

Every Model that you want to move should have a PrimaryPart set:

```luau
-- Set it
model.PrimaryPart = model:FindFirstChild("RootPart")

-- Then move the entire model
model:PivotTo(CFrame.new(0, 10, 0))

-- Get model's position
local modelCFrame = model:GetPivot()
```

## Workspace Properties

| Property | Default | Notes |
|----------|---------|-------|
| `Gravity` | 196.2 | Studs/sec². Earth-like gravity |
| `FallenPartsDestroyHeight` | -500 | Y level where parts are destroyed |
| `StreamingEnabled` | true | Instance streaming for large places |

## Instance Organization

ALWAYS group related parts into a Model. Never leave loose Parts or Scripts in Workspace root.

### Structure Pattern

```
-- GOOD: Everything grouped in a Model
Door (Model, PrimaryPart = DoorPart)
  ├── DoorPart (Part, the part that moves)
  │   └── ProximityPrompt (triggers interaction)
  ├── Frame (Part)
  ├── Wall (Part)
  └── DoorController (Script, controls this door)

-- BAD: Loose parts scattered in Workspace
Workspace/
  Door (Part)
  DoorFrame (Part)
  DoorWall (Part)
  DoorController (Script)  ← where does this belong? unclear
```

### Rules

- **Group related parts in a Model**: Door + frame + wall + script = one Model
- **Set PrimaryPart**: Every Model needs a PrimaryPart for `PivotTo()` to work
- **Scripts inside their Model**: A script that controls a door goes inside the Door Model. Game-wide scripts go in ServerScriptService
- **Name descriptively**: `DoorPart`, `Frame`, `Wall` — not `Part`, `Part2`
- **Nested Models for complex objects**: A house could have sub-Models for each room, each door, etc.

```luau
-- Creating a well-organized Model
local doorModel = Instance.new("Model")
doorModel.Name = "Door"
doorModel.Parent = workspace

local doorPart = Instance.new("Part")
doorPart.Name = "DoorPart"
doorPart.Parent = doorModel

doorModel.PrimaryPart = doorPart -- ALWAYS set this

local prompt = Instance.new("ProximityPrompt")
prompt.Parent = doorPart -- Prompt goes on the interactable part
```

### Script Placement Guide

| Script type | Where it goes | Example |
|-------------|---------------|---------|
| Controls a specific object | Inside that object's Model | DoorController inside Door Model |
| Game-wide system | `src/ServerScriptService/` | RoundManager, DataSaveSystem |
| Player-specific client logic | `src/StarterPlayer/StarterPlayerScripts/` | CameraController, InputHandler |
| Character-specific logic | `src/StarterPlayer/StarterCharacterScripts/` | AnimationController |
| Shared utilities | `src/ReplicatedStorage/` | Utility modules used by both server and client |
| GUI logic | `src/StarterGui/` | Menu handlers, HUD updates |

## Z-Fighting (Overlapping Surfaces)

When two surfaces occupy the same position, the renderer flickers between them (Z-fighting). This is common when building frames, walls, doors, and decorative trim.

**ALWAYS offset overlapping surfaces by at least 0.01 studs.** Or make one part slightly thicker so surfaces don't share the same plane.

```luau
-- BAD: Wall and frame share the same surface — Z-fighting
wall.Size = Vector3.new(10, 10, 1)
frame.Size = Vector3.new(2, 7, 1) -- Same depth as wall
frame.Position = wall.Position -- Surfaces overlap

-- GOOD: Frame is slightly thicker than the wall
wall.Size = Vector3.new(10, 10, 1)
frame.Size = Vector3.new(2, 7, 1.05) -- 0.05 studs thicker — no overlap
frame.Position = wall.Position
```

Rules:
- **Frames/trim around doors or windows**: Make the frame 0.05–0.1 studs thicker than the wall on each visible side
- **Decals on Parts**: Use Decal or SurfaceGui objects instead of overlapping thin Parts
- **Floors on terrain**: Raise floor parts at least 0.05 studs above terrain level

## Anti-Patterns

- **NEVER set Position on welded parts**: Use CFrame or PivotTo
- **NEVER forget to set PrimaryPart on models**: PivotTo won't work correctly without it
- **NEVER use deprecated BodyVelocity/BodyForce**: Use LinearVelocity, AlignPosition, VectorForce constraints instead
- **NEVER create thousands of unanchored parts**: Causes massive physics lag. Anchor parts that don't need physics
- **NEVER place two surfaces at the exact same position**: Causes Z-fighting (texture flickering). Offset by at least 0.01 studs
