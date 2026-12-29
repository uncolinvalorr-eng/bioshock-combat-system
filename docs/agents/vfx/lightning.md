# Lightning and electric arcs

Part of `vfx.md`. Read that first for what applies to every part.

A jagged bolt between two points: an electric power, a broken cable, a trap, or a machine. From Ampro's "How to Make Realistic Lightning Effect in Roblox" (January 2025). Its method is
kept, and the code here is our own, without the two modules the video needs. It ran in Studio as the shock power (one player, December 2026).
The widths and segments below come from that test. The arc over an obstacle, the held beam, and the
jump to more enemies are not tested.

## How it works

1. Take points along the straight line from start to end.
2. Push each one sideways by a random amount. The first and last stay exactly where they are.
3. Join each pair with a `Beam` that has `FaceCamera` on. Attachments go under `workspace.Terrain`.
4. Draw several thin strands over each other. One strand looks like a bent wire.

## The video's settings (read from its scripts)

| Setting | Value |
|---|---|
| Color | 100, 220, 250 |
| Time to grow and fade | 0.25 seconds |
| Width | 0.2 studs, with random variation up to 0.2 |
| Sideways push (`Shift`) | 5, halved in the code |
| Segments | 6, or one for every 4 studs |
| Strands | 4 |
| Beam `Brightness`, `LightEmission`, `LightInfluence` | 3, 0, 0 |
| Arc | The same, along a curve whose middle point is 10 studs higher |

**What to change:**

- It grows from one end over an eighth of a second. Real lightning is there at once. What moves is its shape, which jumps several times before it fades.
- The push is in world directions, so it also moves points forward and back along the bolt. Push only sideways.
- It makes and destroys every beam for every bolt, and the test fires 4 strands 30 times a second. Build one bolt and move its points instead.
- With no segment count given, a longer bolt makes more beams, with no limit. Set a maximum.
- It lights nothing, and it has no hit effect at the end.

## Our settings

| Setting | Value |
|---|---|
| Lives | 0.2 seconds, fading over the last 0.08 |
| New shape | Every 0.05 seconds, so 4 shapes |
| Segments | One for every 3 studs, from 6 to 12 |
| Sideways push | 8% of the length, 2 studs at most, less toward both ends |
| Strands | 2 |
| Each strand | A core 0.06 wide, 235, 245, 255. A glow 0.24 wide, 90, 170, 255, at 0.7 transparency |
| Width along the bolt | Times 0.2 + 0.8 * share, where share goes from 0 at the hand to 1 at the target |
| Light at the end | `PointLight` 120, 190, 255, `Brightness` 4, `Range` 14, gone with the bolt |
| At the hit | A small burst of 10 sparks (`vfx/bursts.md`) |
| On Phone | 1 strand |

**Keep it thin at the hand.** A glow of 0.35 studs with the same width all along looked like a flat blue ribbon, because the hand is right next to the first-person camera.

## Code (client only)

```lua
const Debris = game:GetService("Debris")

const LIFE = 0.2
const FADE = 0.08
const RESHAPE = 0.05
const STRANDS = 2

const random = Random.new()

-- Points from start to end. Only the ones between them are pushed sideways.
local function getBoltPoints(from: Vector3, to: Vector3, segments: number): { Vector3 }
	const offset = to - from
	const length = offset.Magnitude
	const direction = if length > 0.01 then offset.Unit else Vector3.yAxis
	const reference = if math.abs(direction.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
	const right = direction:Cross(reference).Unit
	const up = right:Cross(direction)
	const push = math.min(length * 0.08, 2)

	const points = { from }
	for index = 1, segments - 1 do
		const share = index / segments
		-- 0 at both ends and 1 in the middle, so the bolt leaves the hand cleanly.
		const taper = math.sin(share * math.pi) ^ 0.5
		const x = random:NextNumber(-1, 1) * push * taper
		const y = random:NextNumber(-1, 1) * push * taper
		table.insert(points, from + offset * share + right * x + up * y)
	end
	table.insert(points, to)
	return points
end

-- Thin at the hand, which is right in front of the caster's eyes.
local function getThickness(share: number): number
	return 0.2 + 0.8 * share
end

local function addBeam(from: Attachment, to: Attachment, width: NumberRange, color: Color3): Beam
	const beam = Instance.new("Beam")
	beam.Attachment0 = from
	beam.Attachment1 = to
	beam.Width0 = width.Min
	beam.Width1 = width.Max
	beam.Color = ColorSequence.new(color)
	beam.Segments = 1
	beam.FaceCamera = true
	beam.LightInfluence = 0
	beam.LightEmission = 1
	beam.Brightness = 3
	beam.Parent = from
	return beam
end

local function playBoltAsync(from: Vector3, to: Vector3)
	const segments = math.clamp(math.round((to - from).Magnitude / 3), 6, 12)
	const strands: { { Attachment } } = {}
	const cores: { Beam } = {}
	const glows: { Beam } = {}
	for _ = 1, STRANDS do
		const strand: { Attachment } = {}
		for index = 1, segments + 1 do
			const point = Instance.new("Attachment")
			point.Parent = workspace.Terrain
			Debris:AddItem(point, LIFE + 1)
			strand[index] = point
			const last = strand[index - 1]
			if last then
				const near = getThickness((index - 2) / segments)
				const far = getThickness((index - 1) / segments)
				const core = NumberRange.new(0.06 * near, 0.06 * far)
				const glow = NumberRange.new(0.24 * near, 0.24 * far)
				table.insert(cores, addBeam(last, point, core, Color3.fromRGB(235, 245, 255)))
				table.insert(glows, addBeam(last, point, glow, Color3.fromRGB(90, 170, 255)))
			end
		end
		table.insert(strands, strand)
	end

	const startedAt = os.clock()
	local reshapeAt = 0
	while os.clock() - startedAt < LIFE do
		const elapsed = os.clock() - startedAt
		if elapsed >= reshapeAt then
			reshapeAt += RESHAPE
			for _, strand in strands do
				for index, position in getBoltPoints(from, to, segments) do
					strand[index].WorldPosition = position
				end
			end
		end
		const fade = math.clamp((elapsed - (LIFE - FADE)) / FADE, 0, 1)
		for _, beam in cores do
			beam.Transparency = NumberSequence.new(fade)
		end
		for _, beam in glows do
			beam.Transparency = NumberSequence.new(0.7 + 0.3 * fade)
		end
		task.wait()
	end
	for _, strand in strands do
		for _, point in strand do
			point:Destroy()
		end
	end
end
```

- Destroying an attachment destroys the beams inside it.
- A bolt of 24 studs is 8 segments, 2 strands, and 2 beams for each: 32 beams. Allow 3 bolts at once on Full and 1 on Phone.
- **Arc over an obstacle:** replace `from + offset * share` with `from:Lerp(middle, share):Lerp(middle:Lerp(to, share), share)`, where `middle` is above the halfway point by twice the height you want.
- **Held beam, such as a machine or a trap:** keep one bolt, and reshape it every 0.05 seconds until it stops. Don't play a new one each time.

## As a weapon or a power (ours)

Energy, cooldown, and casting are in `combat/abilities.md`.

- **The server decides the hit** at the moment of the shot, with the checks in `guns/server-checks.md`. The bolt is only a picture of what happened.
- Start it at the first-person hand for the player who fires, and at the body's hand for everyone else. End it where the ray hit.
- **The first-person arms are drawn small and close to the eye,** so their real position isn't where the hand seems to be. Start the bolt at `eye + (hand - eye) / armScale`, where `eye` is the
  camera's position and `armScale` is how much the arms are shrunk. Then it leaves the hand on screen (playtest).
- **Jump to more enemies:** up to 2 more, each within 12 studs and in sight of the last one, for 60% of the damage each time, 0.08 seconds apart.
- **Through water:** everyone standing in the same water within 20 studs is hit too. The rules and damage are in `combat/abilities.md`.

## Flashing lights

Fast flashing can trigger seizures. The common guideline (WCAG 2.3.1) is **at most 3 flashes in any second**.

- One light flash for each bolt, and at least 0.4 seconds between bolts from the same weapon. That's at most 3 in any second.
- Never flash the whole screen.
- A broken cable sparks at random every 2 to 5 seconds, not constantly.
- With `GuiService.ReducedMotionEnabled`, use 1 shape for the whole life, and no light flash.

## Check it worked

- Freeze a frame. Both ends touch the hand and the target exactly, and the middle is never more than 2 studs off the line. (2.8 at a corner, when both pushes are at their largest.)
- Fire it straight up, straight down, and at something 1 stud away. No errors, and no missing beams.
- Look along the bolt from the player's own eyes. It doesn't cover the crosshair for more than 0.2 seconds.
- Fire for 60 seconds, then count the children of `workspace.Terrain`. It returns to the number from before. In our test, nothing was left 3 seconds after a cast.
- Look at it on Phone and on Full, in the dark and in a bright room.
