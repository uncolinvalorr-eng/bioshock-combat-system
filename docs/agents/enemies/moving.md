# Moving around obstacles

Part of `enemies.md`. Read that first for what applies to every part.

How an enemy walks around pillars and counters. Read it before changing how an enemy walks, patrols, or chases. How several enemies
spread out around one player is in `enemies/spacing.md`.

Sources: RKGAM3ZS's "How To Make Simple Pathfinding & Chase NPCs in Roblox Studio" (August 2026) and Roblox's
[pathfinding page](https://create.roblox.com/docs/characters/pathfinding). The video finds paths only while patrolling: its chase is a straight
`MoveTo`, like ours was, and it has one enemy, so it says nothing about spacing. The chase below is ours, copied from the
playable test, where it works (Studio, one player and 4 enemies, 2026-12-29). Two players and moving players are untested.

## How Roblox finds a path

1. `PathfindingService:CreatePath({...})` makes a `Path` for one body size. Make it once for each enemy and reuse it. The video makes one for every walk.
2. `path:ComputeAsync(from, to)` works it out. It waits, and it can error, so wrap it in `pcall`.
3. If `path.Status` is `Enum.PathStatus.Success`, `path:GetWaypoints()` returns the points to walk through, in order.
4. Walk to each point. When its `Action` is `Enum.PathWaypointAction.Jump`, set `humanoid.Jump = true`.

| Setting | Roblox's default | Ours |
|---|---|---|
| `AgentRadius` | 2 | 2 |
| `AgentHeight` | 5 | 6. An R15 avatar with a hat is taller than 5 |
| `AgentCanJump` | true | false for slow enemies, so they walk around a counter |
| `AgentCanClimb` (trusses) | false | false |
| `WaypointSpacing` | 4 | 4 |
| `Costs` | none | `{ Water = 20 }`, the value in Roblox's sample |

- Limits (Roblox docs): 3,000 studs in a straight line, and 20,000 nodes, which a big maze can use up sooner.
- `MoveTo` gives up after 8 seconds, and counts as arrived within about 1 stud (Roblox docs). Calling it again restarts the 8 seconds.
- To keep enemies out of an area, put an anchored part with `CanCollide` off around it, add a `PathfindingModifier` with a `Label`, and give
  that label a cost of `math.huge`.
- A door they should path through: the same kind of part, with the modifier's `PassThrough` on.

## Problems in the video's version

- `MoveToFinished:Wait()` at every point holds the enemy up: it can't react until it arrives. Check on each tick instead, as below.
- The chase catches on walls whenever the player is visible past a corner.
- It deals its 100 damage every 0.1 seconds within 7 studs, with no wind-up. Keep our wind-up.
- It picks the closest player first and checks sight after, so a player behind a wall hides one in plain view.
  `findPlayerNear` in `enemies.md` checks sight for each player.

## Walking to a moving target

- **Clear way ahead: walk straight.** It costs one `Blockcast` and one ray down every 3 studs, to notice a hole in the floor.
- **Something in the way: follow a path.** Find a new one when the goal has moved 4 studs, or after 1 second (ours).
- **No path:** stand still and try again after 1 second. Don't walk straight, or it pushes against the wall.
- Seeing the player isn't enough to walk straight: eyes see over a counter that legs can't cross.

```lua
const CollectionService = game:GetService("CollectionService")
const PathfindingService = game:GetService("PathfindingService")

const ENEMY_TAG = "Enemy"
-- Wide enough for the shoulders. The bottom is 1 stud above the floor, so small
-- steps don't count.
const BODY = Vector3.new(3, 4, 1)
const FLAT = Vector3.new(1, 0, 1)
const REACHED = 2
const GOAL_MOVED = 4
const REFRESH = 1
const FLOOR_CHECK_SPACING = 3
-- From the middle of the body: 3 studs to the feet, and 1.5 for a small step.
const DEEPEST_FLOOR = 4.5

export type Walker = {
	Humanoid: Humanoid,
	Root: BasePart,
	Path: Path,
	Points: { PathWaypoint },
	Next: number,
	Goal: Vector3?,
	FoundAt: number,
}

local function newWalker(humanoid: Humanoid, root: BasePart): Walker
	return {
		Humanoid = humanoid,
		Root = root,
		Path = PathfindingService:CreatePath({
			AgentRadius = 2,
			AgentHeight = 6,
			AgentCanJump = false,
			Costs = { Water = 20 },
		}),
		Points = {},
		Next = 1,
		Goal = nil,
		FoundAt = 0,
	}
end

--[[
	Whether a body can walk in a straight line, with nothing in the way and no
	hole in the floor.
]]
local function isWayClear(from: Vector3, goal: Vector3, targetCharacter: Model?): boolean
	const offset = (goal - from) * FLAT
	if offset.Magnitude < 0.1 then
		return true
	end
	const rayParams = RaycastParams.new()
	const ignored: { Instance } = CollectionService:GetTagged(ENEMY_TAG)
	if targetCharacter then
		table.insert(ignored, targetCharacter)
	end
	rayParams.ExcludeInstances = ignored
	rayParams.RespectCanCollide = true
	rayParams.IgnoreWater = true
	if workspace:Blockcast(CFrame.lookAlong(from, offset), BODY, offset, rayParams) then
		return false
	end
	for distance = FLOOR_CHECK_SPACING, offset.Magnitude, FLOOR_CHECK_SPACING do
		const point = from + offset.Unit * distance
		if not workspace:Raycast(point, Vector3.yAxis * -DEEPEST_FLOOR, rayParams) then
			return false
		end
	end
	return true
end

-- Skips the points already reached. Returns nil at the end of the path.
local function nextPoint(walker: Walker): PathWaypoint?
	while walker.Next <= #walker.Points do
		const point = walker.Points[walker.Next]
		if ((point.Position - walker.Root.Position) * FLAT).Magnitude > REACHED then
			return point
		end
		walker.Next += 1
	end
	return nil
end

--[[
	Walks toward a goal and around what is in the way. Call it on every tick. It
	waits only while finding a path.
]]
local function walkAsync(walker: Walker, goal: Vector3, targetCharacter: Model?)
	if isWayClear(walker.Root.Position, goal, targetCharacter) then
		walker.Goal = nil
		walker.Humanoid:MoveTo(goal)
		return
	end
	const now = os.clock()
	const oldGoal = walker.Goal
	if not oldGoal or (goal - oldGoal).Magnitude > GOAL_MOVED or now - walker.FoundAt > REFRESH then
		-- It errors when Roblox can't work the path out at all.
		const isFound = pcall(function()
			walker.Path:ComputeAsync(walker.Root.Position, goal)
		end)
		const hasPath = isFound and walker.Path.Status == Enum.PathStatus.Success
		walker.Points = if hasPath then walker.Path:GetWaypoints() else {}
		walker.Next = 1
		walker.Goal = goal
		walker.FoundAt = now
	end
	const point = nextPoint(walker)
	walker.Humanoid:MoveTo(if point then point.Position else walker.Root.Position)
end
```

- `ComputeAsync` waits, so the enemy may have died or lost the player by the time it returns. Check again before attacking.
- `Blockcast` misses anything it already touches at the start.
- Use `walkAsync` for patrols, the last place it saw a player, and the way back to its post too.

## Water and pits (playtest, 2026-12-29)

- **Turn swimming off:** `humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)`. Enemies that swam floated in the pool with no
  speed and never climbed out. With it off they wade, and walk out.
- **A path treats the water's surface as floor.** It left the pool over a straight side 5 studs high, which nobody can climb.
- **Every place an enemy can fall into needs a way out it can walk.** Make steps the full width of the pit. A `PathfindingModifier` with a cost of `math.huge`
  did move the path to narrow steps, but enemies fell off their open edge and got stuck.

## Check it worked

- Follow the player across the pool: the first of 4 enemies arrived after 2.5 seconds. Then leave: all 4 were back at their posts within 26 seconds,
  through the pool (playtest).
- Turn on **Navigation mesh** in Studio's Visualization Options. The floor should be colored around each pillar and through each doorway.
- Stand behind a pillar, then behind the counter. The enemy walks around within 2 seconds, and never pushes against either for more than 1.
