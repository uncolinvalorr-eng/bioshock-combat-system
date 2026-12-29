--!strict
-- The flame held above the hand, and the glowing cracks over its skin.

const PARTICLES = "rbxasset://textures/particles/"
const EMBER = Color3.fromRGB(255, 96, 24)
const CRACKS = 8
const CRACK_POINTS = 4
const CRACK_WIDTH = 0.022
-- How far the cracks float off the skin, so the two never fight over a pixel.
const CLEARANCE = 0.012
-- How much of each side they use. The hand's edges are rounded off.
const SPREAD = 0.62
-- The same cracks every time the player spawns.
const SEED = 11
const LIGHT_STEP = 1 / 12

export type HandFire = {
	Hand: BasePart,
	Update: (flame: number, embers: number, isLively: boolean) -> (),
}

local function newLayer(name: string, texture: string, parent: Attachment): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Texture = PARTICLES .. texture
	emitter.Rotation = NumberRange.new(-360, 360)
	emitter.RotSpeed = NumberRange.new(-60, 60)
	emitter.LightInfluence = 0
	emitter.LightEmission = 1
	-- The view arm moves with the camera, so loose flames would be left behind.
	emitter.LockedToPart = true
	emitter.Rate = 0
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, 0.25),
		NumberSequenceKeypoint.new(0.7, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = parent
	return emitter
end

-- Jagged lines that run along the hand. They stop at the wrist, because the
-- forearm turns away from them as it bends.
local function addCracks(hand: BasePart, scale: number, count: number): { Beam }
	const random = Random.new(SEED)
	const beams: { Beam } = {}
	const half = hand.Size / 2 + Vector3.one * CLEARANCE * scale
	const reach = half.Y * 0.9
	for index = 1, count do
		-- One side of the hand after another.
		const turn = CFrame.Angles(0, index * math.pi / 2, 0)
		const isSide = index % 2 == 1
		const outward = if isSide then half.X else half.Z
		const across = (if isSide then half.Z else half.X) * SPREAD
		local x = random:NextNumber(-across, across)
		local last: Attachment? = nil
		for step = 1, CRACK_POINTS do
			const point = Instance.new("Attachment")
			const y = reach * (2 * (step - 1) / (CRACK_POINTS - 1) - 1)
			point.Position = turn * Vector3.new(x, y, outward)
			point.Parent = hand
			x = math.clamp(x + random:NextNumber(-0.5, 0.5) * across, -across, across)
			if last then
				const beam = Instance.new("Beam")
				beam.Attachment0 = last
				beam.Attachment1 = point
				-- Thickest at the fingers, where the heat is.
				beam.Width0 = CRACK_WIDTH * scale * (1.3 - step * 0.25)
				beam.Width1 = CRACK_WIDTH * scale * (1.05 - step * 0.25)
				beam.Color = ColorSequence.new(EMBER)
				beam.Segments = 1
				beam.FaceCamera = true
				beam.LightInfluence = 0
				-- Adding light would wash the cracks out on a pale hand.
				beam.LightEmission = 0
				beam.Brightness = 1.6
				beam.Enabled = false
				beam.Parent = last
				table.insert(beams, beam)
			end
			last = point
		end
	end
	return beams
end

local function newHandFire(hand: BasePart, scale: number, isFull: boolean): HandFire
	const width = hand.Size.X
	-- The fingers are the bottom of an R15 hand.
	const fingertips = Vector3.new(0, -hand.Size.Y / 2 - width * 0.12, 0)
	const flames = Instance.new("Attachment")
	flames.Name = "HandFire"
	flames.Parent = hand

	const base = newLayer("Base", "explosion01_core_main.dds", flames)
	base.Color = ColorSequence.new(Color3.fromRGB(255, 220, 180))
	base.Brightness = 1.3
	base.LightEmission = 0.8
	base.Lifetime = NumberRange.new(0.25, 0.4)
	base.SpreadAngle = Vector2.new(12, 12)

	const wisps = newLayer("Wisps", "fire_main.dds", flames)
	wisps.Color = ColorSequence.new(Color3.fromRGB(255, 130, 50))
	wisps.Brightness = 4
	wisps.Lifetime = NumberRange.new(0.3, 0.5)
	wisps.SpreadAngle = Vector2.new(20, 20)

	const sparks = newLayer("Sparks", "sparkles_main.dds", flames)
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 110, 20))
	sparks.Brightness = 4
	sparks.Lifetime = NumberRange.new(0.4, 0.8)
	sparks.SpreadAngle = Vector2.new(30, 30)
	sparks.Speed = NumberRange.new(2 * width, 4 * width)
	sparks.Size = NumberSequence.new(0.06 * width, 0)

	const light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 140, 60)
	light.Range = 7
	light.Brightness = 0
	light.Parent = hand

	const cracks = addCracks(hand, scale, if isFull then CRACKS else CRACKS // 2)
	const rate = if isFull then 1 else 0.5
	local lastFlame = -1
	local lastEmbers = -1
	local lightAt = 0

	return {
		Hand = hand,
		Update = function(flame: number, embers: number, isLively: boolean)
			if flame > 0 then
				-- Fire rises, whichever way the hand is turned.
				flames.WorldCFrame = CFrame.new(hand.CFrame * fingertips)
			end
			-- In steps, so nothing is set on most frames.
			const flameStep = math.round(flame * 8) / 8
			if flameStep ~= lastFlame then
				lastFlame = flameStep
				const size = width * (0.4 + 0.6 * flameStep)
				base.Rate = 45 * rate * math.min(flameStep, 1)
				base.Size = NumberSequence.new(1 * size, 0)
				base.Speed = NumberRange.new(2 * size, 3 * size)
				wisps.Rate = 30 * rate * math.min(flameStep, 1)
				wisps.Size = NumberSequence.new(0.95 * size, 0)
				wisps.Speed = NumberRange.new(2.6 * size, 3.8 * size)
				sparks.Rate = if isFull then 7 * flameStep else 0
			end
			const emberStep = math.round(embers * 16) / 16
			if emberStep ~= lastEmbers then
				lastEmbers = emberStep
				for _, beam in cracks do
					beam.Enabled = emberStep > 0
					beam.Transparency = NumberSequence.new(1 - emberStep)
				end
			end
			const now = os.clock()
			if now >= lightAt then
				-- Each change makes Roblox work out the light around it again.
				lightAt = now + LIGHT_STEP
				const flicker = if isLively then 0.15 * math.noise(now * 5, 0.5) else 0
				light.Brightness = flame * (0.9 + flicker) + embers * 0.15
			end
		end,
	}
end

return newHandFire
