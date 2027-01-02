--!strict

const EnemyTypes = require("./EnemyTypes")

const mobs: { [string]: EnemyTypes.MobStats? } = {
	-- Faster than the player's 16, so a pack can't be outrun.
	Imp = {
		Health = 30,
		Xp = 5,
		Speed = 17,
		Damage = 6,
		AttackRange = 5,
		HitRange = 6.5,
		WindUp = 0.55,
		Rest = 0.9,
		Attack = "Swing",
	},
	Spitter = {
		Health = 22,
		Xp = 7,
		Speed = 10,
		Damage = 8,
		AttackRange = 24,
		HitRange = 2.6,
		WindUp = 0.7,
		Rest = 1.8,
		ShotSpeed = 26,
		Attack = "Spit",
	},
	Brute = {
		Health = 120,
		Xp = 20,
		Speed = 9,
		Damage = 18,
		AttackRange = 7,
		HitRange = 10,
		WindUp = 1.1,
		Rest = 1.6,
		ShowsArea = true,
		IsHeavy = true,
		Attack = "Smash",
	},
	Bomber = {
		Health = 18,
		Xp = 6,
		Speed = 20,
		Damage = 16,
		AttackRange = 4.5,
		HitRange = 8,
		WindUp = 0.8,
		Rest = 0,
		ShowsArea = true,
		DiesOnStrike = true,
		Attack = "Fuse",
	},
}

local Module = {}

function Module.get(mobName: string): EnemyTypes.MobStats
	const stats = mobs[mobName]
	if not stats then
		error(`There is no mob named {mobName}`)
	end
	return stats
end

return Module
