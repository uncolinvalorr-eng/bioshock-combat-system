--!strict
-- Flies grenades on the server and decides who an explosion hurts.

const GrenadeArc = require("../GrenadeArc")
const GunNetwork = require("../GunNetwork")
const GunTypes = require("../GunTypes")
const Damage = require("@game/ServerScriptService/Modules/Utilities/Damage")
const isTeammate = require("@game/ServerScriptService/Modules/Utilities/isTeammate")

const MAX_ORIGIN_ERROR = 5
-- What's left of the damage at the edge of the blast.
const EDGE_SHARE = 0.25

type Grenade = {
	Id: number,
	Owner: Player,
	Team: Team?,
	Stats: GunTypes.GunStats,
	From: Vector3,
	Velocity: Vector3,
	Position: Vector3,
	StartedAt: number,
	Params: RaycastParams,
}

const grenades: { Grenade } = {}
local lastId = 0

local function explode(grenade: Grenade, position: Vector3, walls: { Instance })
	GunNetwork.Grenade:FireAllClients("Exploded", grenade.Id, position)

	const wallCheck = RaycastParams.new()
	wallCheck.IncludeInstances = walls
	wallCheck.IgnoreWater = true
	const radius = grenade.Stats.BlastRadius
	const hurt: { [Humanoid]: boolean } = {}
	for _, part in workspace:GetPartBoundsInRadius(position, radius) do
		const model = part:FindFirstAncestorOfClass("Model")
		const humanoid = model and model:FindFirstChildOfClass("Humanoid")
		const root = humanoid and humanoid.RootPart
		if
			not humanoid
			or not root
			or hurt[humanoid]
			or humanoid.Health <= 0
			or model == grenade.Owner.Character
			or isTeammate(grenade.Team, model :: Model)
			or workspace:Raycast(position, root.Position - position, wallCheck)
		then
			continue
		end
		hurt[humanoid] = true
		const near = 1 - math.clamp((root.Position - position).Magnitude / radius, 0, 1)
		const damage = grenade.Stats.Damage * math.max(EDGE_SHARE, near)
		Damage.deal(humanoid, damage, grenade.Owner, grenade.Stats.Name)
	end
	if next(hurt) and grenade.Owner.Parent then
		GunNetwork.HitConfirmed:FireClient(grenade.Owner, false)
	end
end

local Module = {}

-- Returns false when the grenade can't start where the player says it does.
function Module.launch(
	owner: Player,
	character: Model,
	origin: unknown,
	aim: Vector3,
	stats: GunTypes.GunStats,
	walls: { Instance }
): boolean
	const head = character:FindFirstChild("Head")
	if typeof(origin) ~= "Vector3" or not head or not head:IsA("BasePart") then
		return false
	end
	const wallCheck = RaycastParams.new()
	wallCheck.IncludeInstances = walls
	-- Written as what must be true, so that NaN fails it.
	const isNear = (origin - head.Position).Magnitude <= MAX_ORIGIN_ERROR
	if not isNear or workspace:Raycast(head.Position, origin - head.Position, wallCheck) then
		return false
	end

	const params = RaycastParams.new()
	params.ExcludeInstances = { character }
	params.IgnoreWater = true
	lastId += 1
	const velocity = GrenadeArc.getVelocity(aim)
	table.insert(grenades, {
		Id = lastId,
		Owner = owner,
		Team = owner.Team,
		Stats = stats,
		From = origin,
		Velocity = velocity,
		Position = origin,
		StartedAt = os.clock(),
		Params = params,
	})
	GunNetwork.Grenade:FireAllClients("Launched", lastId, origin, velocity, owner)
	return true
end

function Module.step(walls: { Instance })
	const now = os.clock()
	for index = #grenades, 1, -1 do
		const grenade = grenades[index]
		const elapsed = now - grenade.StartedAt
		const position = GrenadeArc.getPosition(grenade.From, grenade.Velocity, elapsed)
		const move = position - grenade.Position
		const result = workspace:Raycast(grenade.Position, move, grenade.Params)
		if result or elapsed >= GrenadeArc.Fuse then
			table.remove(grenades, index)
			explode(
				grenade,
				if result then result.Position + result.Normal * 0.3 else position,
				walls
			)
		else
			grenade.Position = position
		end
	end
end

return Module
