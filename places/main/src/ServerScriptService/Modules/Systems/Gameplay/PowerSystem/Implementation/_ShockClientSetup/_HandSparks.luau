--!strict
-- Small arcs that crawl over the hand while the shock is in it.

const GLOW = Color3.fromRGB(150, 205, 255)
const ARCS = 3
const POINTS = 4
-- Slower than the bolt. The arcs are thin and don't light the room.
const RESHAPE = 0.09
-- How far up the forearm they reach, in hand widths.
const REACH = 0.45
const WIDTH = 0.018

type Arc = { Points: { Attachment }, Beams: { Beam } }
export type HandSparks = {
	Hand: BasePart,
	Update: (strength: number, isLively: boolean) -> (),
}

const random = Random.new()

-- A random spot on the outside of a cube 2 studs wide.
local function getSpot(): Vector3
	const direction = random:NextUnitVector()
	const longest = math.max(math.abs(direction.X), math.abs(direction.Y), math.abs(direction.Z))
	return direction / longest
end

local function newHandSparks(hand: BasePart, scale: number, arcCount: number): HandSparks
	-- A box around the hand and the end of the forearm, which is above it.
	const up = hand.Size.X * REACH
	const half = hand.Size / 2 * 1.06 + Vector3.yAxis * up / 2
	const middle = Vector3.yAxis * up / 2
	const arcs: { Arc } = {}
	for _ = 1, math.min(arcCount, ARCS) do
		const arc: Arc = { Points = {}, Beams = {} }
		for index = 1, POINTS do
			const point = Instance.new("Attachment")
			point.Parent = hand
			arc.Points[index] = point
			const last = arc.Points[index - 1]
			if last then
				const beam = Instance.new("Beam")
				beam.Attachment0 = last
				beam.Attachment1 = point
				beam.Width0 = WIDTH * scale
				beam.Width1 = WIDTH * scale
				beam.Color = ColorSequence.new(GLOW)
				beam.Segments = 1
				beam.FaceCamera = true
				beam.LightInfluence = 0
				beam.LightEmission = 1
				beam.Brightness = 3
				beam.Enabled = false
				beam.Parent = last
				table.insert(arc.Beams, beam)
			end
		end
		table.insert(arcs, arc)
	end
	const light = Instance.new("PointLight")
	light.Color = GLOW
	light.Range = 5
	light.Brightness = 0
	light.Parent = hand

	local reshapeAt = 0
	return {
		Hand = hand,
		Update = function(strength: number, isLively: boolean)
			const isOn = strength > 0.05
			-- Steady, because a light that flickers with the arcs would flash.
			-- It also changes in steps, because each change makes Roblox work out the
			-- light around it again.
			light.Brightness = 0.6 * math.round(strength * 4) / 4
			const now = os.clock()
			const shouldReshape = isOn and now >= reshapeAt
			if shouldReshape then
				reshapeAt = now + (if isLively then RESHAPE else 1)
			end
			for _, arc in arcs do
				if shouldReshape then
					const from, to = getSpot(), getSpot()
					for index, point in arc.Points do
						const straight = from:Lerp(to, (index - 1) / (POINTS - 1))
						-- Pushed out to the surface, so no arc runs through the hand.
						const longest = math.max(
							math.abs(straight.X),
							math.abs(straight.Y),
							math.abs(straight.Z),
							0.1
						)
						const jitter = random:NextNumber(1, 1.2)
						point.Position = middle + straight / longest * half * jitter
					end
				end
				for _, beam in arc.Beams do
					beam.Enabled = isOn
					beam.Transparency = NumberSequence.new(1 - strength)
				end
			end
		end,
	}
end

return newHandSparks
