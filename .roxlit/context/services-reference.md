# Services Quick Reference

## Lighting

| Property | Type | Range/Values | Default |
|----------|------|-------------|---------|
| `Ambient` | Color3 | RGB color | (127, 127, 127) |
| `Brightness` | number | 0–10 | 2 |
| `ColorShift_Bottom` | Color3 | RGB | (0, 0, 0) |
| `ColorShift_Top` | Color3 | RGB | (0, 0, 0) |
| `EnvironmentDiffuseScale` | number | 0–1 | 1 |
| `EnvironmentSpecularScale` | number | 0–1 | 1 |
| `GlobalShadows` | boolean | | true |
| `OutdoorAmbient` | Color3 | RGB | (127, 127, 127) |
| `ClockTime` | number | 0–24 | 14 |
| `GeographicLatitude` | number | -90 to 90 | 41.733 |
| `TimeOfDay` | string | "HH:MM:SS" | "14:00:00" |
| `Technology` | Enum.Technology | ShadowMap, Future, Voxel | ShadowMap |

### Post-Processing Effects (children of Lighting)

- `BloomEffect`: Intensity, Size, Threshold
- `BlurEffect`: Size (0–56)
- `ColorCorrectionEffect`: Brightness, Contrast, Saturation, TintColor
- `DepthOfFieldEffect`: FarIntensity, FocusDistance, InFocusRadius, NearIntensity
- `SunRaysEffect`: Intensity, Spread
- `Atmosphere`: Density, Offset, Color, Decay, Glare, Haze

## SoundService

| Property | Type | Default |
|----------|------|---------|
| `AmbientReverb` | Enum.ReverbType | NoReverb |
| `DistanceFactor` | number | 3.33 |
| `DopplerScale` | number | 1 |
| `RolloffScale` | number | 1 |
| `RespectFilteringEnabled` | boolean | true |

### Sound Properties

| Property | Type | Notes |
|----------|------|-------|
| `SoundId` | string | `"rbxassetid://123456"` |
| `Volume` | number | 0–10, default 0.5 |
| `PlaybackSpeed` | number | 0.01–10, default 1 |
| `Looped` | boolean | default false |
| `RollOffMode` | Enum.RollOffMode | Inverse, Linear, InverseTapered, LinearSquare |
| `RollOffMaxDistance` | number | Max hearing distance |
| `RollOffMinDistance` | number | Distance where falloff starts |
| `PlayOnRemove` | boolean | Plays when removed from DataModel |

## Common Enums

### Enum.Material (for Parts)
`Plastic` `SmoothPlastic` `Wood` `WoodPlanks` `Marble` `Slate` `Concrete` `Granite` `Brick` `Pebble` `Cobblestone` `CorrodedMetal` `DiamondPlate` `Foil` `Metal` `Grass` `Ice` `Sand` `Fabric` `Glass` `Neon` `ForceField` `LeafyGrass` `Limestone` `Pavement` `Asphalt` `Basalt` `CrackedLava` `Glacier` `Ground` `Mud` `Rock` `Salt` `Sandstone` `Snow`

### Enum.PartType (for Part.Shape)
`Block` `Ball` `Cylinder` `Wedge` `CornerWedge`

### Enum.HumanoidStateType
`Running` `Jumping` `Freefall` `Climbing` `Swimming` `Dead` `Physics` `Seated` `StrafingNoPhysics` `Ragdoll` `GettingUp` `FallingDown` `Landed` `PlatformStanding`

### Enum.KeyCode (common keys)
`W` `A` `S` `D` `Space` `LeftShift` `LeftControl` `E` `F` `Q` `R` `Tab` `Return` `Escape` `One` through `Nine` `F1` through `F12`

### Enum.UserInputType
`MouseButton1` `MouseButton2` `MouseButton3` `MouseMovement` `MouseWheel` `Touch` `Keyboard` `Gamepad1`

### Enum.EasingStyle (for TweenService)
`Linear` `Sine` `Back` `Quad` `Quart` `Quint` `Bounce` `Elastic` `Exponential` `Circular` `Cubic`

### Enum.EasingDirection
`In` `Out` `InOut`

## TweenService

```luau
local TweenService = game:GetService("TweenService")

local tweenInfo = TweenInfo.new(
    1,                          -- Duration (seconds)
    Enum.EasingStyle.Quad,      -- Easing style
    Enum.EasingDirection.Out,   -- Easing direction
    0,                          -- RepeatCount (0 = no repeat, -1 = infinite)
    false,                      -- Reverses
    0                           -- DelayTime
)

local tween = TweenService:Create(part, tweenInfo, {
    Position = Vector3.new(0, 20, 0),
    Transparency = 0.5,
})

tween:Play()
tween.Completed:Wait() -- Yields until done
```

## RunService

| Event | When it fires | Context |
|-------|--------------|---------|
| `Heartbeat` | Every frame, after physics | Server + Client |
| `RenderStepped` | Every frame, before rendering | **Client only** |
| `Stepped` | Every frame, before physics | Server + Client |

```luau
-- Check environment
RunService:IsServer()  -- true on server
RunService:IsClient()  -- true on client
RunService:IsStudio()  -- true in Studio (both server and client)
```

## UserInputService (Client Only)

```luau
local UIS = game:GetService("UserInputService")

UIS.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
    if gameProcessed then return end -- Ignore if the user is typing in chat, etc.

    if input.KeyCode == Enum.KeyCode.E then
        -- E was pressed
    end
end)

-- Check if a key is held
local isShiftHeld = UIS:IsKeyDown(Enum.KeyCode.LeftShift)

-- Detect input device
local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
```
