--!strict

const Debris = game:GetService("Debris")

const LIFE = 0.2
const FADE = 0.08
const RESHAPE = 0.05
const CORE_WIDTH = 0.06
const GLOW_WIDTH = 0.24
const CORE = Color3.fromRGB(235, 245, 255)
const GLOW = Color3.fromRGB(90, 170, 255)

export type BoltOptions = {
	-- Lines drawn over each other. One looks like a bent wire.
	Strands: number,
	-- Off for players who asked for less motion: one shape and no flash.
	IsLively: boolean,
}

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

local function playImpact(position: Vector3, isLively: boolean)
	const point = Instance.new("Attachment")
	point.Parent = workspace.Terrain
	point.WorldPosition = position
	Debris:AddItem(point, 1)

	const sparks = Instance.new("ParticleEmitter")
	sparks.Enabled = false
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(GLOW)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Brightness = 3
	sparks.Lifetime = NumberRange.new(0.2, 0.5)
	sparks.Speed = NumberRange.new(6, 14)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Acceleration = Vector3.new(0, -40, 0)
	sparks.Size = NumberSequence.new(0.15, 0)
	sparks.Parent = point
	sparks:Emit(10)

	if isLively then
		const light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(120, 190, 255)
		light.Brightness = 4
		light.Range = 14
		light.Parent = point
		Debris:AddItem(light, LIFE)
	end
end

local function playBoltAsync(from: Vector3, to: Vector3, options: BoltOptions)
	playImpact(to, options.IsLively)
	const segments = math.clamp(math.round((to - from).Magnitude / 3), 6, 12)
	const strands: { { Attachment } } = {}
	const cores: { Beam } = {}
	const glows: { Beam } = {}
	for _ = 1, options.Strands do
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
				const core = NumberRange.new(CORE_WIDTH * near, CORE_WIDTH * far)
				const glow = NumberRange.new(GLOW_WIDTH * near, GLOW_WIDTH * far)
				table.insert(cores, addBeam(last, point, core, CORE))
				table.insert(glows, addBeam(last, point, glow, GLOW))
			end
		end
		table.insert(strands, strand)
	end

	const startedAt = os.clock()
	local reshapeAt = 0
	while os.clock() - startedAt < LIFE do
		const elapsed = os.clock() - startedAt
		if elapsed >= reshapeAt then
			reshapeAt = if options.IsLively then reshapeAt + RESHAPE else math.huge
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
	-- The beams are inside the points, so they go too.
	for _, strand in strands do
		for _, point in strand do
			point:Destroy()
		end
	end
end

return playBoltAsync
