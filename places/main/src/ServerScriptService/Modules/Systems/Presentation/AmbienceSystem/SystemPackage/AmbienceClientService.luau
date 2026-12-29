--!strict
const CollectionService = game:GetService("CollectionService")
const SoundService = game:GetService("SoundService")
const TweenService = game:GetService("TweenService")

const CHECK_INTERVAL = 0.25
const CROSSFADE_TIME = 2
const QUIET_VOLUME = 0.5
const MIN_WAIT, MAX_WAIT = 20, 60
const MIN_DISTANCE, MAX_DISTANCE = 25, 50

export type Ambience = {
	BedId: string,
	BedSpeed: number,
	Volume: number,
	Reverb: Enum.ReverbType,
	OneShotIds: { string },
}

type Config = {
	-- Parts with this tag and a string attribute "Ambience" choose the sound inside them.
	ZoneTag: string,
	DefaultAmbience: string,
	Ambiences: { [string]: Ambience },
}

local config: Config = { ZoneTag = "", DefaultAmbience = "", Ambiences = {} }

const beds: { [string]: Sound } = {}
local currentName: string? = nil
local isQuiet = false

local function getGroup(): SoundGroup
	return SoundService.Effects.Ambience
end

-- The smallest zone around the position wins, so a closet can sit inside a hall.
local function getAmbienceName(position: Vector3): string
	local bestName = config.DefaultAmbience
	local bestVolume = math.huge
	for _, zone in CollectionService:GetTagged(config.ZoneTag) do
		if not zone:IsA("BasePart") or not zone:IsDescendantOf(workspace) then
			continue
		end
		const name = zone:GetAttribute("Ambience")
		if type(name) ~= "string" or not config.Ambiences[name] then
			continue
		end
		const offset = zone.CFrame:PointToObjectSpace(position)
		const half = zone.Size / 2
		const isInside = math.abs(offset.X) <= half.X
			and math.abs(offset.Y) <= half.Y
			and math.abs(offset.Z) <= half.Z
		const volume = zone.Size.X * zone.Size.Y * zone.Size.Z
		if isInside and volume < bestVolume then
			bestName = name
			bestVolume = volume
		end
	end
	return bestName
end

local function fadeBed(bed: Sound, volume: number)
	-- Rising on Out and falling on In keeps the two beds' combined loudness steady.
	const direction = if volume > 0 then Enum.EasingDirection.Out else Enum.EasingDirection.In
	const info = TweenInfo.new(CROSSFADE_TIME, Enum.EasingStyle.Sine, direction)
	const tween = TweenService:Create(bed, info, { Volume = volume })
	if volume > 0 then
		bed.Playing = true
	else
		tween.Completed:Once(function(state)
			-- Walking back in cancels this tween, and the bed must keep playing then.
			if state == Enum.PlaybackState.Completed then
				bed.Playing = false
			end
		end)
	end
	tween:Play()
end

local function setAmbience(name: string)
	if name == currentName then
		return
	end
	const oldBed = currentName and beds[currentName]
	const newBed = beds[name]
	currentName = name
	if oldBed then
		fadeBed(oldBed, 0)
	end
	if newBed then
		fadeBed(newBed, config.Ambiences[name].Volume)
	end
	SoundService.AmbientReverb = config.Ambiences[name].Reverb
end

local function setAmbienceQuiet(shouldBeQuiet: boolean)
	const group = getGroup()
	if shouldBeQuiet == isQuiet then
		return
	end
	isQuiet = shouldBeQuiet
	const info = TweenInfo.new(if isQuiet then 0.5 else 3)
	TweenService:Create(group, info, { Volume = if isQuiet then QUIET_VOLUME else 1 }):Play()
end

local function playOneShot()
	const soundIds = if currentName then config.Ambiences[currentName].OneShotIds else {}
	if isQuiet or #soundIds == 0 then
		return
	end
	const angle = math.random() * 2 * math.pi
	const distance = MIN_DISTANCE + math.random() * (MAX_DISTANCE - MIN_DISTANCE)
	const offset =
		Vector3.new(math.cos(angle) * distance, math.random() * 8, math.sin(angle) * distance)

	const attachment = Instance.new("Attachment")
	const sound = Instance.new("Sound")
	sound.SoundId = soundIds[math.random(#soundIds)]
	sound.Volume = 0.4
	sound.PlaybackSpeed = 0.9 + math.random() * 0.2
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 20
	sound.RollOffMaxDistance = 120
	sound.SoundGroup = getGroup()
	sound.Parent = attachment
	attachment.Parent = workspace.Terrain
	attachment.WorldPosition = workspace.CurrentCamera.CFrame.Position + offset
	sound:Play()
	-- Ended never fires for a sound that fails to load, so remove it by time.
	task.delay(15, function()
		attachment:Destroy()
	end)
end

local function startAmbience()
	for name, ambience in config.Ambiences do
		if ambience.BedId == "" then
			continue
		end
		const bed = Instance.new("Sound")
		bed.Name = `{name}Bed`
		bed.SoundId = ambience.BedId
		bed.PlaybackSpeed = ambience.BedSpeed
		bed.Looped = true
		bed.Volume = 0
		bed.SoundGroup = getGroup()
		bed.Parent = SoundService
		beds[name] = bed
	end

	task.spawn(function()
		while true do
			setAmbience(getAmbienceName(workspace.CurrentCamera.CFrame.Position))
			task.wait(CHECK_INTERVAL)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(MIN_WAIT + math.random() * (MAX_WAIT - MIN_WAIT))
			playOneShot()
		end
	end)
end

local Module = {}

function Module:Configure(newConfig: Config)
	config = newConfig
end

-- Turns the background down and holds back distant noises, as during a fight.
function Module:SetQuiet(shouldBeQuiet: boolean)
	setAmbienceQuiet(shouldBeQuiet)
end

function Module:Start()
	startAmbience()
end

return Module
