--!strict

const EnemyServerService = require("../SystemPackage/EnemyServerService")

local Module = {}

function Module:Start()
	EnemyServerService:RegisterSpawnTag("EnemySpawn", {
		WalkSpeed = 9,
		Sight = 26,
		-- Far enough back that the raised arm stays in the player's view.
		AttackReach = 6.5,
		HitBox = Vector3.new(4, 5, 8),
		-- Long enough to see the arm, react in 0.4 seconds, and dash away.
		Windup = 0.8,
		Recovery = 0.9,
		Damage = 15,
		RespawnTime = 4,
		Skin = Color3.fromRGB(112, 116, 98),
		Shirt = Color3.fromRGB(58, 48, 44),
		Trousers = Color3.fromRGB(38, 40, 46),
	})
end

return Module
