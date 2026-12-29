# UI design

How to design this game's UI so it looks like this game and not like a default AI layout. Read it
before designing any player-facing screen or component. The `roblox-dev:game-ui-design` skill
decides placement, sizes, and accessibility, and wins when it conflicts with this file.
`roblox-dev:vide` covers the code.

## Style

Not chosen yet, except that the game shows classic Roblox avatars in a realistic world, so the UI has to
suit both. The first UI task starts by choosing it with the person (steps 1 to 3 below).
Then replace this section with the decisions: colors and what each one means, fonts, corner and
border treatment, textures, motion, and a short do and don't list. After that, every screen
follows this section.

Take mood from references, never their logos, artwork, or exact screens. The design has to be
this game's own.

## Process

1. **Collect references.** Ask the person for two or three games or images they like, and what
   they like in each. Sort them into two or three named directions.
2. **Design one component first, four ways.** Pick the one the player looks at most, such as the
   ability bar or health display. Use the same sample data in all four. Each needs its own layout,
   shape, type, and way of showing the value; a recolor doesn't count.
3. **The person picks.** Write the choice into Style above before building anything else.
4. **Build the screen from the chosen component.** Reuse its shapes, type, and colors.
5. **Finish with one cleanup pass** against the list below. Do it once, at the end: repeating it
   while the design still changes wastes usage.

Show choices as mockups or stories, not Studio screenshots. The Studio MCP is for the final check.

## Cleanup pass

Remove these unless Style calls for them:

- Purple, indigo, or cyan gradients, and gradients on borders, icons, and buttons alike.
- Glows, blurred blobs, glass panels, and shimmer.
- Sparkle icons and emoji used as icons.
- The same rounded card repeated for everything, or a card inside a card.
- A colored stripe down the left edge of a box.
- Pills, badges, and labels that tell the player nothing.
- Motion on something the player isn't acting on.

Then check:

- One element is clearly the most important, and one action is clearly the main one.
- The accent color has one meaning and appears rarely.
- Words are specific: "Equip", not "Take action".
- Empty, locked, cooldown, and full states are designed, not only the ideal one.
- With the text hidden, the screen still looks like this game.

## Numbers

These come from the `roblox-dev` skills, except those marked "(ours)". Use them until Style sets others.

| Thing | Value |
|---|---|
| Touch button | 44 x 44 at least. Main actions 64 or more (ours) |
| Text | 18 px on PC and 26 px on console, at 1080p |
| Contrast | 4.5:1 for text and key icons, 3:1 for large text |
| Spare width for translation | 30 to 40% |
| Press feedback | Starts within 0.1 seconds |
| Panel opening | 0.2 to 0.3 seconds. Closing is shorter |
| Toast | One at a time, 6 seconds or more |
| Spacing steps (ours) | 4, 8, 12, 16, 24, 32 |
| Text sizes on one screen (ours) | Three at most, such as 18, 24, 36 |

A smooth press or fade in Vide is `spring(target, period, damping)`: the period is in seconds, and a damping of 1
doesn't overshoot.

```lua
local transparency = spring(function()
	return if isOpen() then 0 else 1
end, 0.25, 1)
```

- Every interactive `ScreenGui`: `ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets`.
- The exception is the crosshair and hit marker: give them their own `ScreenGui` with `ScreenInsets = Enum.ScreenInsets.None`.
  With `CoreUISafeInsets` they sat 58 pixels below where shots land, the height of the top bar (tested in Studio, 2026-12-29).
- Connect buttons with `Activated`, which covers mouse, touch, and gamepad.
- Read the device from `UserInputService.PreferredInput`, and the top bar from `GuiService.TopbarInset`.
- Respect `GuiService.ReducedMotionEnabled` and `GuiService.PreferredTransparency`.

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
6. The scene itself isn't chosen. Pick it with the person from their references, along with Style above.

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

## HUD

From lesson 5 of a beginner Unreal shooter course (Virtus Creative Hub, on the Tinkr Academy channel, October 2022). It builds
two bars, an ammo counter, a gun name, and an empty picture box, then connects them to the character. The styling comes in
its next lesson, which we haven't watched. The code below is ours.

**Our playtest** (Studio, one player, one PC, 2026-12-29, about 20 FPS): health, stamina in the Power bar, ammo, the weapon name, and
the LOW label all showed, and two respawns left exactly one `Hud` in `PlayerGui`. One bug: just after the first spawn, one capture showed
health as 0 with an empty bar before it filled.

- **Likely cause, not confirmed:** the sources start at 0, and the HUD is on screen before the character's `Humanoid` arrives.
- **Fix, untested in Studio:** `Vitals` stays hidden until `MaxHealth` is above 0, and `trackHealth` writes the health before
  the maximum. To check it, join 5 times and print `Health.Value.Text` whenever `Vitals.Visible` turns true. It should never read 0.

### What the video builds

A widget named `WB_FPSHUD`, laid out on a 1920 x 1080 canvas. Positions are the top left corner, measured from the anchor:

| Piece | Anchor | Position | Size | Shows |
|---|---|---|---|---|
| Stamina bar, `ProgressBar_0` | Bottom left | 40, -105 | 351 x 31 | `Stamina` (float, 100) / 100 |
| Health bar, `ProgressBar_1` | Bottom left | 40, -61 | 346 x 36 | `Health` (float, 100) / 100 |
| Loaded ammo | Bottom right | -626, -165 | 47 x 40 | `CurrentAmmo` (integer, 30) |
| Gun picture | Bottom right | -390, -129 | 335 x 104 | Nothing yet, a white box |

A "/", the reserve (`TotalAmmo`, integer, 120), and the text `Gun_M4A1` are separate pieces beside these. Health is red,
stamina light blue. It tests by setting `Health` to 35 and looking for a bar about a third full.

### The same steps in Roblox

| Unreal | Here |
|---|---|
| Widget Blueprint with a Canvas Panel | A Vide component that returns a `ScreenGui` |
| Anchor preset, then Position | `AnchorPoint` and the scale part of `Position`, then a margin in offset |
| Event BeginPlay, Create Widget, Add to Viewport | `Vide.mount` into `PlayerGui`, once per player |
| Binding: Get Player Character, Cast To FirstPersonCharacter, get the variable, To Text | A source, read inside a property function |
| Progress Bar `Percent`, 0 to 1 | A fill frame whose `Size` is `UDim2.fromScale(fill, 1)` |

### What to do differently

- **Its bindings run every frame**, each finding the character again. A Vide source updates the screen only when the value changes.
- **It divides by a fixed 100.** Divide by the real maximum, and guard against a maximum of 0.
- **It creates the HUD from the character.** Ours belongs to the player and lasts through respawns. Vide sets `ResetOnSpawn`
  to false by itself.
- **White text disappears against the pale floor** in its own playtest. Put a dark back or a stroke behind every number.
- **The bars differ only by color** and show no number. Ours also differ in height and order, and show the amount. Add an icon to
  each once Style is chosen, as its finished version does.
- **Nothing changes when health is low.** Ours adds the word LOW under 30%.
- **The bars were sized by hand**, so they don't match (351 and 346 wide). Type the numbers.
- **A white box stands in for the gun picture.** Leave a missing picture out.

### Layout (ours)

| Thing | Value |
|---|---|
| Margin from the safe area | 24 |
| Health bar | 280 x 28, red 176, 42, 34 |
| Power bar | 280 x 24, blue 38, 104, 150, 6 below health |
| Bar back | 16, 18, 18 at `Transparency` 0.25 |
| Text | 240, 232, 214. Contrast 5.4:1 on red, 4.9:1 on blue |
| Ammo, loaded / reserve | 36 px |
| Bar numbers and weapon name | 21 px, which is 26 on a TV |
| Damage trail | Pale strip, `spring(fill, 0.6, 1)` |
| PC and console | Health bottom left, ammo bottom right |
| Touch | Both at the top, because the thumbstick and jump button use the bottom corners |

- Colors and the font are placeholders until Style is chosen. The Power bar assumes the game has powers that use one shared
  amount, which isn't decided. Remove it if not.
- `Scale` and `IsTouch` come from the screen module in the `roblox-dev:vide` skill (`uiScale` and `isTouchLayout`). It never
  shrinks below 1. The two blocks need 548 px of width, which fits a phone held sideways.
- **Also try the ammo number on the gun itself.** In one controlled study (Peacocke, 2015), a number beside the weapon gave 26%
  faster reloads and 35% fewer empty shots than HUD icons did.

### Building it

1. Hide Roblox's own health bar with `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)` in a client script.
2. Decide on healing. By default a character regains 1% of `MaxHealth` a second. An empty `Script` named `Health` in
   `StarterCharacterScripts` turns that off.
3. Make one source for each value and mount the HUD once.
4. Set the ammo and reserve sources only from the server's messages (see `guns.md`). A guess made on the client can show bullets the
   server doesn't have.
5. Keep the crosshair and hit marker in their own `ScreenGui` with `ScreenInsets.None`.
6. Test: take damage, heal, change `MaxHealth`, die and respawn twice, empty the gun, then check a phone, a 1440p monitor,
   and a TV in the device emulator.

```lua
const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const create = Vide.create
const source = Vide.source
const spring = Vide.spring

const LOW_HEALTH = 0.3
const MARGIN = 24

type Source<T> = Vide.Source<T>
type HudProps = {
	Health: () -> number,
	MaxHealth: () -> number,
	Power: () -> number,
	MaxPower: () -> number,
	Ammo: () -> number,
	Reserve: () -> number,
	WeaponName: () -> string,
	IsTouch: () -> boolean,
	Scale: () -> number,
}

-- Stays between 0 and 1 even when the maximum is still 0 or a value overshoots.
local function getFill(current: number, maximum: number): number
	return if maximum > 0 then math.clamp(current / maximum, 0, 1) else 0
end

local function label(props: { [unknown]: unknown }): TextLabel
	return create("TextLabel")({
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.fromRGB(240, 232, 214),
		TextStrokeTransparency = 0.3,
		props,
	})
end

type BarProps = {
	Name: string,
	Current: () -> number,
	Maximum: () -> number,
	Color: Color3,
	Height: number,
	LayoutOrder: number,
}

local function vitalBar(props: BarProps): Frame
	local function fill(): number
		return getFill(props.Current(), props.Maximum())
	end
	-- The pale strip behind the fill catches up slowly, which shows how much a
	-- hit took.
	const trail = spring(fill, 0.6, 1)

	return create("Frame")({
		Name = props.Name,
		Size = UDim2.fromOffset(280, props.Height),
		BackgroundColor3 = Color3.fromRGB(16, 18, 18),
		BackgroundTransparency = 0.25,
		LayoutOrder = props.LayoutOrder,

		create("Frame")({
			Name = "Trail",
			Size = function()
				return UDim2.fromScale(math.clamp(trail(), 0, 1), 1)
			end,
			BackgroundColor3 = Color3.fromRGB(230, 214, 180),
		}),
		create("Frame")({
			Name = "Fill",
			Size = function()
				return UDim2.fromScale(fill(), 1)
			end,
			BackgroundColor3 = props.Color,
			ZIndex = 2,
		}),
		label({
			Name = "Value",
			Size = UDim2.new(1, -16, 1, 0),
			Position = UDim2.fromOffset(8, 0),
			-- Rounding up means a living player never reads 0.
			Text = function()
				const isLow = fill() > 0 and fill() < LOW_HEALTH
				return `{if isLow then "LOW " else ""}{math.ceil(props.Current())}`
			end,
			TextSize = 21,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
		}),
	})
end

local function hud(props: HudProps): ScreenGui
	-- The thumbstick and jump button own a touch screen's bottom corners.
	local function getEdge(): number
		return if props.IsTouch() then 0 else 1
	end
	local function getOffset(): number
		return if props.IsTouch() then MARGIN else -MARGIN
	end

	return create("ScreenGui")({
		Name = "Hud",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = props.Scale }),
		create("Frame")({
			Name = "Vitals",
			AnchorPoint = function()
				return Vector2.new(0, getEdge())
			end,
			Position = function()
				return UDim2.new(0, MARGIN, getEdge(), getOffset())
			end,
			Size = UDim2.fromOffset(280, 58),
			BackgroundTransparency = 1,
			-- The maximum is 0 until the first character loads.
			Visible = function()
				return props.MaxHealth() > 0
			end,

			create("UIListLayout")({ Padding = UDim.new(0, 6) }),
			vitalBar({
				Name = "Health",
				Current = props.Health,
				Maximum = props.MaxHealth,
				Color = Color3.fromRGB(176, 42, 34),
				Height = 28,
				LayoutOrder = 1,
			}),
			vitalBar({
				Name = "Power",
				Current = props.Power,
				Maximum = props.MaxPower,
				Color = Color3.fromRGB(38, 104, 150),
				Height = 24,
				LayoutOrder = 2,
			}),
		}),
		create("Frame")({
			Name = "Weapon",
			AnchorPoint = function()
				return Vector2.new(1, getEdge())
			end,
			Position = function()
				return UDim2.new(1, -MARGIN, getEdge(), getOffset())
			end,
			Size = UDim2.fromOffset(220, 66),
			BackgroundTransparency = 1,

			label({
				Name = "Ammo",
				Size = UDim2.new(1, 0, 0, 40),
				Text = function()
					return `{props.Ammo()} / {props.Reserve()}`
				end,
				TextSize = 36,
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
			label({
				Name = "WeaponName",
				Position = UDim2.fromOffset(0, 42),
				Size = UDim2.new(1, 0, 0, 24),
				Text = props.WeaponName,
				TextSize = 21,
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
		}),
	})
end

-- Keeps both sources on the current character through every respawn. Returns a
-- function that stops it.
local function trackHealth(
	player: Player,
	health: Source<number>,
	maxHealth: Source<number>
): () -> ()
	local connections: { RBXScriptConnection } = {}

	local function onCharacterAdded(character: Model)
		const humanoid = character:WaitForChild("Humanoid") :: Humanoid
		-- The player may have respawned or stopped tracking during the wait.
		if player.Character ~= character or not connections[1].Connected then
			return
		end
		for index = #connections, 2, -1 do
			connections[index]:Disconnect()
			connections[index] = nil
		end

		local function update()
			-- The maximum goes last because it makes the bars visible.
			health(humanoid.Health)
			maxHealth(humanoid.MaxHealth)
		end
		table.insert(connections, humanoid:GetPropertyChangedSignal("Health"):Connect(update))
		table.insert(connections, humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(update))
		update()
	end

	table.insert(connections, player.CharacterAdded:Connect(onCharacterAdded))
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
	return function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end
```

Mounting it, once, in the client system that owns the HUD:

```lua
const health, maxHealth = source(0), source(0)
const stopTracking = trackHealth(player, health, maxHealth)
const unmount = Vide.mount(function()
	return hud({
		Health = health,
		MaxHealth = maxHealth,
		Power = power,
		MaxPower = maxPower,
		Ammo = ammo,
		Reserve = reserve,
		WeaponName = weaponName,
		IsTouch = Screen.isTouchLayout,
		Scale = Screen.uiScale,
	})
end, player:WaitForChild("PlayerGui"))
```

### Hurt mark

A red mark around the middle of the screen that points to whoever hit you. In first person it's the only sign of a hit from behind.

| Thing | Value |
|---|---|
| Time on screen | 0.7 seconds (playtest) |
| Distance from the middle of the screen | 30% of the screen's height (ours, untested) |
| Mark | 12% x 1.5% of the screen's height, red 176, 42, 34 (ours, untested) |

- **Work out the angle again every frame** from the attacker's position. The player turns while the mark shows, and a fixed angle then
  points the wrong way (playtest).
- **Give each hit an id.** Without it, the first hit's 0.7 second timer hides the mark of a second hit (playtest).
- Show it only when the server says you were hurt, and pass the attacker's `HumanoidRootPart`.

The playtest used its own version. This code passed type, style, and logic checks outside Roblox, and hasn't run in Studio:

```lua
const HURT_TIME = 0.7

const hurtAngle = source(0)
const isHurt = source(false)
local hitId = 0
local attackerRoot: BasePart? = nil

-- Degrees clockwise from straight ahead, so 90 is to the right.
local function getHurtAngle(camera: CFrame, attackerPosition: Vector3): number
	const offset = attackerPosition - camera.Position
	-- LookVector would flip the angle when the player looks almost straight up.
	const forward = -camera.RightVector:Cross(Vector3.yAxis)
	return math.deg(math.atan2(offset:Dot(camera.RightVector), offset:Dot(forward)))
end

local function updateHurtMark()
	if attackerRoot and isHurt() then
		hurtAngle(getHurtAngle(workspace.CurrentCamera.CFrame, attackerRoot.Position))
	end
end

local function showHurtMark(attacker: BasePart)
	hitId += 1
	const thisHit = hitId
	attackerRoot = attacker
	isHurt(true)
	updateHurtMark()
	task.delay(HURT_TIME, function()
		-- A newer hit keeps the mark for its own full time.
		if thisHit == hitId then
			isHurt(false)
			attackerRoot = nil
		end
	end)
end

local function hurtMark(): Frame
	return create("Frame")({
		Name = "HurtMark",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.6),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,
		Rotation = hurtAngle,
		Visible = isHurt,

		create("Frame")({
			Name = "Mark",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.2, 0.025),
			BackgroundColor3 = Color3.fromRGB(176, 42, 34),
		}),
	})
end
```

1. Put `hurtMark()` in the crosshair's `ScreenGui`, which has `ScreenInsets.None`, so its middle is the camera's middle.
2. Connect once: `RunService.PreRender:Connect(updateHurtMark)`.
3. **Check:** get hit from behind and turn all the way around within 0.7 seconds. The mark should move from the bottom to the top. Then take
   two hits 0.5 seconds apart. The mark should last 1.2 seconds in all.

## Building blocks

- **Vide** (`ReplicatedStorage.Packages.Vide`) is the UI library. It provides the reactive code,
  not ready-made buttons or panels, so this game's components are built here and reused.
- Ask the person before adding a component or icon package. Ready-made packs bring their own look,
  so prefer ones that only supply behavior or icons.
