# Main menu

Part of `ui-design.md`. Read that first for what applies to every part.

## Main menu

From a discussion of BioShock Infinite's main menu (Games Interface, recorded November 2015). Times, sizes, and contrast were
measured from its frames. Take the ideas, never its art, words, or screens.

A Studio playtest on 2026-12-29, mouse only, confirmed the camera code below, with a doorway point and the change to locked first
person (camera `Custom`, mouse `LockCenter`). Spawning on Play, `ReplicationFocus`, one shared highlight, and Back returning to
the same row also worked. Gamepad, touch, reduced motion, and 30 and 144 FPS are untested.

### What makes it work

- **The menu is a place in the game world**, with people, light, and weather moving in it. The setting is clear before
  anyone presses a button.
- **Every panel is an object that belongs there**: a street poster, a painting, a café board. It shows its own picture
  first, then dissolves into the menu.
- **Where the camera goes means something.** Playing takes it further down the street. Settings takes it sideways, into a shop.
- **Settings show their effect in the scene behind them.** At Very Low, a shadow across the panel disappears.
- **A saved game shows a place name, a date, a picture, and one sentence in the hero's voice**, so a returning player
  remembers where they were.
- **Few, plain words.** The first menu has 5 choices, the next one 3, and a settings page shows 7 rows.

### Its measurements, and ours

| Thing | In the video | Ours |
|---|---|---|
| Press to usable menu, first move | About 1.9 seconds | 1 second at most |
| Press to usable menu, settings | About 3.3 seconds, the same on every visit | 1 second at most |
| Camera move alone | 0.7 forward, 2.2 into the shop | 0.8 |
| Picture held, then dissolve | About 0.4, then 0.5 | No hold, 0.2 fade |
| Main panel | 29% of the width, 75% of the height, left of center | 30% on PC and console, 45% on a phone |
| Text contrast on the panel | About 3:1 on the main menu, 4 to 6.6:1 in settings | 4.5:1 or more |

### What to do differently

- **"Save changes" is needed there** before a graphics choice shows, although the video calls it live. Apply ours at once
  with `GraphicsClientService:SetPreset`, and save it by itself.
- **It has two highlights:** a colored strip on the chosen row and darker text under the mouse, sometimes on different
  rows. Use one highlight, moved by mouse, touch, and gamepad alike.
- **A character's shadow, and once the character, covers the text.** Keep moving things off the panel.
- **A two-line hint touches the first row.** Leave room for two lines, and more for translation.
- **Subtitles are split** between Audio and Graphics. Put every subtitle setting under Audio (ours).
- **No "press any key" screen, and no Exit button.** Roblox has its own way out.

### Rules for this game (ours)

1. **A new player skips the menu** and starts playing. The menu is for players who come back.
2. Buttons, in this order: **Play** (or **Continue**), **Settings**, **Credits**. Play is selected from the start.
3. Settings pages: Graphics (Phone or Full), Audio (master, music, effects, and voice volume, then subtitles), and Controls. Each
   row has its name on the left, its value on the right, and one line of help for the selected row.
4. Bind each volume to a `SoundGroup.Volume`.
5. Back always returns to the previous view, with the same row still selected.
6. The scene itself isn't chosen. Pick it with the person from their references, along with Style in `ui-design.md`.

### On phones and TVs

From our playtest in Studio's device simulator (2026-12-29). A real phone is untested.

- **A 360 px tall phone leaves only 280 px** inside `CoreUISafeInsets`. Panels 374 and 500 px tall were cut off.
- **When the shorter side is under 600 px, change the layout instead of shrinking it:** hide the decoration above the title (our
  sunburst), make rows 44 px tall, and make the panels 360 px wide, the main one 160 px and the settings one 246 px tall.
- **On a 1080p TV, set the root `UIScale` to 1.25.** Detect one with `GuiService.ViewportDisplaySize == Enum.DisplaySize.Large`.
- **Check:** at 780 x 360, each panel's `AbsoluteSize.Y` must be 280 or less, and every row must show without scrolling.

### Building it

1. Build the scene in a quiet corner of the real map. Place one invisible, anchored part per view, named `MainView`,
   `SettingsView`, and so on, with its front (-Z) facing the panel.
2. **Decide who spawns when.** Set `Players.CharacterAutoLoads` to false, and call `player:LoadCharacterAsync()` on the server
   after Play. The client only asks. The server refuses a second request while the character is alive.
   **The server must also respawn players itself**, since nothing else does now: after `Humanoid.Died`, wait
   `Players.RespawnTime`, check the player is still in the game, and call `LoadCharacterAsync` again.
3. If streaming is on, the server sets `player.ReplicationFocus` to a part in the scene, then back to nil after spawning.
4. **Draw the buttons in a `ScreenGui` placed over the object (ours).** Text stays sharp on phones, and gamepad selection works
   as usual. A `SurfaceGui` follows the angle of the object, but takes input only when it's in `PlayerGui` with its
   `Adornee` set to the part, and that part's `CanQuery` is on.
5. Fade the panel out in 0.1 seconds, move the camera, then fade the next one in for 0.2 seconds as the camera arrives. Accept
   a press during the move.
6. After a panel opens with `UserInputService.PreferredInput` on `Gamepad`, call `GuiService:Select(panel)`.
7. Give the doorway's position to `moveMenuTo` when a straight move would go through a wall. The path bends toward that point
   without touching it, so watch the whole move and shift the point until it clears the frame.
8. With `GuiService.ReducedMotionEnabled` the camera jumps and only the fades remain. The code does this.
9. Call `closeMenu` before the first-person camera and view model start.
10. **Hide the chat while the menu is open.** Roblox's chat window covered our panel. Turning `Enum.CoreGuiType.Chat` off when the
    menu opens and on when it closes fixed it (our playtest, 2026-12-29). `openMenu` and `closeMenu` do this.

```lua
const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")
const TweenService = game:GetService("TweenService")

const MOVE_TIME = 0.8
const BIND_NAME = "MenuCamera"

local from = CFrame.identity
local goal = CFrame.identity
local corner = Vector3.zero
local elapsed = MOVE_TIME

local function stepMenuCamera(deltaTime: number)
	const camera = workspace.CurrentCamera
	elapsed = math.min(elapsed + deltaTime, MOVE_TIME)
	const alpha = TweenService:GetValue(
		elapsed / MOVE_TIME,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut
	)
	const straight = from:Lerp(goal, alpha)
	-- Bends the path toward the corner, so the camera goes through a doorway
	-- instead of the wall beside it.
	const firstLeg = from.Position:Lerp(corner, alpha)
	const secondLeg = corner:Lerp(goal.Position, alpha)
	camera.CFrame = straight.Rotation + firstLeg:Lerp(secondLeg, alpha)
	-- Lights far from the focus may not render, and a Scriptable camera never
	-- moves its focus by itself.
	camera.Focus = camera.CFrame * CFrame.new(0, 0, -10)
end

local function openMenu(view: CFrame)
	from, goal, elapsed = view, view, MOVE_TIME
	corner = view.Position
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value, stepMenuCamera)
end

local function moveMenuTo(view: CFrame, doorway: Vector3?)
	-- Starting from where the camera is now lets a new press interrupt a move.
	from = workspace.CurrentCamera.CFrame
	goal = view
	corner = doorway or (from.Position + view.Position) / 2
	elapsed = if GuiService.ReducedMotionEnabled then MOVE_TIME else 0
end

local function closeMenu()
	RunService:UnbindFromRenderStep(BIND_NAME)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
end
```

- Test with 30 and 144 frames a second, a press halfway through a move, Back pressed quickly several times, and the largest
  text size.
- Leave out the video's strong blur during moves. It's uncomfortable, and it hides the world the menu is showing.
