--!strict

export type MobStats = {
	Health: number,
	Xp: number,
	Speed: number,
	Damage: number,
	-- Starts an attack from this far away, in studs.
	AttackRange: number,
	-- A melee swing lands if the player is still this close.
	HitRange: number,
	WindUp: number,
	Rest: number,
	-- Studs a second. A mob with this shoots instead of swinging.
	ShotSpeed: number?,
	-- Shows HitRange on the floor while winding up.
	ShowsArea: boolean?,
	-- Blows up with its own attack, which gives no XP.
	DiesOnStrike: boolean?,
	-- Hits never push it.
	IsHeavy: boolean?,
	-- Which wind-up players see. The names are in CreatureClientService.
	Attack: string,
}

export type Enemy = {
	Owner: Player,
	Name: string,
	Model: Model,
	Root: BasePart,
	Mover: LinearVelocity,
	Turner: AlignOrientation,
	Radius: number,
	Health: number,
	MaxHealth: number,
	IsAwake: boolean,
	IsDead: boolean,
	PushedUntil: number,
	Mob: MobState?,
	Boss: BossState?,
}

export type MobState = {
	Stats: MobStats,
	StrikeAt: number?,
	RestUntil: number,
}

export type BossState = {
	-- Decided when it spawns, and hidden until half health.
	IsSecretVariant: boolean,
	IsAwakenPending: boolean,
	IsRevealed: boolean,
	IsInvulnerable: boolean,
}

export type Target = {
	Humanoid: Humanoid,
	Root: BasePart,
}

export type Strike = {
	Origin: Vector3,
	Direction: Vector3,
	Range: number,
	-- 1 is straight ahead, 0 is directly beside, and -1 is all around.
	MinDot: number,
	Damage: number,
	PushSpeed: number,
}

export type Hit = {
	Position: Vector3,
	Amount: number,
}

return {}
