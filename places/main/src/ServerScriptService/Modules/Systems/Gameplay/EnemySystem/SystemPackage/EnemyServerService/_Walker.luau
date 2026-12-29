--!strict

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

return {
	newWalker = newWalker,
	isWayClear = isWayClear,
	walkAsync = walkAsync,
}
