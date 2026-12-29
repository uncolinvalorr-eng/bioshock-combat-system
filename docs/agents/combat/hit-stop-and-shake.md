# Hit stop and camera shake

Part of `combat.md`. Read that first for what applies to every part.

Two effects that make a hit feel heavy: the swing stops for a moment on contact, and the camera shakes. From MrWonderHow's "How to Add Hit Stop & Screen
Shake in Godot 4" (November 2026), a 2D game seen from the side. Values marked video are read from its settings. How they work in Roblox and in first
person is ours. The shake code passed checks outside Roblox. Neither effect has run in Studio.

## Numbers

| | Light hit | Heavy hit or finisher | Source |
|---|---|---|---|
| Hit stop | 0.06 seconds | 0.14 seconds | Video |
| Speed during it | 0.05 | 0.05 | Video |
| Shake added ("trauma") | 0.4 | 0.7 | Video |
| Shake lasts | 0.25 seconds | 0.44 seconds | Trauma divided by the video's decay of 1.6 a second |
| Shake strength at the start | 16% | 49% | Trauma squared |

- **Squaring the trauma** is what separates the hits: 0.7 is under twice 0.4, but the shake is 3 times as strong.
- **Hits add up, to 1 at most.** Two light hits close together shake harder than one.
- **Overlapping hit stops extend, they don't stack.** The end becomes the later of the two.
- **The shake keeps running during the hit stop**, and so does the sound. Only the swing pauses.
- **Smooth noise, not random numbers.** A random offset each frame looks like buzzing, and changes with the frame rate.

## What to use where (ours)

| Event | Hit stop | Trauma |
|---|---|---|
| Your light swing lands | 0.06 | 0.4 |
| Your finisher lands | 0.14 | 0.7 |
| Your swing misses | None | None |
| Your gun fires or hits | None | None. Recoil already moves the view |
| You're hurt | None | None. The hurt roll in `first-person.md` does this |
| A boss slams the floor within 60 studs | None | 0.7, times `1 - distance / 60` |
| An explosion within 80 studs | None | 0.9, times `1 - distance / 80` |

Largest roll and sideways shift with the code below, over 30 simulated shakes at 60 frames a second:

| Trauma | Roll | Shift | Lasts |
|---|---|---|---|
| 0.2 | 0.04 degrees, too small to see | 0.003 studs | 0.13 seconds |
| 0.4 | 0.2 | 0.014 | 0.25 |
| 0.7 | 0.7 | 0.045 | 0.45 |
| 1 | 1.4 | 0.125 | 0.63 |

The hurt roll peaked at 1.8 degrees in our playtest, so all of these are below it. To make them stronger, raise `MAX_ROLL`, not the trauma.

## Shake code

**Never shake where the player aims.** Roblox's camera script starts from the last look direction, so a turn added each frame would stay (`guns/recoil-and-aiming.md`
has the measurements). It works out roll and position fresh each frame. Shake only those two, and the aim is untouched.

```lua
const DECAY = 1.6
const MAX_ROLL = math.rad(2.5)
const MAX_OFFSET = 0.15
const NOISE_SPEED = 12

type Shake = { Trauma: number, Time: number }

local function addTrauma(shake: Shake, amount: number)
	shake.Trauma = math.min(1, shake.Trauma + amount)
end

-- Returns what to multiply the camera by on this frame.
local function stepShake(shake: Shake, deltaTime: number): CFrame
	shake.Trauma = math.max(0, shake.Trauma - DECAY * deltaTime)
	shake.Time += deltaTime * NOISE_SPEED
	const strength = shake.Trauma ^ 2
	-- A different second number for each direction, so they don't move together.
	const x = math.noise(shake.Time, 0.5) * MAX_OFFSET * strength
	const y = math.noise(shake.Time, 10.5) * MAX_OFFSET * strength
	const roll = math.noise(shake.Time, 20.5) * MAX_ROLL * strength
	return CFrame.new(x, y, 0) * CFrame.Angles(0, 0, roll)
end
```

- Start with `{ Trauma = 0, Time = 0 }`, on the client only.
- In the `"ViewModel"` render step of `first-person/view-model.md`, after `applyRecoil` and before the arms are placed: `camera.CFrame *= stepShake(shake, deltaTime)`. The
  arms then move with the view, and the world shakes behind them.
- Take the direction of a shot or swing from `camera.CFrame.LookVector`. The shake doesn't change it.
- With `GuiService.ReducedMotionEnabled`, don't call `addTrauma`. Keep the hit stop, which moves nothing.
- `MAX_ROLL`, `MAX_OFFSET`, and `NOISE_SPEED` are ours, untested. The video's are 22 and 16 pixels, and a noise setting that has no match in Roblox.
- The server sends "slam at this position". Each client works out its own trauma from its distance.

## Hit stop code

Roblox has no setting that slows the whole game, and in multiplayer it would slow everyone. Pause only the attacker's own swing.

```lua
const HIT_STOP_SPEED = 0.05

local stopUntil = 0
local isStopped = false

-- Pauses the view model's swing. A second call extends the pause.
local function hitStopAsync(swing: AnimationTrack, seconds: number)
	stopUntil = math.max(stopUntil, os.clock() + seconds)
	if isStopped then
		return
	end
	isStopped = true
	const speed = swing.Speed
	swing:AdjustSpeed(HIT_STOP_SPEED)
	while os.clock() < stopUntil do
		task.wait()
	end
	swing:AdjustSpeed(speed)
	isStopped = false
end
```

- Call it with `task.spawn` when your own client sees the blade touch a target. Waiting for the server's answer would pause the swing after it has passed through.
- The swing takes longer by the length of the pause. The wait before the next swing stays the same, so leave at least 0.06 seconds, or 0.14 for a finisher,
  between the strike frame and the end of that wait.
- Don't pause the target. The server moves enemies, and its position would jump when the pause ends. Its hit reaction does that job.
- Start the hit burst, sound, and target's flash at the same moment as the pause. In the video the enemy turns fully white for the pause, and it's the
  clearest sign of contact.

## Check it worked

- Turn each effect off and on while hitting a dummy. You should feel the difference with the sound muted.
- Record at 60 frames a second and step through: a light hit holds the blade for 3 or 4 frames, a heavy one for 8 or 9.
- Aim at a small mark, trigger a trauma of 1 ten times, and don't touch the mouse. The crosshair ends on the same mark.
- Hit two targets with one swing. The pause is no longer than for one, and the animation returns to its normal speed.
- Fight for 5 minutes. If anyone feels sick, lower `MAX_ROLL` first.
