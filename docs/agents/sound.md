# Sound

How this game's sounds are made, timed, and heard at a distance. Read it before adding a footstep or any other sound to a
character, changing Roblox's default character sounds, or adding background ambience, echo, or reverb. Swing, hit, and gun sounds are timed in `combat.md` and `guns.md`.

Where the values come from, used as labels below:

| Label | Meaning |
|---|---|
| video | Read off the screen. Under Footsteps: DevMelon's "How to Make FOOTSTEP SOUNDS in Roblox Studio!" (June 2025). Under Ambience: Omogonix's "How I Make Ambiance Sounds For My Horror Games" (August 2024) |
| Roblox | Roblox's documentation, or its `RbxCharacterSounds` script and sound file as installed with Studio on 2026-12-29 |
| playtest | Our own test in Studio on 2026-12-29: one player, one PC, about 20 FPS, stand-in sounds. Nobody listened to it |
| calculated | Worked out from the values beside it |
| ours, untested | Our starting guess. Nobody has heard it in the game yet |

**Never pick the audio yourself.** The person chooses every recording. Until then the lists in the code stay empty and nothing
plays. Skip uploads named after another game: the video's search showed several, and their uploader may not own them.

## What Roblox already plays

`RbxCharacterSounds` runs on every client and puts nine sounds in the `HumanoidRootPart` of **every player's** character. All
of this is from its code:

| Thing | Value (Roblox) |
|---|---|
| Names | `Climbing`, `Died`, `FreeFalling`, `GettingUp`, `Jumping`, `Landing`, `Running`, `Splash`, `Swimming` |
| All of them | `Volume` 0.65, `RollOffMinDistance` 5, `RollOffMaxDistance` 150, `RollOffMode` Inverse |
| `Running` | One looped plastic recording at `PlaybackSpeed` 1.85, on while the speed and `MoveDirection` are both above 0.5 |
| `Landing` | Only above 75 studs a second, which is a 14.3 stud fall (calculated with `Gravity` 196.2) |

What that means here:

- **The step rate never changes.** The recording holds 4 steps in 2.48 seconds (measured from the file), so it always plays about 3 steps
  a second, walking or sprinting.
- **The floor never matters.** It plays the plastic recording on carpet, metal, and water.
- **Enemies are silent.** The script covers only `Players`, so an NPC has no step, jump, or landing sound until we add one.
- **With `SoundService.CharacterSoundsUseNewApi` on `Enabled`**, the nine are `AudioPlayer`s, which use `AssetId` in place of
  `SoundId`. Code that changes `Running.SoundId` breaks. Ours handles both kinds.

**Silence only `Running`, and keep the other eight (ours).** Set its `Volume` to 0 once. The script switches `Playing` on and off
but never sets that volume again. Do it on each client for every player's character, because each client makes its own copies.
Don't replace the whole script with your own `RbxCharacterSounds`: you'd have to rebuild jumping, falling, swimming, and dying.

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
  second at 16 studs a second, the rate of the view model bob in `first-person.md`, which was playtested.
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

`getOwnWalker` was added after that playtest. It passed the same checks outside Roblox, but hasn't run in Studio.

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

## Ambience

The quiet background of a place: room noise, wind, far-off metal. The video makes one long loop from a cheap microphone and
Audacity, and stops at the exported file. Everything about playing it in the game is ours.

### What the video does in Audacity

All values are read from the video unless marked. The project is 48000 Hz stereo.

| Step | Setting | Result |
|---|---|---|
| 1. Record 30 to 60 seconds | Mostly near silence, plus a soft blow, 4 taps on the desk, growls, and slow words | 1:16.7 this time |
| 2. `Ctrl+A`, then Effect > Amplify | Amount not shown | |
| 3. Effect > Change Speed | `Speed Multiplier` 0.450. It usually picks 0.5 or lower, sometimes 0.35 | 2:50.5 |
| 4. Change Speed again | 0.81 (calculated from the two lengths) | 3:30.5 |
| 5. Effect > Change Pitch | Optional. Tried to about -60%, then cancelled | No change |
| 6. Effect > Reverb, applied twice | See the next table | Taps become distant metal, breath becomes wind |
| 7. Make it loop | See the steps below | About 3:27 |
| 8. Export | MP3 | |

Together the two speed changes play the recording at 0.36 of its speed, 17 semitones lower (calculated).

| Reverb setting | Value (video) |
|---|---|
| Room Size | 100% |
| Pre-delay | 100 ms |
| Reverberance | 100% |
| Damping | 50% |
| Tone Low, Tone High | 100%, 100% |
| Wet Gain, Dry Gain | -1 dB, -1 dB |
| Stereo Width | 100% |
| Wet Only | Off |

**Making the ends meet:**

1. Cut the first 5 to 10 seconds. The video cuts 5.8.
2. Paste that piece at the very end.
3. Select from the middle of the pasted piece back over the join, about 7 seconds in all (3:20.6 to 3:27.5).
4. Effect > Crossfade Clips. The end of the file now runs straight into its start, because they were neighbors in the recording.

### What to do differently (ours)

| The video | Problem in a game | Ours |
|---|---|---|
| One file holds the hum, the taps, and the growls | The same growl returns every 3.5 minutes at the same moment | A **bed** with only steady noise, plus separate **one-shots** at random times and places |
| Taps are made to sound like footsteps | Players listen for enemy steps, so a fake one misleads them | No one-shot may sound like a step, a swing, or a gun |
| Reverb is baked into everything | `SoundService.AmbientReverb` is added on top, so echoes double | Bake reverb into the bed only. Export one-shots dry |
| Exports MP3 | MP3 can add a short silence at the ends, heard as a gap in a loop | Export beds as `.ogg` |
| The same sound everywhere | Rooms feel alike | One bed per kind of room, crossfaded as the player moves |

### Files to ask the person for

The person records or chooses these. Never pick them yourself.

| Thing | Bed | One-shot |
|---|---|---|
| Count to start with | 1 per kind of room, so 2: Halls and Flooded | 4 per kind of room |
| Holds | Room noise, wind, a low hum, steady dripping | One creak, distant clang, pipe knock, or groan |
| Length | 90 to 210 seconds. Record 33 to 77 for a 0.36 speed (calculated) | 1 to 6 seconds |
| Channels | Stereo | Mono, since it plays from a point |
| Loudest point, set as Amplify's `New Peak Amplitude` | -6 dB | -3 dB |
| Reverb | The table above, once. Apply it a second time only if it still sounds like a desk | None |

These numbers are ours, untested. Roblox takes files under 7 minutes and 20 MB, up to 48 kHz (Roblox). Audio starts private,
so give all three experiences permission to use it, as with footsteps.

### Values in the game

All ours, untested:

| Setting | Value |
|---|---|
| Bed `Volume` | 0.25 in Halls, 0.3 in Flooded. Your own steps are 0.35 |
| Bed placement | In `SoundService`, so it plays at the same level everywhere (Roblox) |
| Crossfade between rooms | 2 seconds |
| One-shot wait | Random, 20 to 60 seconds |
| One-shot `Volume` | 0.4, with `PlaybackSpeed` 0.9 to 1.1 |
| One-shot place | 25 to 50 studs away in a random direction, 0 to 8 studs above the camera |
| One-shot `RollOffMinDistance`, `RollOffMaxDistance` | 20, 120, `InverseTapered` |
| During combat | `Ambience` group at 0.5 of its volume within 0.5 seconds, back over 3 seconds, and no new one-shots |
| `AmbientReverb` | `StoneCorridor` in Halls, `SewerPipe` in Flooded. For under water, add an ambience with `UnderWater` and a zone filling the water |

- **`AmbientReverb` changes every `Sound` in the game** (Roblox), footsteps and guns included. It has presets only, so to turn it down
  choose a smaller space: `Hallway`, then `Room`, then `NoReverb`.
- **The crossfade uses a sine curve each way**, so the two beds add up to a steady loudness (calculated). A straight fade dips by
  3 dB in the middle.
- **Silence is a tool.** For a scare, call `setAmbienceQuiet(true)` 3 to 5 seconds before it (ours, untested).

### Building it

1. Under `SoundService` in the place's project file, add `Effects` (`SoundGroup`, `Volume` 1) if footsteps haven't, and inside it `Ambience`
   (`SoundGroup`, `Volume` 1). A nested group is multiplied by its parent, so the effects slider covers both.
2. Make a client-only `AmbienceSystem` in `Systems/Presentation`. Nothing goes over the network.
3. Cover each room that isn't Halls with an invisible, anchored `Part`. Turn off `CanCollide`, `CanQuery`, and `CanTouch`, add the
   tag `AmbienceZone`, and set a string attribute `Ambience` to a name from `AMBIENCES`. Where zones overlap, the smallest wins.
4. Put the person's ids in `AMBIENCES`. An empty id plays nothing.
5. Call `startAmbience()` once, and `setAmbienceQuiet(true)` or `(false)` when combat starts and ends.
6. For a machine or a leak, put a looped `Sound` in its part instead: `Volume` 0.5, distances 6 and 40, `InverseTapered` (ours,
   untested).

This code passed type and style checks, and ran outside Roblox against stand-ins for the engine. It hasn't run in Studio.

```lua
const CollectionService = game:GetService("CollectionService")
const SoundService = game:GetService("SoundService")
const TweenService = game:GetService("TweenService")

const ZONE_TAG = "AmbienceZone"
const DEFAULT_AMBIENCE = "Halls"
const CHECK_INTERVAL = 0.25
const CROSSFADE_TIME = 2
const QUIET_VOLUME = 0.5
const MIN_WAIT, MAX_WAIT = 20, 60
const MIN_DISTANCE, MAX_DISTANCE = 25, 50

type Ambience = {
	BedId: string,
	Volume: number,
	Reverb: Enum.ReverbType,
	OneShotIds: { string },
}

-- Fill in ids the person has chosen, as "rbxassetid://<id>".
const AMBIENCES: { [string]: Ambience } = {
	Halls = {
		BedId = "",
		Volume = 0.25,
		Reverb = Enum.ReverbType.StoneCorridor,
		OneShotIds = {},
	},
	Flooded = {
		BedId = "",
		Volume = 0.3,
		Reverb = Enum.ReverbType.SewerPipe,
		OneShotIds = {},
	},
}

const beds: { [string]: Sound } = {}
local currentName: string? = nil
local isQuiet = false

local function getGroup(): SoundGroup?
	return SoundService:FindFirstChild("Ambience", true) :: SoundGroup?
end

-- The smallest zone around the position wins, so a closet can sit inside a hall.
local function getAmbienceName(position: Vector3): string
	local bestName = DEFAULT_AMBIENCE
	local bestVolume = math.huge
	for _, zone in CollectionService:GetTagged(ZONE_TAG) do
		if not zone:IsA("BasePart") or not zone:IsDescendantOf(workspace) then
			continue
		end
		const name = zone:GetAttribute("Ambience")
		if type(name) ~= "string" or not AMBIENCES[name] then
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
		fadeBed(newBed, AMBIENCES[name].Volume)
	end
	SoundService.AmbientReverb = AMBIENCES[name].Reverb
end

local function setAmbienceQuiet(shouldBeQuiet: boolean)
	const group = getGroup()
	if shouldBeQuiet == isQuiet or not group then
		return
	end
	isQuiet = shouldBeQuiet
	const info = TweenInfo.new(if isQuiet then 0.5 else 3)
	TweenService:Create(group, info, { Volume = if isQuiet then QUIET_VOLUME else 1 }):Play()
end

local function playOneShot()
	const soundIds = if currentName then AMBIENCES[currentName].OneShotIds else {}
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
	for name, ambience in AMBIENCES do
		if ambience.BedId == "" then
			continue
		end
		const bed = Instance.new("Sound")
		bed.Name = `{name}Bed`
		bed.SoundId = ambience.BedId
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
```

### How to check it

1. **Loop:** in Audacity, put two copies of the bed end to end and play across the join 5 times. No click, gap, or jump in
   loudness. Then set the bed's `TimePosition` to 5 seconds before `TimeLength` in a playtest and listen again.
2. **Crossfade:** print both beds' `Volume` every 0.5 seconds while crossing a doorway. After 2 seconds the old one reads 0 with `Playing`
   false, and the new one reads its table value.
3. **Turning back:** step in and out of a zone 5 times in 5 seconds. One bed is left playing.
4. **Repeats:** stand still for 5 minutes. Expect 5 to 15 one-shots (calculated), and none that you'd take for an enemy.
5. **Enemies still win:** with the bed playing, stand 40 studs from a walking enemy with your eyes closed. You should still be able to point to
   it. If not, lower the bed by 0.05 at a time.
6. **Echo:** fire a gun and walk in each kind of room. If the steps blur together, choose a smaller reverb preset.
