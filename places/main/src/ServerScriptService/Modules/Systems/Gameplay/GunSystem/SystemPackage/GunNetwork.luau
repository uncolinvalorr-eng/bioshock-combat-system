--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The project file creates these, so neither side has to wait for them.
const remotes = ReplicatedStorage.Remotes

return {
	Shoot = remotes.GunShoot :: RemoteEvent,
	Reload = remotes.GunReload :: RemoteEvent,
	Equip = remotes.GunEquip :: RemoteEvent,
	Grenade = remotes.GunGrenade :: RemoteEvent,
	Ammo = remotes.GunAmmo :: RemoteEvent,
	HitConfirmed = remotes.GunHitConfirmed :: RemoteEvent,
}
