--!strict

const CollectionService = game:GetService("CollectionService")

const DROP_GRAVITY = 196.2
const DRAW_DISTANCE = 80
const MAX_FALL = 60
-- Seconds between two drops from one spot.
const MIN_GAP = 0.8
const MAX_GAP = 3
-- Studs per second a jet leaves its crack at.
const JET_SPEED = 13
const JET_STEP = 0.03
const JET_MAX_TIME = 0.6
const JET_DISTANCE = 90
-- Seconds between two checks of whether a jet is near enough to run.
const JET_CHECK_GAP = 0.4

type DripConfig = {
	-- Each jet or drip keeps one of these, picked at random. A jet loops it, and
	-- a drip plays it once for each drop. Silent when empty.
	SoundIds: { string },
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

local function newSound(parent: Attachment, config: DripConfig): Sound
	const sound = Instance.new("Sound")
	if #config.SoundIds > 0 then
		sound.SoundId = config.SoundIds[math.random(#config.SoundIds)]
	end
	sound.Volume = config.Volume
	sound.SoundGroup = config.SoundGroup
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 4
	sound.RollOffMaxDistance = 40
	sound.Parent = parent
	return sound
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

	const sound = newSound(landing, config)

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
		if #config.SoundIds > 0 then
			sound.PlaybackSpeed = 0.9 + math.random() * 0.2
			sound:Play()
		end
	end
end

-- Where a jet lands and how long the water takes to get there.
local function getJetLanding(source: BasePart): (Vector3, number)
	const velocity = source.CFrame.LookVector * JET_SPEED
	local position = source.Position
	for step = 1, math.ceil(JET_MAX_TIME / JET_STEP) do
		const time = step * JET_STEP
		const after = source.Position
			+ velocity * time
			- Vector3.yAxis * DROP_GRAVITY * time ^ 2 / 2
		const result = workspace:Raycast(position, after - position)
		-- The first steps can still be inside the glass the water comes through.
		if result and step > 2 then
			return result.Position, time
		end
		position = after
	end
	return position, JET_MAX_TIME
end

local function sprayAsync(source: BasePart, config: DripConfig)
	const crack = Instance.new("Attachment")
	crack.Parent = source
	const jet = newEmitter(crack)
	jet.EmissionDirection = Enum.NormalId.Front
	jet.Speed = NumberRange.new(JET_SPEED * 0.9, JET_SPEED * 1.1)
	jet.SpreadAngle = Vector2.new(3, 3)
	jet.Acceleration = Vector3.new(0, -DROP_GRAVITY, 0)
	jet.Orientation = Enum.ParticleOrientation.VelocityParallel
	jet.Size = NumberSequence.new(0.18, 0.35)
	jet.Squash = NumberSequence.new(1.5)
	jet.Transparency = NumberSequence.new(0.35, 0.6)
	jet.Rate = 70

	const landing = Instance.new("Attachment")
	landing.Parent = source
	const splash = newEmitter(landing)
	splash.EmissionDirection = Enum.NormalId.Top
	splash.Speed = NumberRange.new(4, 9)
	splash.SpreadAngle = Vector2.new(60, 60)
	splash.Acceleration = Vector3.new(0, -50, 0)
	splash.Lifetime = NumberRange.new(0.15, 0.3)
	splash.Size = NumberSequence.new(0.12, 0.05)
	splash.Transparency = NumberSequence.new(0.4, 1)
	splash.Rate = 45

	const sound = newSound(landing, config)
	sound.Looped = true
	-- Leaks close together would otherwise sound like one louder leak.
	sound.PlaybackSpeed = 0.9 + math.random() * 0.2

	-- The room around a leak never changes, so its landing is worked out once.
	local isPlaced = false
	while true do
		const distance = (workspace.CurrentCamera.CFrame.Position - source.Position).Magnitude
		const isNear = distance < JET_DISTANCE
		if isNear and not isPlaced then
			isPlaced = true
			const position, time = getJetLanding(source)
			landing.WorldCFrame = CFrame.new(position + Vector3.yAxis * 0.05)
			jet.Lifetime = NumberRange.new(time)
		end
		jet.Enabled = isNear
		splash.Enabled = isNear
		if #config.SoundIds > 0 and isNear ~= sound.Playing then
			sound.Playing = isNear
		end
		task.wait(JET_CHECK_GAP)
	end
end

local function runForTag(
	tag: string,
	config: DripConfig,
	runAsync: (source: BasePart, config: DripConfig) -> ()
)
	const threads: { [Instance]: thread } = {}
	local function add(instance: Instance)
		if instance:IsA("BasePart") and not threads[instance] then
			threads[instance] = task.spawn(runAsync, instance, config)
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

--[[
	Makes water drip from every part with this tag, onto whatever is below it.
]]
function Module:RegisterDripTag(tag: string, config: DripConfig)
	runForTag(tag, config, dripAsync)
end

--[[
	Makes water spray without stopping from every part with this tag, the way the
	part faces.
]]
function Module:RegisterJetTag(tag: string, config: DripConfig)
	runForTag(tag, config, sprayAsync)
end

return Module
