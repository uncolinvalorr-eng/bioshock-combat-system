# HUD

Part of `ui-design.md`. Read that first for what applies to every part.

## HUD

From lesson 5 of a beginner Unreal shooter course (Virtus Creative Hub, on the Tinkr Academy channel, October 2022). It builds
two bars, an ammo counter, a gun name, and an empty picture box, then connects them to the character. The styling comes in
its next lesson, which we haven't watched. The code below is ours.

**Our playtest** (Studio, one player, one PC, 2026-12-29, about 20 FPS): health, stamina in the Power bar, ammo, the weapon name, and
the LOW label all showed, and two respawns left exactly one `Hud` in `PlayerGui`. One bug: just after the first spawn, one capture showed
health as 0 with an empty bar before it filled.

- **Likely cause, not confirmed:** the sources start at 0, and the HUD is on screen before the character's `Humanoid` arrives.
- **Fix, tested in one join:** every frame it was visible read 100, never 0. `Vitals` stays hidden until `MaxHealth` is above 0, and `trackHealth` writes the health before
  the maximum. Still to do: join 5 times and print `Health.Value.Text` whenever `Vitals.Visible` turns true. It should never read 0.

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
| Phone (short side under 600) | Bars 200 wide, 24, 20 and 6 tall. Ammo 28 px, 4 from the top, so it ends above the SWAP button |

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

## Score, kill feed, and result (ours)

In `MatchSystem`'s `MatchClientService`. Tested in the device simulator on 2026-12-30: an 800 x 360 phone with Phone graphics, and two players.

| Piece | Where | Size |
|---|---|---|
| Score strip | Top middle, 8 down, beside Roblox's own buttons (`DeviceSafeInsets`) | 328 x 36. The player's own team is on the left with a cream outline |
| Kill feed, PC | Top middle, 24 below the top bar | Up to 4 lines, 18 px, with the weapon |
| Kill feed, phone | Right of RUN | 2 lines, 16 px, 230 wide, "killed" in place of the weapon |
| Death, PC | Middle, 320 wide | Heading and lines 18 px, killer 28 px on their team color, then weapon and seconds left |
| Death, phone | Middle, 8 above the bottom edge | The same. Any higher and it covers the feed |
| Result | Middle, 680 wide at most | 6 rows a team. The strip and feed hide behind it |

- Four lines with weapon names ran into the crosshair on a phone. Keep the feed left of the middle and above it.
- Text on a team's color is dark (16, 20, 22), because cream is hard to read on the orange.
