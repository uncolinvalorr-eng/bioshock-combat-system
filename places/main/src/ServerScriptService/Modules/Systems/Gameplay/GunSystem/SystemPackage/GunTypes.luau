--!strict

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
