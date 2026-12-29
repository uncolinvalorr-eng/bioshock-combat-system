# Building melee combat

Part of `combat.md`. Read that first for what applies to every part.

## Building it (ours)

One `CombatSystem` in `Systems/Gameplay`, laid out as `ExampleSystem` shows. No scripts inside weapons.

**The flow**

1. The client reads the input, plays the swing and its sound at once, and tells the server "attack" with
   the camera's look direction. It never sends a target, damage, or combo step.
2. The server checks that the player is alive, holds that weapon, isn't stunned, and is past the cooldown.
   Allow a small margin for lag. If a check fails, ignore the request.
3. The server works out the combo step from its own record, and waits until that swing's strike time.
4. It checks again that the attacker is alive and not stunned, then looks for targets
   along the look direction.
5. For each target, once per swing: alive, can be attacked, within reach, and no wall between.
6. It applies the damage, stun, and push, then tells clients who was hit. Clients play the effects.

**The parts**

- **Weapon numbers in one catalog:** for each swing, the animation, strike time, wait, damage, reach, and push.
  Balance changes then never touch code.
- **Finding targets:**
  [`workspace:GetPartBoundsInBox`](https://create.roblox.com/docs/reference/engine/classes/WorldRoot#GetPartBoundsInBox)
  with a box in front of the eyes, turned the way the camera looks. It returns parts, so reduce them to a set of characters. Don't use
  `Blockcast` alone up close: it misses anything already touching its starting shape.
- **Pushing:** `LinearVelocity` for a push that lasts, or `ApplyImpulse` for one instant shove. An impulse has to
  be multiplied by `AssemblyMass`, or heavier characters move less. Push along the ground from attacker to target.
- **Who controls the target's movement:** a player's own game moves their character, and the server usually moves
  NPCs. Test the push on both, and on a slow connection.
- **Animations:** load each once on the character's `Animator` and keep the track. Loading again on every
  swing makes a new track each time. Load a player's hit reaction on that player's own client, and an NPC's
  on the server.
- **Damage:** `Humanoid:TakeDamage` respects a `ForceField`, which gives spawn protection.
- **Holding the weapon:** decide between a Roblox `Tool` and our own weapon model when we build it. A `Tool`
  brings Roblox's hotbar and its raised-arm pose. The tutorial edits the `Animate` script to remove the pose.
- **Input:** click, touch button, and controller trigger all lead to the same attack.
- **Effects:** use the burst method in `vfx.md`. The tutorial emits one slash mark and about eight of the other
  particles. Players on both graphics presets must be able to see a hit equally well.
- **Blood** affects the experience's content maturity rating, so ask the person how much they want.

Roblox's own advice on checking what clients send is in
[Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary).

### Starting numbers (ours)

The tutorial doesn't give these, or its value doesn't fit our design. Tune them in Studio.

| | Swing 1 | Swing 2 | Finisher |
|---|---|---|---|
| `StrikeTime`, from the click | 0.15 | 0.2 | 0.3 |
| Hit box, full size X, Y, Z in studs | 6, 6, 7 | 6, 6, 7 | 5, 7, 8 |
| Stun on the target, seconds | 0.35 | 0.35 | 0.8 |

- Combo reset: 1 second after the last swing's wait ends.
- Early click is remembered for the last 0.15 seconds of the wait.
- Cooldown margin for lag: 0.05 seconds.
- Fade into a swing or a hit reaction: `track:Play(0.05)`. The default fade of 0.1 eats a third of a swing.

### An enemy's melee attack, seen in first person

From our playtest (Studio, one player, one PC, 2026-12-29, about 20 FPS). An R15 enemy walks up, raises an arm, and swings:

| Thing | Value (playtest) |
|---|---|
| Stops at | 6.5 studs from the player, root to root. Measured 6.2 from the camera |
| Hit box, full size X, Y, Z in studs | 4, 5, 8 |
| Wind-up, from the arm rising to the start of the strike | 0.8 seconds |
| Hit check after the wind-up | 0.1 seconds for the arm to come down, plus the player's ping, 0.2 at most |
| Arm raise | 165 degrees |
| Recovery before it moves or attacks again | 0.9 seconds |

- **Don't stop closer.** At 4.5 studs the enemy filled the view, and its raised arm was out of sight above the screen.
- **The hit box has to reach past the stopping distance.** 8 is 1.5 studs more than 6.5, so standing still means being hit, while
  backing off 3 studs during the wind-up avoids it (calculated for a box that starts at the enemy's root, untested).
- **Check:** stand still and take a screenshot 0.5 seconds into the wind-up. The enemy's head and raised hand should both be in view.

#### How long a wind-up must be

**Wind-up = the reaction you want to allow + 0.4 seconds.** We dashed out of swings after a fixed reaction time and counted the hits (Studio, one
player, 2026-12-29):

| Reaction | Wind-up 0.6 | Wind-up 0.8 |
|---|---|---|
| None, stood still | 5 of 5 hit | 6 of 6 hit |
| 0.2 seconds | 0 of 5 | |
| 0.3 | 3 of 10 | |
| 0.4 | 5 of 5 | 0 of 12 |
| 0.6 | | 6 of 6 |

- Allow 0.4 seconds for a young player. 0.8 is fair to them and still punishes a slow one.
- **The delay before the check is needed too.** With a wind-up of 0.6 and the check right at its end, a dash after 0.3 seconds was hit 5 times out of 5.
- The reason: the server saw the player move 0.55 to 0.65 seconds after the wind-up began. That's about 0.3 seconds on top of the reaction, even in Studio, where
  `GetNetworkPing` reads 0.0005. So the ping alone doesn't tell you the delay.

```lua
const STRIKE_TIME = 0.1
const MAX_DELAY = 0.2

-- Call after the wind-up. Then find the targets.
local function waitForStrikeAsync(player: Player)
	task.wait(STRIKE_TIME + math.min(player:GetNetworkPing(), MAX_DELAY))
end
```

### Code for the hard parts (ours)

Type-checked, not run in a game. They go in the server service.

**Read the look direction.** The client sends `workspace.CurrentCamera.CFrame.LookVector`. The server types it as
`unknown` and refuses anything that isn't a direction:

```lua
local function readAim(value: unknown): Vector3?
	if typeof(value) ~= "Vector3" then
		return nil
	end
	const length = value.Magnitude
	-- Written as a range so that NaN fails it too.
	if length > 0.9 and length < 1.1 then
		return value.Unit
	end
	return nil
end
```

**Find targets where the player looks.** The server uses its own position for the eyes, so a client can't attack from
somewhere else. Each character counts once, and walls block the hit:

```lua
-- The eyes of a standard R15 avatar are about this far above its root part.
const EYE_OFFSET = Vector3.new(0, 1.5, 0)

local function findTargets(attacker: Model, aim: Vector3, boxSize: Vector3): { Model }
	const attackerHumanoid = attacker:FindFirstChildOfClass("Humanoid")
	const root = attackerHumanoid and attackerHumanoid.RootPart
	if not root then
		return {}
	end

	const overlap = OverlapParams.new()
	overlap.ExcludeInstances = { attacker }
	-- The box starts at the attacker's eyes, so nobody behind them is hit.
	const eyes = root.Position + EYE_OFFSET
	const boxCFrame = CFrame.lookAlong(eyes, aim) * CFrame.new(0, 0, -boxSize.Z / 2)

	local seen: { [Model]: boolean } = {}
	local targets: { Model } = {}
	for _, part in workspace:GetPartBoundsInBox(boxCFrame, boxSize, overlap) do
		const character = part:FindFirstAncestorOfClass("Model")
		if not character or seen[character] then
			continue
		end
		seen[character] = true

		const humanoid = character:FindFirstChildOfClass("Humanoid")
		const targetRoot = humanoid and humanoid.RootPart
		if not humanoid or humanoid.Health <= 0 or not targetRoot then
			continue
		end

		const wallCheck = RaycastParams.new()
		wallCheck.FilterType = Enum.RaycastFilterType.Exclude
		wallCheck.FilterDescendantsInstances = { attacker, character }
		wallCheck.RespectCanCollide = true
		const toTarget = targetRoot.Position - eyes
		if not workspace:Raycast(eyes, toTarget, wallCheck) then
			table.insert(targets, character)
		end
	end
	return targets
end
```

A part inside an accessory or armor model finds that inner model first and is skipped. The body's own parts still
count, so the character is found through those.

**Push a target away**, sideways only. Speed 10 for a normal hit, 40 for the finisher, 0.2 seconds:

```lua
local function pushAway(
	attackerRoot: BasePart,
	targetRoot: BasePart,
	speed: number,
	duration: number
)
	const attachment = targetRoot:FindFirstChild("RootAttachment")
	const offset = targetRoot.Position - attackerRoot.Position
	const flat = Vector3.new(offset.X, 0, offset.Z)
	if not attachment or not attachment:IsA("Attachment") or flat.Magnitude < 0.01 then
		return
	end
	const direction = flat.Unit

	const push = Instance.new("LinearVelocity")
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	push.PrimaryTangentAxis = Vector3.xAxis
	push.SecondaryTangentAxis = Vector3.zAxis
	push.PlaneVelocity = Vector2.new(direction.X, direction.Z) * speed
	push.ForceLimitMode = Enum.ForceLimitMode.Magnitude
	push.MaxForce = targetRoot.AssemblyMass * 1500
	push.Parent = targetRoot
	Debris:AddItem(push, duration)
end
```

`Plane` mode leaves up and down alone, so the target still falls normally. Keep the force limit: without one, the same
kind of push threw a player 8 studs up in a corner (`combat/dash.md`).

**Check a request** before doing anything. `now` is `os.clock()` on the server:

```lua
type SwingState = { Step: number, ReadyAt: number, StunnedUntil: number }

-- Returns the combo step to play, or nil when the request is refused.
local function tryStartSwing(state: SwingState, waits: { number }, now: number): number?
	if now < state.StunnedUntil or now < state.ReadyAt - LAG_MARGIN then
		return nil
	end
	const step = if now > state.ReadyAt + COMBO_RESET then 1 else state.Step % #waits + 1
	state.Step = step
	-- Counting from ReadyAt stops the lag margin from adding up over many swings.
	state.ReadyAt = math.max(now, state.ReadyAt) + waits[step]
	return step
end
```

Start each player at `{ Step = 0, ReadyAt = 0, StunnedUntil = 0 }`, with `waits` as `{ 0.3, 0.3, 1 }`.
