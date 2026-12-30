--!strict

--[[
	Where an R15 arm is, in studs from the view's middle. Elbow is the way the
	elbow points, which also turns the palm. Wrist bends the hand on the arm.
]]
export type ArmPose = { Shoulder: Vector3, Hand: Vector3, Elbow: Vector3, Wrist: CFrame }

-- Swing reaches a short way and uses no ammo. Grenade throws something that
-- explodes. Spray is a stream with no bullet marks.
export type Attack = "Bullet" | "Swing" | "Grenade" | "Spray"

-- How the weapon is reloaded, and which parts of its model move.
export type Handling = "Magazine" | "Bottle" | "Drum" | "Shells" | "Bow" | "Melee"

export type GunStats = {
	Name: string,
	Model: Model,
	Attack: Attack,
	Handling: Handling,
	IsAutomatic: boolean,
	-- What to line up with the middle of the screen when aiming, in the model.
	Sight: Vector2,
	-- How many bullets a shot has, and how many degrees they stray.
	Pellets: number,
	Spread: number,
	-- How far an explosion reaches.
	BlastRadius: number,
	-- Played once for each shot or swing. A Spray loops it while it fires.
	SoundId: string,
	Volume: number,
	Magazine: number,
	Reserve: number,
	-- Seconds between shots.
	Interval: number,
	-- Seconds into a reload when the new magazine counts.
	MagazineInAt: number,
	ReloadLength: number,
	Range: number,
	Damage: number,
	HeadDamage: number,
	-- Multiplies the damage to a stunned player.
	StunnedBonus: number,
	-- Degrees the view tilts per shot.
	RecoilUp: number,
	RecoilSide: number,
}

return {}
