--!strict
-- The ball of fire where the snap lands, which the lasting fire grows out of.

const Debris = game:GetService("Debris")
const TweenService = game:GetService("TweenService")

const PARTICLES = "rbxasset://textures/particles/"
const LIFE = 2
const LIGHT_TIME = 0.6
-- It starts inside a body or on the floor, so it is drawn this far in front.
const FRONT = 1.5

local function newLayer(name: string, texture: string, parent: Attachment): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Texture = PARTICLES .. texture
	emitter.Enabled = false
	emitter.LightInfluence = 0
	emitter.LightEmission = 1
	emitter.Rotation = NumberRange.new(-360, 360)
	emitter.RotSpeed = NumberRange.new(-80, 80)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Drag = 4
	emitter.ZOffset = FRONT
	emitter.Parent = parent
	return emitter
end

return function(position: Vector3, isFull: boolean, isLively: boolean)
	const point = Instance.new("Attachment")
	point.Name = "FireBurst"
	point.Parent = workspace.Terrain
	point.WorldPosition = position
	Debris:AddItem(point, LIFE)

	const ball = newLayer("Ball", "fire_main.dds", point)
	ball.Color = ColorSequence.new(Color3.fromRGB(255, 200, 120), Color3.fromRGB(255, 90, 25))
	ball.Brightness = 3
	ball.Lifetime = NumberRange.new(0.35, 0.65)
	ball.Speed = NumberRange.new(4, 11)
	ball.Acceleration = Vector3.new(0, 7, 0)
	ball.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.8),
		NumberSequenceKeypoint.new(0.3, 2.4),
		NumberSequenceKeypoint.new(1, 0.4),
	})
	ball.Transparency = NumberSequence.new(0.2, 1)
	ball:Emit(if isFull then 24 else 12)

	if isFull then
		const sparks = newLayer("Sparks", "sparkles_main.dds", point)
		sparks.Color = ColorSequence.new(Color3.fromRGB(255, 110, 20))
		sparks.Brightness = 4
		sparks.Lifetime = NumberRange.new(0.6, 1.2)
		sparks.Speed = NumberRange.new(10, 22)
		sparks.Acceleration = Vector3.new(0, -18, 0)
		sparks.Size = NumberSequence.new(0.14, 0)
		sparks:Emit(18)
	end
	if isLively then
		const light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 140, 60)
		light.Range = 16
		light.Brightness = 3
		light.Parent = point
		TweenService:Create(light, TweenInfo.new(LIGHT_TIME), { Brightness = 0 }):Play()
	end
end
