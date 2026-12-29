--!strict

const GunTypes = require("../SystemPackage/GunTypes")

const MACHINE_GUN: GunTypes.GunStats = {
	Name = "MACHINE GUN",
	Magazine = 40,
	Reserve = 160,
	Interval = 0.1,
	MagazineInAt = 2,
	ReloadLength = 3.1,
	Range = 500,
	Damage = 10,
	HeadDamage = 20,
	RecoilUp = 0.6,
	RecoilSide = 0.4,
}

return { MachineGun = MACHINE_GUN }
