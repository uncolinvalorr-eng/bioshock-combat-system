--!strict

const CollectionService = game:GetService("CollectionService")
const Debris = game:GetService("Debris")
const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

const PARTICLES = "rbxasset://textures/particles/"
const LIGHT_BRIGHTNESS = 2
const FLICKER = 0.6
const FLICKER_SPEED = 5
const FLICKER_DISTANCE = 80
-- Each change makes Roblox work out the light around the fire again, so it
-- changes 12 times a second instead of every frame.
const FLICKER_STEP = 1 / 12
const BURN_OUT_TIME = 2

type FireConfig = {
	-- Put on the layers a fire still reads without.
	DetailTag: string,
}

local Module = {}

const lights: { [Instance]: PointLight } = {}

local function fadeOut(size: number): NumberSequence
	return NumberSequence.new(size, 0)
end

local function newLayer(name: string, texture: string): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Texture = PARTICLES .. texture
	emitter.Rotation = NumberRange.new(-360, 360)
	emitter.RotSpeed = NumberRange.new(-50, 50)
	emitter.LightInfluence = 0
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.1, 0.2),
		NumberSequenceKeypoint.new(0.7, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	})
	return emitter
end

local function addFire(attachment: Attachment, scale: number, config: FireConfig): PointLight
	const base = newLayer("Base", "explosion01_core_main.dds")
	base.Color = ColorSequence.new(Color3.fromRGB(255, 220, 180))
	base.Brightness = 1.3
	base.LightEmission = 0.8
	base.Lifetime = NumberRange.new(0.7, 1.1)
	base.Rate = 15
	base.Speed = NumberRange.new(2.5 * scale, 3.5 * scale)
	base.SpreadAngle = Vector2.new(15, 15)
	base.Size = fadeOut(2.5 * scale)
	base.Parent = attachment

	const wisps = newLayer("Wisps", "fire_main.dds")
	wisps.Color = ColorSequence.new(Color3.fromRGB(255, 130, 50))
	wisps.Brightness = 4
	wisps.LightEmission = 1
	wisps.Lifetime = NumberRange.new(0.8, 1.3)
	wisps.Rate = 12
	wisps.Speed = NumberRange.new(3 * scale, 4 * scale)
	wisps.SpreadAngle = Vector2.new(25, 25)
	wisps.Size = fadeOut(2 * scale)
	wisps.ZOffset = 0.2
	wisps:AddTag(config.DetailTag)
	wisps.Parent = attachment

	const sparks = newLayer("Sparks", "sparkles_main.dds")
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 110, 20))
	sparks.Brightness = 4
	sparks.LightEmission = 1
	sparks.Lifetime = NumberRange.new(1, 1.75)
	sparks.Rate = 8
	sparks.Speed = NumberRange.new(4 * scale, 8 * scale)
	sparks.SpreadAngle = Vector2.new(35, 35)
	sparks.Drag = 1
	sparks.Size = fadeOut(0.12)
	sparks:AddTag(config.DetailTag)
	sparks.Parent = attachment

	const smoke = newLayer("Smoke", "smoke_main.dds")
	smoke.Color = ColorSequence.new(Color3.fromRGB(45, 42, 40))
	smoke.LightInfluence = 1
	smoke.Lifetime = NumberRange.new(2, 3)
	smoke.Rate = 5
	smoke.Speed = NumberRange.new(3 * scale, 4 * scale)
	smoke.SpreadAngle = Vector2.new(8, 8)
	smoke.Size = NumberSequence.new(1 * scale, 4 * scale)
	smoke.ZOffset = -0.5
	smoke.Parent = attachment

	const light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 140, 60)
	light.Brightness = LIGHT_BRIGHTNESS
	light.Range = 14 * scale
	light.Parent = attachment
	return light
end

-- Stops the flames and lets the ones already in the air finish.
local function burnOut(attachment: Attachment, light: PointLight)
	for _, layer in attachment:GetChildren() do
		if layer:IsA("ParticleEmitter") then
			layer.Enabled = false
		end
	end
	TweenService:Create(light, TweenInfo.new(BURN_OUT_TIME / 2), { Brightness = 0 }):Play()
	Debris:AddItem(attachment, BURN_OUT_TIME)
end

local flickerAt = 0

local function flicker()
	const now = os.clock()
	if GuiService.ReducedMotionEnabled or now < flickerAt then
		return
	end
	flickerAt = now + FLICKER_STEP
	const eye = workspace.CurrentCamera.CFrame.Position
	for source, light in lights do
		const position = (source :: BasePart).Position
		if (position - eye).Magnitude < FLICKER_DISTANCE then
			-- The position keeps two fires from flickering together.
			const noise = math.noise(now * FLICKER_SPEED, position.X, position.Z)
			light.Brightness = LIGHT_BRIGHTNESS + FLICKER * noise
		end
	end
end

--[[
	Burns a fire on every part with this tag. A number attribute "Scale" on the
	part changes its size, and 1 is about 3 studs high. "Front" draws the flames
	that many studs nearer the camera, for a fire inside something solid.
]]
function Module:RegisterFireTag(tag: string, config: FireConfig)
	local function add(instance: Instance)
		if not instance:IsA("BasePart") or lights[instance] then
			return
		end
		const scale = instance:GetAttribute("Scale")
		const attachment = Instance.new("Attachment")
		attachment.Name = "Fire"
		attachment.Parent = instance
		lights[instance] =
			addFire(attachment, if typeof(scale) == "number" then scale else 1, config)
		const front = instance:GetAttribute("Front")
		if typeof(front) == "number" then
			for _, layer in attachment:GetChildren() do
				if layer:IsA("ParticleEmitter") then
					layer.ZOffset += front
				end
			end
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(instance: Instance)
		const light = lights[instance]
		const attachment = light and light.Parent
		if light and attachment and attachment:IsA("Attachment") then
			burnOut(attachment, light)
		end
		lights[instance] = nil
	end)
	for _, instance in CollectionService:GetTagged(tag) do
		add(instance)
	end
end

function Module:Start()
	RunService.PreRender:Connect(flicker)
end

return Module
