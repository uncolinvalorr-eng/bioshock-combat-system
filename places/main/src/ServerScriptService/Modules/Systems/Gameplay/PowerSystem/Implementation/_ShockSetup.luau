--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Damage = require("@game/ServerScriptService/Modules/Utilities/Damage")
const EnemyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyServerService"
)
const GunNetwork =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunNetwork")
const PowerCatalog = require("./PowerCatalog")
const PowerServerService = require("../SystemPackage/PowerServerService")
const PowerTypes = require("../SystemPackage/PowerTypes")
const ShotCheck = require("@game/ServerScriptService/Modules/Utilities/ShotCheck")
const Stun = require("@game/ServerScriptService/Modules/Utilities/Stun")
const isInWater = require("@game/ServerScriptService/Modules/Utilities/isInWater")
const isTeammate = require("@game/ServerScriptService/Modules/Utilities/isTeammate")

const CAUSE = "SHOCK"
const DAMAGE = 10
const STUN_TIME = 2
-- Players lose control only briefly: long enough to be hit with the wrench once.
const PLAYER_STUN_TIME = 0.8
-- Everyone standing in the same water this close is hit too, the caster included
-- and their teammates not.
const WATER_REACH = 20
const WATER_DAMAGE = 20
const CASTER_WATER_DAMAGE = 10

local Module = {}

-- Hurts someone and stuns them. Casters are never stunned by their own shock.
local function shock(caster: Player, humanoid: Humanoid, damage: number)
	const model = humanoid.Parent :: Model
	if not Damage.deal(humanoid, damage, caster, CAUSE) or model == caster.Character then
		return
	end
	if Players:GetPlayerFromCharacter(model) then
		Stun.apply(model, PLAYER_STUN_TIME)
	else
		EnemyServerService:Stun(model, STUN_TIME)
	end
end

-- Hurts everyone in the water near a point. Returns where they are.
local function shockWater(player: Player, point: Vector3, already: Humanoid?): { Vector3 }
	const reached: { Vector3 } = {}
	const models: { Instance } = CollectionService:GetTagged("Enemy")
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(models, other.Character)
		end
	end
	for _, model in models do
		const isCaster = model == player.Character
		const humanoid = model:FindFirstChildOfClass("Humanoid")
		const root = humanoid and humanoid.RootPart
		if
			not humanoid
			or not root
			or humanoid == already
			or (not isCaster and isTeammate(player.Team, model))
			or humanoid.Health <= 0
			or (root.Position - point).Magnitude > WATER_REACH
			or not isInWater(root)
		then
			continue
		end
		const damage = if isCaster then CASTER_WATER_DAMAGE else WATER_DAMAGE
		shock(player, humanoid, damage)
		table.insert(reached, root.Position)
	end
	return reached
end

local function cast(
	player: Player,
	character: Model,
	aim: Vector3,
	claim: PowerTypes.Claim
): PowerTypes.Shown
	const range = PowerCatalog.Shock.Range
	const walls = { workspace.Map, workspace.Terrain }
	const target = ShotCheck.checkHit(character, claim.Origin, aim, claim.HitPart, range, walls)
	const targetRoot = target and target.RootPart
	if target and targetRoot then
		const isWet = isInWater(targetRoot)
		shock(player, target, if isWet then WATER_DAMAGE else DAMAGE)
		GunNetwork.HitConfirmed:FireClient(player, false)
		return {
			To = targetRoot.Position,
			Spread = if isWet then shockWater(player, targetRoot.Position, target) else {},
		}
	end

	-- Nobody was hit, so the server finds where the bolt lands by itself. Unlike
	-- a bullet, it stops at water.
	const head = character:FindFirstChild("Head")
	const from = if head and head:IsA("BasePart")
		then head.Position
		else character:GetPivot().Position
	const rayParams = RaycastParams.new()
	rayParams.IncludeInstances = walls
	rayParams.IgnoreWater = false
	const result = workspace:Raycast(from, aim * range, rayParams)
	if not result then
		return { To = from + aim * range, Spread = {} }
	end
	const isWater = result.Material == Enum.Material.Water
	const reached = if isWater then shockWater(player, result.Position, nil) else {}
	if #reached > 0 then
		GunNetwork.HitConfirmed:FireClient(player, false)
	end
	return { To = result.Position, Spread = reached }
end

function Module:Init()
	PowerServerService:RegisterPower("Shock", PowerCatalog.Shock, cast)
end

return Module
