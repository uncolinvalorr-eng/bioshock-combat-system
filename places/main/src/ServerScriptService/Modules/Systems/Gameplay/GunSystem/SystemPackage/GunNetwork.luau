--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The project file creates these, so neither side has to wait for them.
const remotes = ReplicatedStorage.Remotes

return {
	-- The attribute on a Player that holds the number of the weapon in hand.
	EquippedAttribute = "EquippedGun",
	-- The attribute on a Player that holds the server time their reload ends.
	ReloadAttribute = "ReloadEndsAt",
	Shoot = remotes.GunShoot :: RemoteEvent,
	-- Tells everyone else about a shot. One that gets lost is only not seen.
	Shown = remotes.GunShown :: UnreliableRemoteEvent,
	Reload = remotes.GunReload :: RemoteEvent,
	Equip = remotes.GunEquip :: RemoteEvent,
	Grenade = remotes.GunGrenade :: RemoteEvent,
	Ammo = remotes.GunAmmo :: RemoteEvent,
	HitConfirmed = remotes.GunHitConfirmed :: RemoteEvent,
}
