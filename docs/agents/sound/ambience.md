# Ambience

Part of `sound.md`. Read that first for what applies to every part.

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

This code passed type and style checks, and ran outside Roblox against stand-ins for the engine.

| Playtest result (stand-in sounds, 2026-12-29) | Still unchecked |
|---|---|
| Entering a zone, every 0.5 seconds: Halls 0.25, 0.23, 0.17, 0.08, 0 and Flooded 0, 0.11, 0.22, 0.28, 0.3. The old bed's `Playing` was false at 2 seconds | How any of it sounds |
| `AmbientReverb` switched to `SewerPipe` and back | Which presets fit the rooms |
| Five crossings in 5 seconds left only Halls playing | |
| One `playOneShot()` made one sound, 43.9 studs away | How many come in 5 minutes |
| `setAmbienceQuiet` took the group to 0.5, then back to 1 over about 3 seconds | One-shots stopping while quiet |

That test turned quiet on at a shot fired or a hit taken, and off 5 seconds after the last one.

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
