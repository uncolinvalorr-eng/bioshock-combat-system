--!strict

const CollectionService = game:GetService("CollectionService")

const DROP_GRAVITY = 196.2
const DRAW_DISTANCE = 80
const MAX_FALL = 60
-- Seconds between two drops from one spot.
const MIN_GAP = 0.8
const MAX_GAP = 3

type DripConfig = {
	SoundId: string,
	Volume: number,
	SoundGroup: SoundGroup,
}

local Module = {}

local function newEmitter(parent: Attachment): ParticleEmitter
	const emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	emitter.Color = ColorSequence.new(Color3.fromRGB(197, 220, 215))
	emitter.LightInfluence = 1
	emitter.LightEmission = 0.2
	emitter.Parent = parent
	return emitter
end

local function dripAsync(source: BasePart, config: DripConfig)
	const from = source.Position
	const top = Instance.new("Attachment")
	top.Parent = source
	const drop = newEmitter(top)
	drop.Speed = NumberRange.new(0)
	drop.Acceleration = Vector3.new(0, -DROP_GRAVITY, 0)
	drop.Size = NumberSequence.new(0.15)
	drop.Squash = NumberSequence.new(0, 2)
	drop.Transparency = NumberSequence.new(0.3)

	const landing = Instance.new("Attachment")
	landing.Parent = source
	const splash = newEmitter(landing)
	splash.EmissionDirection = Enum.NormalId.Top
	splash.Speed = NumberRange.new(3, 6)
	splash.SpreadAngle = Vector2.new(50, 50)
	splash.Acceleration = Vector3.new(0, -40, 0)
	splash.Lifetime = NumberRange.new(0.12, 0.22)
	splash.Size = NumberSequence.new(0.08)
	splash.Transparency = NumberSequence.new(0.4, 1)

	const sound = Instance.new("Sound")
	sound.SoundId = config.SoundId
	sound.Volume = config.Volume
	sound.SoundGroup = config.SoundGroup
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 4
	sound.RollOffMaxDistance = 40
	sound.Parent = landing

	while true do
		task.wait(MIN_GAP + math.random() * (MAX_GAP - MIN_GAP))
		if (workspace.CurrentCamera.CFrame.Position - from).Magnitude > DRAW_DISTANCE then
			continue
		end
		-- Looked up every time, so a drop also lands on a player passing under it.
		const result = workspace:Raycast(from, Vector3.yAxis * -MAX_FALL)
		if not result or result.Distance < 0.5 then
			continue
		end
		const fallTime = math.sqrt(2 * result.Distance / DROP_GRAVITY)
		drop.Lifetime = NumberRange.new(fallTime)
		landing.WorldPosition = result.Position + Vector3.yAxis * 0.05
		drop:Emit(1)
		task.wait(fallTime)
		splash:Emit(4)
		sound.PlaybackSpeed = 2.2 + math.random() * 0.8
		sound:Play()
	end
end

--[[
	Makes water drip from every part with this tag, onto whatever is below it.
]]
function Module:RegisterDripTag(tag: string, config: DripConfig)
	const threads: { [Instance]: thread } = {}
	local function add(instance: Instance)
		if instance:IsA("BasePart") and not threads[instance] then
			threads[instance] = task.spawn(dripAsync, instance, config)
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(instance: Instance)
		const thread = threads[instance]
		if thread then
			threads[instance] = nil
			task.cancel(thread)
		end
	end)
	for _, instance in CollectionService:GetTagged(tag) do
		add(instance)
	end
end

return Module
