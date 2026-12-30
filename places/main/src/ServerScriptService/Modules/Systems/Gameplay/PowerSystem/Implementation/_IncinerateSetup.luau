--!strict

const CollectionService = game:GetService("CollectionService")
const Debris = game:GetService("Debris")
const Players = game:GetService("Players")

const Damage = require("@game/ServerScriptService/Modules/Utilities/Damage")
const GunNetwork =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunNetwork")
const PowerCatalog = require("./PowerCatalog")
const PowerServerService = require("../SystemPackage/PowerServerService")
const PowerTypes = require("../SystemPackage/PowerTypes")
const ShotCheck = require("@game/ServerScriptService/Modules/Utilities/ShotCheck")
const isInWater = require("@game/ServerScriptService/Modules/Utilities/isInWater")
const isTeammate = require("@game/ServerScriptService/Modules/Utilities/isTeammate")

const CAUSE = "INCINERATE"
-- 5 a second for 4 seconds.
const BURN_TIME = 4
const TICK = 0.5
const TICK_DAMAGE = 2.5
-- Clients draw a fire on every part with this tag.
const FIRE_TAG = "SmallFire"
const BODY_SCALE = 0.8
-- Flames start inside the body, so they are drawn in front of it.
const BODY_FRONT = 1.5

const GROUND_TIME = 4
const GROUND_CHECK = 0.25
const GROUND_RADIUS = 3
-- An enemy's root part is about 3 studs above the ground it stands on.
const GROUND_HEIGHT = 5
const GROUND_SCALE = 1
-- Keeps the floor from cutting the bottom off the flames.
const GROUND_FRONT = 0.8
const GROUND_LIFT = 0.4
-- The flattest a surface has to be to hold a fire: about 45 degrees.
const FLOOR_NORMAL = 0.7
-- Longer than a flame lives, so the fire dies down before its part goes.
const EMBER_TIME = 2

local Module = {}

-- The last player to add fire gets the kill.
const burns: { [BasePart]: { EndsAt: number, Caster: Player }? } = {}

local function burnAsync(humanoid: Humanoid, root: BasePart)
	root:SetAttribute("Scale", BODY_SCALE)
	root:SetAttribute("Front", BODY_FRONT)
	root:AddTag(FIRE_TAG)
	local burn = burns[root]
	while burn and os.clock() < burn.EndsAt and root.Parent and not isInWater(root) do
		Damage.deal(humanoid, TICK_DAMAGE, burn.Caster, CAUSE)
		task.wait(TICK)
		burn = burns[root]
	end
	burns[root] = nil
	root:RemoveTag(FIRE_TAG)
end

-- Sets someone on fire. More fire makes it last longer, never burn faster.
local function ignite(caster: Player, humanoid: Humanoid, root: BasePart)
	const isShielded = root.Parent and root.Parent:FindFirstChildOfClass("ForceField")
	if isShielded or isInWater(root) then
		return
	end
	const isBurning = burns[root] ~= nil
	burns[root] = { EndsAt = os.clock() + BURN_TIME, Caster = caster }
	if not isBurning then
		task.spawn(burnAsync, humanoid, root)
	end
end

-- Everyone a fire on the floor can light: the other team, and computer enemies.
local function getTargets(caster: Player, team: Team?): { Instance }
	const targets: { Instance } = CollectionService:GetTagged("Enemy")
	for _, player in Players:GetPlayers() do
		const character = player.Character
		if character and player ~= caster and not isTeammate(team, character) then
			table.insert(targets, character)
		end
	end
	return targets
end

-- Leaves a fire on the floor that lights every enemy who walks into it.
local function burnGroundAsync(caster: Player, point: Vector3)
	const fire = Instance.new("Part")
	fire.Name = "GroundFire"
	fire.Anchored = true
	fire.CanCollide = false
	fire.CanQuery = false
	fire.CanTouch = false
	fire.Transparency = 1
	fire.Size = Vector3.one
	fire.Position = point + Vector3.yAxis * GROUND_LIFT
	fire:SetAttribute("Scale", GROUND_SCALE)
	fire:SetAttribute("Front", GROUND_FRONT)
	fire:AddTag(FIRE_TAG)
	fire.Parent = workspace

	const team = caster.Team
	const endsAt = os.clock() + GROUND_TIME
	while os.clock() < endsAt do
		for _, enemy in getTargets(caster, team) do
			const humanoid = enemy:FindFirstChildOfClass("Humanoid")
			const root = humanoid and humanoid.RootPart
			if humanoid and root and humanoid.Health > 0 then
				const offset = root.Position - point
				const across = Vector2.new(offset.X, offset.Z).Magnitude
				if across < GROUND_RADIUS and math.abs(offset.Y) < GROUND_HEIGHT then
					ignite(caster, humanoid, root)
				end
			end
		end
		task.wait(GROUND_CHECK)
	end
	fire:RemoveTag(FIRE_TAG)
	Debris:AddItem(fire, EMBER_TIME)
end

local function cast(
	player: Player,
	character: Model,
	aim: Vector3,
	claim: PowerTypes.Claim
): PowerTypes.Shown
	const range = PowerCatalog.Incinerate.Range
	const walls = { workspace.Map, workspace.Terrain }
	const target = ShotCheck.checkHit(character, claim.Origin, aim, claim.HitPart, range, walls)
	const targetRoot = target and target.RootPart
	if target and targetRoot then
		ignite(player, target, targetRoot)
		GunNetwork.HitConfirmed:FireClient(player, false)
		return { To = targetRoot.Position, Spread = {} }
	end

	-- Nobody was hit, so the server finds where the fire lands by itself.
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
	if result.Normal.Y > FLOOR_NORMAL and result.Material ~= Enum.Material.Water then
		task.spawn(burnGroundAsync, player, result.Position)
	end
	return { To = result.Position, Spread = {} }
end

function Module:Init()
	PowerServerService:RegisterPower("Incinerate", PowerCatalog.Incinerate, cast)
end

return Module
