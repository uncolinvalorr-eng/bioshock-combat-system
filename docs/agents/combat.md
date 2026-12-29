# Combat

How melee combat should feel and how to build it. Read it before making or changing an attack, a hit, or
knockback. Animation methods are in `animation.md`, and hit effects are in `vfx.md`.

**This game is first person.** Attacks go where the camera looks, and each one needs a first-person animation and a
body animation with the same timing. `first-person.md` covers the arms and the feedback the attacker sees.

The feel and the numbers come from one tutorial: a three-hit sword combo on an R6 character. Its code isn't
safe for a multiplayer game, so the build section is our own design. Only the enemy attack marked "playtest" is tested here. Treat
the numbers as a starting point and agree on the final ones with the person. Points marked "(ours)" are our
own advice. Guns are in `guns.md`. Abilities, blocking, dodging, and enemy AI are not covered yet.

## What makes a hit feel good

All of these start on the same moment, when the blade lands:

1. The target snaps into a hit reaction.
2. The target is pushed back.
3. Blood or sparks burst, plus one slash mark.
4. A hit sound plays. The swing has its own, separate sound that plays even on a miss.

The attacker also steps forward a little on each swing, which keeps them in range for the next hit.

## The combo

Times are in seconds. The tutorial's animations run at 30 frames a second.

| | Swing 1 | Swing 2 | Finisher |
|---|---|---|---|
| Motion | Across the body | Back the other way | Overhead, straight down |
| Keys at frame | 0, 3, 5, 11 | 0, 3, 6, 9, 13 | 0, 3, 7, 9, 16 |
| Animation length | 0.37 | 0.43 | 0.53 |
| Damage dealt | 5 | 5 | 5 |
| Wait before the next swing | 0.3 | 0.3 | 1 |
| Knockback speed, studs a second | 10 | 10 | 40 |

- **Start each swing where the last one ended.** Copy the end pose into the first frame of the next animation,
  so the combo flows.
- **Make the finisher different:** another direction, a stronger push, and a long wait after it. The wait gives
  the target a chance to answer.
- **Damage waits for the blade.** The tutorial waits 0.15 seconds after the click. Take the time from the
  strike frame of each animation instead of one number for all three (ours).
- **Each push lasts 0.2 seconds**, sideways only. The attacker's step forward is 7 studs a second.
- **Hit reaction:** keys at frames 0, 4, 6, and 12. Throw the torso and head back, spread the arms and legs,
  then return to normal. Exaggerate it, because it only shows for a moment.
- **Reset the combo** when the player stops attacking for about a second (ours). The tutorial never does, so
  a finisher can come out as the first hit of the next fight.
- **Remember one early click** and use it when the wait ends (ours). Otherwise fast clicks feel ignored.

## Mistakes in the tutorial to avoid

| The tutorial | Problem | Do this |
|---|---|---|
| Server trusts every "I swung" message | A cheater can send hundreds a second | Server checks cooldown, weapon, and state |
| Player's game says it's the last hit | Every hit can be a finisher | Server counts the combo |
| Hit box centered on the attacker | Hits people behind them | Put the box in front |
| "9, 9, 9" added on both sides | The box is really 18 studs wide | Set the full size, sized to the weapon |
| Push uses the way the target faces | From behind, it pulls them closer | Push from attacker to target |
| Takes the first part found | Hits a random person in the box | Collect each character once, then choose |
| No wall check | Hits through walls | Raycast from attacker to target |
| Compares names to skip yourself | An NPC can share a player's name | Compare the character itself |
| Swing sound plays only for the attacker | Nobody else hears it | Play it on every client, from the character |
| `FindPartsInRegion3`, `BodyVelocity`, `Humanoid:LoadAnimation` | Deprecated by Roblox | See below |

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
| Wind-up, from the arm rising to the hit | 0.6 seconds |
| Arm raise | 165 degrees |
| Recovery before it moves or attacks again | 0.9 seconds |

- **Don't stop closer.** At 4.5 studs the enemy filled the view, and its raised arm was out of sight above the screen.
- **The hit box has to reach past the stopping distance.** 8 is 1.5 studs more than 6.5, so standing still means being hit, while
  backing off 3 studs during the wind-up avoids it (calculated for a box that starts at the enemy's root, untested).
- **Check:** stand still and take a screenshot 0.5 seconds into the wind-up. The enemy's head and raised hand should both be in view.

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
	push.ForceLimitsEnabled = false
	push.Parent = targetRoot
	Debris:AddItem(push, duration)
end
```

`Plane` mode leaves up and down alone, so the target still falls normally.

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

## Checking it

- Look up, down, and at the floor while attacking. Hits should match what the middle of the screen shows.
- Attack from behind, from the side, through a wall, and with several targets in the box.
- Spam clicks, swap weapons mid-swing, and die mid-swing.
- Watch from a second player's screen: swing, reaction, push, and sounds should all show there.
- Test with added network delay. Hits should still feel fair to both players.
