--!strict
const GuiService = game:GetService("GuiService")

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const SoundService = game:GetService("SoundService")

const STRIDE = 8
const WALK_SPEED = 16
const GROUND_GAP = 0.5
const HEARING_DISTANCE = 80
const STOP_TIME = 0.2
const TELEPORT_DISTANCE = 10
const OWN_VOLUME = 0.35
const OTHER_VOLUME = 0.65

type StepSounds = { [string]: { string } }

-- Four sound ids per surface. An empty list uses Stone.
local stepSounds: StepSounds = { Stone = {} }
-- Replaces the recordings of Roblox's own character sounds, by their names.
local characterSounds: { [string]: string? } = {}

local Module = {}

const SURFACES: { [Enum.Material]: string } = {
	[Enum.Material.Metal] = "Metal",
	[Enum.Material.DiamondPlate] = "Metal",
	[Enum.Material.CorrodedMetal] = "Metal",
	[Enum.Material.Foil] = "Metal",
	[Enum.Material.Wood] = "Wood",
	[Enum.Material.WoodPlanks] = "Wood",
	[Enum.Material.Marble] = "Tile",
	[Enum.Material.CeramicTiles] = "Tile",
	[Enum.Material.Glass] = "Tile",
	[Enum.Material.Carpet] = "Soft",
	[Enum.Material.Fabric] = "Soft",
	[Enum.Material.Leather] = "Soft",
	[Enum.Material.Rubber] = "Soft",
	[Enum.Material.Cardboard] = "Soft",
	[Enum.Material.Grass] = "Loose",
	[Enum.Material.LeafyGrass] = "Loose",
	[Enum.Material.Ground] = "Loose",
	[Enum.Material.Mud] = "Loose",
	[Enum.Material.Sand] = "Loose",
	[Enum.Material.Snow] = "Loose",
	[Enum.Material.Pebble] = "Loose",
	[Enum.Material.Water] = "Water",
}

export type Walker = {
	Character: Model,
	Humanoid: Humanoid,
	Root: BasePart?,
	Volume: number,
	-- Counts steps. A foot lands each time it passes a whole number.
	Phase: number,
	Speed: number,
	StillTime: number,
	LastPosition: Vector3,
	LastSoundId: string?,
	Sounds: { [string]: Sound },
	Connections: { RBXScriptConnection },
}

const walkers: { [Walker]: true } = {}
local ownWalker: Walker? = nil

local function getSurface(walker: Walker, root: BasePart): string?
	const params = RaycastParams.new()
	params.ExcludeInstances = { walker.Character }
	const length = root.Size.Y / 2 + walker.Humanoid.HipHeight + GROUND_GAP
	const result = workspace:Raycast(root.Position, Vector3.new(0, -length, 0), params)
	if not result then
		return nil
	end
	const override = result.Instance:GetAttribute("StepSound")
	if type(override) == "string" then
		return override
	end
	return SURFACES[result.Material] or "Stone"
end

local function pickSoundId(surface: string, lastSoundId: string?): string?
	local soundIds = stepSounds[surface]
	if not soundIds or #soundIds == 0 then
		soundIds = stepSounds.Stone
	end
	if #soundIds == 0 then
		return nil
	end
	const index = math.random(#soundIds)
	-- Moving on by one keeps the same recording from playing twice in a row.
	return if soundIds[index] == lastSoundId
		then soundIds[index % #soundIds + 1]
		else soundIds[index]
end

local function getSound(walker: Walker, root: BasePart, soundId: string): Sound
	const existing = walker.Sounds[soundId]
	if existing then
		return existing
	end
	const sound = Instance.new("Sound")
	sound.Name = "Step"
	sound.SoundId = soundId
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = HEARING_DISTANCE
	sound.SoundGroup = SoundService.Effects
	sound.Parent = root
	walker.Sounds[soundId] = sound
	return sound
end

local function playStep(walker: Walker, root: BasePart, loudness: number)
	const camera = workspace.CurrentCamera
	if (camera.CFrame.Position - root.Position).Magnitude > HEARING_DISTANCE then
		return
	end
	const surface = getSurface(walker, root)
	const soundId = surface and pickSoundId(surface, walker.LastSoundId)
	if not soundId then
		return
	end
	walker.LastSoundId = soundId
	const sound = getSound(walker, root, soundId)
	sound.Volume = walker.Volume * loudness * (0.9 + math.random() * 0.2)
	sound.PlaybackSpeed = 0.94 + math.random() * 0.12
	sound:Play()
end

local function updateWalker(walker: Walker, deltaTime: number)
	const root = walker.Root
	if not root or not root:IsDescendantOf(workspace) then
		return
	end
	const position = root.Position
	const distance = ((position - walker.LastPosition) * Vector3.new(1, 0, 1)).Magnitude
	walker.LastPosition = position
	if distance > TELEPORT_DISTANCE or deltaTime <= 0 then
		return
	end

	const speed = distance / deltaTime
	walker.Speed += (speed - walker.Speed) * (1 - math.exp(-10 * deltaTime))
	if speed < 0.5 then
		walker.StillTime += deltaTime
		if walker.StillTime > STOP_TIME then
			-- Half a step in, so the first step comes soon after setting off.
			walker.Phase = 0.5
		end
		return
	end

	walker.StillTime = 0
	const stepsBefore = math.floor(walker.Phase)
	walker.Phase += distance / STRIDE
	if math.floor(walker.Phase) > stepsBefore then
		playStep(walker, root, math.clamp(walker.Speed / WALK_SPEED, 0.5, 1.25))
	end
end

local function replaceDefaultSound(child: Instance)
	const soundId = characterSounds[child.Name]
	if not soundId then
		return
	end
	if child:IsA("Sound") then
		child.SoundId = soundId
	elseif child:IsA("AudioPlayer") then
		child.Asset = soundId
	end
end

-- Roblox's script switches this sound on and off but never resets its volume.
local function changeDefaultSound(child: Instance)
	replaceDefaultSound(child)
	if child.Name ~= "Running" then
		return
	end
	-- The type checker needs a branch for each class.
	-- selene: allow(if_same_then_else)
	if child:IsA("Sound") then
		child.Volume = 0
	elseif child:IsA("AudioPlayer") then
		child.Volume = 0
	end
end

local function trackSteps(character: Model, humanoid: Humanoid, volume: number): Walker
	const walker: Walker = {
		Character = character,
		Humanoid = humanoid,
		Root = nil,
		Volume = volume,
		Phase = 0.5,
		Speed = 0,
		StillTime = 0,
		LastPosition = Vector3.zero,
		LastSoundId = nil,
		Sounds = {},
		Connections = {},
	}

	-- With streaming on, the root can leave and come back as a new part.
	local function onChildAdded(child: Instance)
		if child.Name ~= "HumanoidRootPart" or not child:IsA("BasePart") then
			return
		end
		walker.Root = child
		walker.LastPosition = child.Position
		table.clear(walker.Sounds)
		table.insert(walker.Connections, child.ChildAdded:Connect(changeDefaultSound))
		for _, sound in child:GetChildren() do
			changeDefaultSound(sound)
		end
	end

	table.insert(walker.Connections, character.ChildAdded:Connect(onChildAdded))
	table.insert(
		walker.Connections,
		humanoid.StateChanged:Connect(function(_, state)
			const root = walker.Root
			if state ~= Enum.HumanoidStateType.Landed or not root then
				return
			end
			const fallSpeed = -root.AssemblyLinearVelocity.Y
			if fallSpeed > 20 then
				walker.Phase = 0
				playStep(walker, root, math.clamp(fallSpeed / 35, 1, 2))
			end
		end)
	)
	for _, child in character:GetChildren() do
		onChildAdded(child)
	end
	walkers[walker] = true
	return walker
end

local function stopSteps(walker: Walker)
	walkers[walker] = nil
	for _, connection in walker.Connections do
		connection:Disconnect()
	end
	for _, sound in walker.Sounds do
		sound:Destroy()
	end
end

-- The view bob reads its phase from this. Nil while there is no character.
local function getOwnWalker(): Walker?
	return ownWalker
end

local function trackPlayer(player: Player)
	const isOwn = player == Players.LocalPlayer
	local walker: Walker? = nil

	local function onCharacterAdded(character: Model)
		const humanoid = character:WaitForChild("Humanoid") :: Humanoid
		if player.Character ~= character then
			return
		end
		if walker then
			stopSteps(walker)
		end
		walker = trackSteps(character, humanoid, if isOwn then OWN_VOLUME else OTHER_VOLUME)
		if isOwn then
			ownWalker = walker
		end
	end

	player.CharacterAdded:Connect(onCharacterAdded)
	player.CharacterRemoving:Connect(function()
		if walker then
			stopSteps(walker)
			walker = nil
		end
		if isOwn then
			ownWalker = nil
		end
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
end

local function startFootsteps()
	-- One copy of each sound stays loaded, so the first step on a new floor isn't late.
	for _, soundIds in stepSounds do
		for _, soundId in soundIds do
			const sound = Instance.new("Sound")
			sound.Name = "LoadedStep"
			sound.SoundId = soundId
			sound.Parent = SoundService
		end
	end

	Players.PlayerAdded:Connect(trackPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(trackPlayer, player)
	end
	-- Before the camera and the view model, so the bob reads this frame's phase.
	RunService:BindToRenderStep(
		"Footsteps",
		Enum.RenderPriority.Input.Value,
		function(deltaTime: number)
			for walker in walkers do
				updateWalker(walker, deltaTime)
			end
		end
	)
end

local bobAmount = 0

local function getBob(walker: Walker, deltaTime: number): Vector3
	const isWalking = walker.Speed > 0.5
		and walker.Humanoid.FloorMaterial ~= Enum.Material.Air
		and not GuiService.ReducedMotionEnabled
	const target = if isWalking then 1 else 0
	bobAmount += (target - bobAmount) * (1 - math.exp(-12 * deltaTime))
	-- Lowest exactly when a foot lands, leaning left on one step and right on the next.
	const swing = walker.Phase * math.pi
	return Vector3.new(math.cos(swing) * 0.03, -math.cos(swing * 2) * 0.05, 0) * bobAmount
end

function Module:SetCharacterSounds(newCharacterSounds: { [string]: string? })
	characterSounds = newCharacterSounds
end

function Module:SetStepSounds(newStepSounds: StepSounds)
	stepSounds = newStepSounds
end

--[[
	Gives a character that isn't a player its own steps. Pass the result to
	StopSteps when it is removed.
]]
function Module:TrackSteps(character: Model, humanoid: Humanoid, volume: number): Walker
	return trackSteps(character, humanoid, volume)
end

function Module:StopSteps(walker: Walker)
	stopSteps(walker)
end

-- The arms' walking movement, lowest exactly when the player's foot lands.
function Module:GetBob(deltaTime: number): Vector3
	const walker = getOwnWalker()
	return if walker then getBob(walker, deltaTime) else Vector3.zero
end

function Module:Start()
	startFootsteps()
end

return Module
