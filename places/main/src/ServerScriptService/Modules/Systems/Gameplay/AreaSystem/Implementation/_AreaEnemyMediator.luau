--!strict

const AreaServerService = require("../SystemPackage/AreaServerService")
const EnemyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyServerService"
)

const BOSS = "Bear"
-- Taken in turn, so every area has all of them.
const PACKS = {
	{ "Imp", "Imp", "Imp", "Imp", "Spitter" },
	{ "Imp", "Imp", "Imp", "Bomber", "Bomber" },
	{ "Brute", "Imp", "Imp", "Spitter" },
}
const PACK_RADIUS = 5
-- Extra packs around the boss, on top of the ones spread over the area.
const GUARD_PACKS = 2
const GUARD_DISTANCE = 20
const EXIT_OFFSET = Vector3.new(0, 0, 14)

type Area = AreaServerService.Area

local function spawnPack(player: Player, order: number, center: Vector3, parent: Instance)
	const pack = PACKS[(order - 1) % #PACKS + 1]
	for index, mobName in pack do
		const angle = index / #pack * 2 * math.pi
		const offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * PACK_RADIUS
		EnemyServerService:SpawnMob(player, mobName, center + offset, parent)
	end
end

local function populate(player: Player, area: Area)
	for order, center in area.Packs do
		spawnPack(player, order, center, area.Folder)
	end
	-- Between the boss and the middle of the area, so they never stand in a wall.
	const inward = CFrame.lookAt(area.BossPosition, area.Origin)
	for index = 1, GUARD_PACKS do
		const angle = math.rad(70 * (index - (GUARD_PACKS + 1) / 2))
		const center = (inward * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -GUARD_DISTANCE)).Position
		spawnPack(player, index, center, area.Folder)
	end
	EnemyServerService:SpawnBoss(player, BOSS, area.BossPosition, area.Folder)
end

local Module = {}

function Module:Init()
	AreaServerService:OnEntered(populate)
	AreaServerService:OnLeft(function(player: Player)
		EnemyServerService:Clear(player)
	end)
	EnemyServerService:OnDefeated(function(player, enemy)
		if enemy.Boss then
			AreaServerService:OpenExit(player, enemy.Root.Position + EXIT_OFFSET)
		end
	end)
end

return Module
