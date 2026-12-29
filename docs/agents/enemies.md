# Enemies

How enemies notice, chase, and lose the player. Read it before making or changing an enemy, a guard, or a boss. How a hit lands and
how the enemy's swing is timed are in `combat/building.md`, and damage and knockback are in `combat.md`.

Values marked "tested" worked in our Studio playtest (one player, one PC, 2026-12-29). Two players are untested. Those marked "ours"
are guesses.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `enemies/moving.md` | An enemy walks, patrols, or chases anywhere with pillars, counters, or walls |
| `enemies/spacing.md` | More than one enemy can chase the same player |
| `enemies/states.md` | An enemy patrols, or has more than 3 behaviors |
| `enemies/bosses.md` | Making a boss, or adding a parry, a dodge, or a second phase |

## Starting numbers

The melee enemy from the playtest:

| Thing | Value |
|---|---|
| Walk speed | 9 studs a second. The player walks at 16 |
| Sight | 26 studs |
| Stops to attack at | 6.5 studs |
| Wind-up, then recovery | 0.8, then 0.9 seconds. The hit is checked 0.1 seconds plus the player's ping after the wind-up (`combat/building.md`) |
| Damage | 15 |
| Thinks again every | 0.15 seconds |
| Keeps looking after losing the player | 4 seconds. It was 2 before enemies could walk around obstacles |
| Comes back after dying | 4 seconds, for testing only |

## Rules

1. **The server runs every enemy.** Call `root:SetNetworkOwner(nil)` once it's in `Workspace`, so a nearby player's computer can't take
   over how it moves.
2. **Keep its post farther from the player spawn than its sight.** Ours stood 21 studs away with a sight of 26, and new players lost about
   27 health within seconds. Leave at least 10 studs to spare (ours): sight 26 means 36 or more.
3. **Protect new characters for 3 seconds** with a `ForceField` whose `Visible` is false. Enemies must also skip anyone who has one,
   or they gather around the player and strike when it ends (tested).
   Firing ends it early (`guns.md`).
4. **Look from the eyes, not the feet.** Raycast from `root.Position` + 1.5 studs to the same height on the player, so low cover hides only the legs.
   Set `RespectCanCollide` so invisible triggers don't block the view.
5. **When it loses the player, let it finish walking to the last place it saw them.** After 4 seconds, send it back to its post (tested).
   Without the wait, stepping behind a pillar for a moment resets it.
6. **An enemy that loses health without a target goes to look.** Otherwise a player can shoot it from beyond its sight for free (`enemies/states.md`).

## Finding a player

```lua
const Players = game:GetService("Players")
const CollectionService = game:GetService("CollectionService")

const EYE_OFFSET = Vector3.new(0, 1.5, 0)

local function canSee(from: Vector3, character: Model, target: BasePart): boolean
	const rayParams = RaycastParams.new()
	const ignored: { Instance } = CollectionService:GetTagged("Enemy")
	table.insert(ignored, character)
	rayParams.ExcludeInstances = ignored
	rayParams.RespectCanCollide = true
	rayParams.IgnoreWater = true
	const eyes = from + EYE_OFFSET
	return workspace:Raycast(eyes, target.Position + EYE_OFFSET - eyes, rayParams) == nil
end

-- The closest living player in sight who isn't shielded.
local function findPlayerNear(position: Vector3, sight: number): BasePart?
	local best: BasePart? = nil
	local bestDistance = sight
	for _, player in Players:GetPlayers() do
		const character = player.Character
		const humanoid = character and character:FindFirstChildOfClass("Humanoid")
		const root = humanoid and humanoid.RootPart
		if not character or not humanoid or not root or humanoid.Health <= 0 then
			continue
		end
		if character:FindFirstChildOfClass("ForceField") then
			continue
		end
		const distance = (root.Position - position).Magnitude
		if distance < bestDistance and canSee(position, character, root) then
			best, bestDistance = root, distance
		end
	end
	return best
end
```

The distance is checked before the raycast, so players who are far away cost nothing.

## Check it worked

- Stand still at the spawn for 10 seconds. Health must stay at 100.
- Walk into sight, then behind a wall. The enemy goes to where it last saw you, then returns to its post.
- Crouch or stand behind cover about 3 studs high: your head should still be seen.
- Die near an enemy. It must not attack for the first 3 seconds after you return.
