--!strict

export type EnemyStats = {
	WalkSpeed: number,
	-- Studs at which it notices a player.
	Sight: number,
	-- Studs from the player where it stops to attack.
	AttackReach: number,
	HitBox: Vector3,
	-- Seconds.
	Windup: number,
	Recovery: number,
	Damage: number,
	RespawnTime: number,
	Skin: Color3,
	Shirt: Color3,
	Trousers: Color3,
}

return {}
