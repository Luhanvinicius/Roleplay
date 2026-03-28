# Roblox Studio UI

> Verified from actual Studio screenshots — Feb 2026, new Flexible UI (default since Jan 2026).

## How to Guide Users

**Studio may be in ANY language.** All menu names, button labels, and panel names are localized. The names in this document are the **English reference names** — the user may see completely different labels depending on their Studio language.

**Check the user's Studio language first:** Look in the project's AI context file (CLAUDE.md, .cursorrules, etc.) under "Your Notes" for a `Studio language:` entry. If it exists, use the correct localized names for that language. If it doesn't exist, **ask the user** what language their Studio is in, and tell them to add `Studio language: <language>` to the "Your Notes" section so you remember next time.

**Rules for giving UI directions:**
1. **Describe by position first**: "the 3rd group of icons in the toolbar" or "the far-left dropdown in the mezzanine"
2. **Describe by function**: "the panel where print() messages appear"
3. **Use English names only as reference** — when talking to the user, describe what the element does or where it is. If you know their Studio language, use the localized name. If not, describe by position/function and mention the English reference name in parentheses.
4. **Respond in the user's language** — always.

## Studio Layout — Three Zones at the Top

```
┌───────────────────────────────────────────────────────────────────────┐
│  File  Edit  View  Plugins  Test  Window  Help                        │  ← MENU BAR
├───────────────────────────────────────────────────────────────────────┤
│ [Test▾] ▶ ⏸▾ ⏹ ██ │ Home Avatar UI Script Model Plugins + │ [Collab] ⚙🔔👤 │ ← MEZZANINE
├───────────────────────────────────────────────────────────────────────┤
│  [Icon] [Icon] | [Icon] [Icon] | [Icon] ...  (changes per tab)       │  ← TOOLBAR
└───────────────────────────────────────────────────────────────────────┘
```

### 1. Menu Bar (topmost, below title bar)
Traditional dropdown menu: **File | Edit | View | Plugins | Test | Window | Help** (7 items).

Key menus:
- **Window**: Opens/closes ANY panel (Output, Explorer, Properties, etc.) — universal fallback when you can't find a panel
- **View**: Camera and viewport display options
- **Test**: Same testing options as the mezzanine play controls
- **There is no "View" tab** in the new UI — the old View tab was replaced by the Window menu

### 2. Mezzanine (below menu bar)
Three sections side by side:

**Left — Play/Test controls** (always visible regardless of tab):
- Test mode dropdown (4 options: Play, Run, Play Here, Start Server)
- Play ▶ (starts the selected test mode)
- Pause ⏸ (has dropdown: pause everything, or pause client only)
- Stop ⏹
- Switch Client/Server view (toggles the viewport between client and server perspective)
- **When a test is running**: a divider line appears and a **Step Forward** button shows up (advances one simulation frame — useful for debugging physics/animations frame by frame)

**Center — Tool tabs**: `Home | Avatar | UI | Script | Model | Plugins | +`
- The **+** button lets users create **custom toolbar tabs** with any combination of tools
- Clicking a tab changes the entire TOOLBAR row below
- Tabs are reorderable and customizable (right-click for options)

**Right — Account/collaboration**:
- Collaborate button (green), Settings gear, Notification bell, User avatar

### 3. Toolbar (below mezzanine)
A row of icon buttons that **changes entirely** based on which tab is selected. Buttons are grouped by function with thin vertical separators between groups.

## Toolbar Contents by Tab

### Home tab
1. **Transform**: Select, Move, Scale, Rotate, Transform, Geometric constraints + snap settings (studs increment, degree increment)
2. **Insert**: Part, Terrain, Character (rig), GUI, Script, Import
3. **Appearance**: Material, Color, Group, Lock, Anchor
4. **Panels**: Explorer, Properties, Toolbox, Asset Manager

### Model tab
1. **Transform**: Select, Move, Scale, Rotate, Transform, Geometric + snap (degrees)
2. **Pivot**: Pivot, Reset pivot
3. **Insert**: Part, Effect
4. **Constraints**: Connection, Constraint, Weld
5. **Appearance**: Material, Color, Group, Lock, Anchor
6. **Solid modeling**: Align, Union, Intersect, Separate, Negate

### Avatar tab
1. **Transform**: Select, Move, Scale, Rotate, Transform, Geometric + snap settings
2. **Avatar**: Avatar setup/import
3. **Character**: Character (rig builder), Configure, Animation, Accessory

### UI tab
1. **UI elements**: GUI (ScreenGui), Frame, Label, TextInput, Appearance, Layout, UIConstraint
2. **Editor**: UI Editor panel

### Script tab
1. **Navigation**: Back, Forward (navigate between script locations)
2. **Script tools**: Script (insert new), Format, Find, Go to Line
3. **Panels**: Command Bar, **Output** — this is the primary place to open Output
4. **Debugging**: Breakpoints, Call Stack, Watch/Inspector
5. **Analysis**: Script Analysis, Script Activity

### Plugins tab
Shows installed Studio plugins. After a **thicker separator line**, third-party plugins appear (e.g., Rojo, Roxlit installed by the launcher). Studio uses this visual separator to distinguish built-in tools from community/user-installed plugins.

## How to Open Key Panels

### Output (print/warn/error messages)
1. Click **Script** tab (center of mezzanine) → **Output** button in toolbar (3rd group, next to Command Bar)
2. OR: **Window** menu (in the menu bar) → Output
- Docks at the **bottom** of the screen

### Command Bar (execute Luau directly, like a REPL)
1. Click **Script** tab → **Command Bar** in toolbar (3rd group, next to Output)
2. OR: **Window** menu → Command Bar
- Appears at the **very bottom**, below Output

### Explorer (DataModel tree — every instance in the game)
- **Visible by default** on the **right side**
- If closed: **Home** tab toolbar (last group) → Explorer button
- OR: **Window** menu → Explorer

### Properties (edit selected instance)
- **Visible by default** on the **right side**, below Explorer
- If closed: **Home** tab toolbar (last group) → Properties button
- OR: **Window** menu → Properties

### Script Analysis (static Luau warnings/errors)
- Click **Script** tab → **Script Analysis** in toolbar (5th group)
- OR: **Window** menu → Script Analysis

## Testing Modes

**Scripts do NOT run in edit mode.** The user MUST start a test session first.

The test mode dropdown on the **far left of the mezzanine** has **4 options**:

| Mode | Shortcut | What it does |
|------|----------|-------------|
| **Play** | **F5** | Starts local server + client. Required for RemoteEvents, player lifecycle |
| **Run** | **F8** | Starts server only. For server-side testing without a player |
| **Play Here** | — | Starts Play but spawns the character at the camera position |
| **Start** | — | Starts a multi-client test server (for network testing) |

**Stop**: **Shift+F5** — stops the test, returns to edit mode.

Play/Test controls are **always visible** on the left side of the mezzanine, no matter which tab is selected.

## Common User Issues

### "My script isn't running"
1. **Did you press Play (F5)?** — scripts don't execute in edit mode. Look for the Play ▶ button on the far left of the mezzanine
2. Check the script is in the correct service (server → ServerScriptService, client → StarterPlayerScripts)
3. Open **Output** (Script tab → Output button in the toolbar, 3rd group) and look for errors
4. Verify the script synced from Rojo: check Explorer for the script under the correct service

### "I can't see print() output"
1. **Output panel might be closed** → Script tab → Output button in the toolbar (3rd group)
2. Make sure you pressed **Play (F5)** first — print() only runs during a test session
3. Check the Output filter — it might be hiding non-error messages

### "I can't find [button/panel]"
1. The toolbar is **fully customizable** — the user may have hidden, moved, or rearranged tabs and buttons
2. The **+** button in the mezzanine lets users add custom tabs — their layout may differ from defaults
3. Most panels can ALWAYS be found via the **Window** menu in the menu bar
4. If completely lost: right-click the mezzanine → reset to default layout

### "Changes aren't syncing to Studio"
1. Check Rojo is running (green status in Roxlit launcher)
2. Check the **Rojo plugin is connected**: Plugins tab → after the thick separator line, look for the Rojo button → should show "Connected"
3. If "Not Connected": click the Rojo button to reconnect
4. If the Rojo plugin doesn't appear: **restart Studio** (plugins load on startup only)

### "Roxlit MCP isn't working"
1. Roxlit plugin needs manual activation each session: **Plugins tab → after the thick separator → Roxlit → Sync/Connect**
2. Roxlit must be running (check the launcher)
3. If plugin doesn't appear: restart Studio
