# Footsteps

Part of `sound.md`. Read that first for what applies to every part.

## Footsteps

### What the footstep video does

A `LocalScript` in `StarterCharacterScripts`, holding `Sound`s named `Normal`, `Wood`, and `Grass`. On every `RenderStepped` it
checks `Humanoid.FloorMaterial` and copies the matching `SoundId`, speed, and volume into Roblox's `Running` sound:

| Floor | `PlaybackSpeed` (video) | `Volume` (video) |
|---|---|---|
| `Wood` | 2.5 (tried 1) | 1 |
| `Grass` | 2.5 (tried 1 and 3) | 1 |
| Anything else | 0.9 (tried 0.6) | 0.7 (the voice says 0.8) |

| Its problem | Ours |
|---|---|
| Steps come from a loop, so they drift from the feet and the camera bob | One short recording per step, timed by distance walked |
| `PlaybackSpeed` sets the pace, so changing the pace changes the pitch | Pace comes from `STRIDE`. Pitch varies by 6% at most |
| Only you hear your new steps. Others still hear plastic from you | Every client plays the steps of every character near it |
| `WoodPlanks` and `LeafyGrass` sound like "anything else" | A table sorts materials into 7 surfaces |
| `Character.HumanoidRootPart.Running` errors if the sound isn't there yet | Listens for `ChildAdded` |
| It sets properties every frame | Work happens once per step |

### Recordings to ask the person for

| Thing | Value (ours, untested) |
|---|---|
| Per surface | 4 recordings, so 28 for 7 surfaces. Start with 8: Stone and Metal |
| Length | One step each, 0.15 to 0.35 seconds. At 24 studs a second a step comes every 0.33 (calculated) |
| Silence before the hit | 0.01 seconds at most. Trim it in an audio editor |
| Loudness | Peaks within 3 dB of each other across all recordings, so `Volume` means the same for each |
| Format | Mono `.ogg` or `.wav`. Roblox takes both, up to 48 kHz and 20 MB |

Uploaded audio starts private. Give the CI, staging, and production experiences permission to use each file, or it stays
silent there.

### Timing in first person

- **A step lands each time the character has moved `STRIDE` = 8 studs sideways** (ours, untested as sound). That's 2 steps a
  second at 16 studs a second, the rate of the view model bob in `first-person/view-model.md`, which was playtested.
- **The bob and the sound share one counter**, `walker.Phase`, so the view is lowest on the frame the step plays. Replace the
  bob block in `followCamera` with `getBob` below. Two counters would drift apart.
- **The counter restarts at 0.5** after 0.2 seconds standing still, so the first step comes 4 studs after setting off: 0.25
  seconds at 16 studs a second (calculated).
- **It measures real movement**, so pushing against a wall makes no steps, and an elevator doesn't either.
- **A landing plays one step at once** above 20 studs a second, a drop of about 1 stud (calculated). A normal jump lands at about
  53 (calculated from `JumpHeight` 7.2).
- **Our own walk animation, once there is one:** put an animation event named `Step` on each frame where a foot touches the floor, and
  call `playStep` from `track:GetMarkerReachedSignal("Step")` for other players and enemies. Remove their distance timer then, or
  every step plays twice.

### Surfaces

The code casts a ray from the root to 0.5 studs below the feet at each step. `Humanoid.FloorMaterial` isn't replicated (Roblox), so
don't count on it for other players' characters. The ray also sees puddles, terrain water, and attributes.

| Surface | Materials |
|---|---|
| Metal | `Metal`, `DiamondPlate`, `CorrodedMetal`, `Foil` |
| Wood | `Wood`, `WoodPlanks` |
| Tile | `Marble`, `CeramicTiles`, `Glass` |
| Soft | `Carpet`, `Fabric`, `Leather`, `Rubber`, `Cardboard` |
| Loose | `Grass`, `LeafyGrass`, `Ground`, `Mud`, `Sand`, `Snow`, `Pebble` |
| Water | `Water`, for terrain water shallower than about 3 studs |
| Stone | Every other material, and any surface whose list is empty |

- **When the look and the material disagree**, such as a textured mesh left on `Plastic` or a puddle made from `SmoothPlastic`, add a
  string attribute `StepSound` to the part with a surface name from the table. It wins over the material.
- **A puddle needs `CanQuery` on** as well as `StepSound` = `"Water"`. Ours had it off, so the ray passed through and played the
  floor's sound (playtest). With it on, the puddle played Water and the floor around it played Stone (playtest).
- **Turn off `CanQuery` on invisible trigger parts**, or the ray can hit them instead of the floor.

### Volume and distance

All ours, untested, unless marked:

| Setting | Your own steps | Other players | Enemies |
|---|---|---|---|
| `Volume` at 16 studs a second | 0.35 | 0.65 (Roblox's default) | 0.8 |
| `RollOffMode` | `InverseTapered` | same | same |
| `RollOffMinDistance`, `RollOffMaxDistance` | 8, 80 | 8, 80 | 8, 80 |

- **Your own steps are the quietest** because they never stop, and they must not cover an enemy's.
- **Speed changes loudness:** multiplied by speed / 16, kept between 0.5 and 1.25. A slow walk is at half volume.
- **Each step varies** by 10% in volume and 6% in `PlaybackSpeed`, and never repeats the last recording.
- **What reaches the player** (calculated from Roblox's formulas, as a share of `Volume`):

| Distance in studs | 10 | 20 | 40 | 60 | 80 |
|---|---|---|---|---|---|
| Ours, 8 to 80 `InverseTapered` | 0.80 | 0.40 | 0.20 | 0.08 | 0 |
| Roblox's, 5 to 150 `Inverse` | 0.50 | 0.25 | 0.13 | 0.08 | 0.06 |

- **A heavy enemy** starts from `Volume` 1.2, distances 15 and 150, and `STRIDE` 12. The code has one stride and one distance for
  everyone, so make them fields of the walker when the first heavy enemy is built.
- **Walls don't muffle a `Sound`.** That needs an `AudioEmitter` with `AcousticSimulationEnabled` (Roblox). Start with `Sound`.
  Switch only if enemies behind walls sound like they're in the room.
- **Put every step in a `SoundGroup` named `Effects`** in `SoundService`, for the effects volume slider in `ui-design.md`.

### Building it

1. Make a client-only `FootstepSystem` in `Systems/Presentation`. Nothing goes over the network: each client already sees every
   character move.
2. Add `Effects` (a `SoundGroup`, `Volume` 1) under `SoundService` in the place's project file.
3. Put the chosen ids in `STEP_SOUNDS` as `"rbxassetid://<id>"`. Check that every surface name is spelled as in the table.
4. Call `startFootsteps()` once. It covers all players, including you, through respawns and streaming.
5. For each enemy, call `trackSteps(model, humanoid, 0.8)` when it appears on the client, and `stopSteps(walker)` when it's removed.
6. Swap the bob in `followCamera` for the lines below. `getOwnWalker()` returns nil until your character has loaded, and between
   dying and respawning:

```lua
const walker = getOwnWalker()
const bob = if walker then getBob(walker, deltaTime) else Vector3.zero
```

This code passed type and style checks and ran outside Roblox against stand-ins for the engine: 8, 16, and 24 studs a second at
30, 60, 144, and 240 FPS, all within one step of the right count over 10 seconds. It also passed checks for landing,
teleports, respawns, streaming, and cleanup.

| Playtest result | Still unchecked |
|---|---|
| Steps matched distance / 8 within 1: 42 studs gave 5. At sprint speed 14.5 gave 2, 12.7 gave 1, and 25.6 gave 3 | A full 160 stud run |
| Your own `Running.Volume` read 0 after spawning | After a respawn, and for a second player |
| Two of three enemies had created `Step` sounds | Why the third had none. A `Step` sound is made only once an enemy has walked within 80 studs of the camera |
| | How it sounds, whether the bob and the sound line up, 60 FPS and up, and other players' steps |

`getOwnWalker` was added after that and tested in a later playtest: it returned your walker after the first spawn and drove the bob.
It hasn't been checked after a respawn.

```lua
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

-- Fill each list with four sound ids the person has chosen. An empty list uses Stone.
const STEP_SOUNDS: { [string]: { string } } = {
	Stone = {},
	Metal = {},
	Wood = {},
	Tile = {},
	Soft = {},
	Loose = {},
	Water = {},
}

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

type Walker = {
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
	local soundIds = STEP_SOUNDS[surface]
	if not soundIds or #soundIds == 0 then
		soundIds = STEP_SOUNDS.Stone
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
	sound.SoundGroup = SoundService:FindFirstChild("Effects") :: SoundGroup?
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

-- Roblox's script switches this sound on and off but never resets its volume.
local function muteDefaultRunning(child: Instance)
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
		table.insert(walker.Connections, child.ChildAdded:Connect(muteDefaultRunning))
		for _, sound in child:GetChildren() do
			muteDefaultRunning(sound)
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
	for _, soundIds in STEP_SOUNDS do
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
```

The bob, for `followCamera` in `first-person.md`. It has the same size and rate as the one there, but fades in and out instead of
snapping:

```lua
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
```

### How to check it

1. **Rate:** walk 160 studs in a straight line at `WalkSpeed` 16. Expect 20 steps, give or take 1, in 10 seconds.
2. **Stride against the feet:** from a second client, count the other player's foot landings over the same 160 studs. Set `STRIDE`
   to 160 / that count. The bob follows by itself.
3. **Sync:** record the screen and step through the frames. The view model's lowest point and the start of the sound should be at most 2
   frames apart at 60 FPS.
4. **No plastic:** print `Running.Volume` in every player's `HumanoidRootPart` on each client. All should read 0, also after a
   respawn.
5. **Floors:** cross from metal to carpet to a puddle. The first step on each uses the new sound.
6. **Distance:** stand 20, 40, and 60 studs from a walking enemy, with yourself still and then walking. You should be able to point to it
   with your eyes closed at 40.
7. **Silence:** jump, stand still, push into a wall, ride an elevator, and teleport. None should make a step, except the landing.
