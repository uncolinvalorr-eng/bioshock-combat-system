--!strict

--[[
	Where an R15 arm is, in studs from the view's middle. Elbow is the way the
	elbow points, which also turns the palm. Wrist bends the hand on the arm.
]]
export type ArmPose = { Shoulder: Vector3, Hand: Vector3, Elbow: Vector3, Wrist: CFrame }

export type GunStats = {
	Name: string,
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
	-- Degrees the view tilts per shot.
	RecoilUp: number,
	RecoilSide: number,
}

return {}
