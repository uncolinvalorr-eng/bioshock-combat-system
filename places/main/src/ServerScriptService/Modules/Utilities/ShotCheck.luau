--!strict

const Players = game:GetService("Players")

const isTeammate = require("./isTeammate")

local function readAim(value: unknown): Vector3?
	if typeof(value) ~= "Vector3" then
		return nil
	end
	const length = value.Magnitude
	-- Written as a range so that NaN fails it too.
	if length > 0.9 and length < 1.1 then
		return value.Unit
	end
	return nil
end

const MAX_ORIGIN_ERROR = 5
const MAX_MISS = 4

-- Returns who was hit, or nil when it's a teammate or the claim doesn't hold up.
-- `walls` lists what stops bullets, such as the map folder and workspace.Terrain.
local function checkHit(
	shooter: Model,
	origin: unknown,
	aim: Vector3,
	hitPart: unknown,
	range: number,
	walls: { Instance }
): Humanoid?
	const head = shooter:FindFirstChild("Head")
	if
		typeof(origin) ~= "Vector3"
		or typeof(hitPart) ~= "Instance"
		or not hitPart:IsA("BasePart")
		or not hitPart:IsDescendantOf(workspace)
		or not head
		or not head:IsA("BasePart")
	then
		return nil
	end

	const character = hitPart:FindFirstAncestorOfClass("Model")
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or character == shooter or humanoid.Health <= 0 then
		return nil
	end

	const player = Players:GetPlayerFromCharacter(shooter)
	if player and character and isTeammate(player.Team, character) then
		return nil
	end

	-- These are written as what must be true, so that NaN fails them.
	const toPart = hitPart.Position - origin
	const along = toPart:Dot(aim)
	const isPlausible = (head.Position - origin).Magnitude <= MAX_ORIGIN_ERROR
		and along >= 0
		and along <= range
		and (toPart - aim * along).Magnitude <= MAX_MISS
	if not isPlausible then
		return nil
	end

	const wallCheck = RaycastParams.new()
	wallCheck.IncludeInstances = walls
	wallCheck.IgnoreWater = true
	-- The first ray stops a shot that claims to start on the far side of a wall.
	if
		workspace:Raycast(head.Position, origin - head.Position, wallCheck)
		or workspace:Raycast(origin, toPart, wallCheck)
	then
		return nil
	end
	return humanoid
end

return {
	readAim = readAim,
	checkHit = checkHit,
}
