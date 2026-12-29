--!strict
const LAG_MARGIN = 0.05

export type GunStats = {
	Magazine: number,
	Interval: number,
	MagazineInAt: number,
	ReloadLength: number,
}
export type GunState = {
	Ammo: number,
	Reserve: number,
	ReadyAt: number,
	-- When the new magazine is in. Nil when not reloading.
	FillsAt: number?,
}

-- Moves the bullets across once the magazine is in. It runs whenever the ammo is
-- about to be read, so no thread waits for the reload.
local function updateReload(gun: GunState, stats: GunStats, now: number)
	if not gun.FillsAt or now < gun.FillsAt then
		return
	end
	const moved = math.min(stats.Magazine - gun.Ammo, gun.Reserve)
	gun.Ammo += moved
	gun.Reserve -= moved
	gun.FillsAt = nil
end

-- Uses up one shot, or returns false when the gun can't fire yet.
local function tryFire(gun: GunState, stats: GunStats, now: number): boolean
	updateReload(gun, stats, now)
	if gun.FillsAt or gun.Ammo <= 0 or now < gun.ReadyAt - LAG_MARGIN then
		return false
	end
	gun.Ammo -= 1
	-- Counting from ReadyAt stops the lag margin from adding up over many shots.
	gun.ReadyAt = math.max(now, gun.ReadyAt) + stats.Interval
	return true
end

-- For a weapon with no ammo, which only has to wait between uses.
local function tryWait(gun: GunState, stats: GunStats, now: number): boolean
	if now < gun.ReadyAt - LAG_MARGIN then
		return false
	end
	gun.ReadyAt = math.max(now, gun.ReadyAt) + stats.Interval
	return true
end

local function startReload(gun: GunState, stats: GunStats, now: number): boolean
	updateReload(gun, stats, now)
	if gun.FillsAt or gun.Ammo >= stats.Magazine or gun.Reserve <= 0 then
		return false
	end
	-- A reload pressed right after a shot begins when that shot's wait is over.
	const startsAt = math.max(now, gun.ReadyAt)
	gun.FillsAt = startsAt + stats.MagazineInAt
	gun.ReadyAt = startsAt + stats.ReloadLength
	return true
end

-- For dying, swapping weapons, or being stunned. A magazine already in stays in.
local function cancelReload(gun: GunState, stats: GunStats, now: number)
	updateReload(gun, stats, now)
	if not gun.FillsAt then
		return
	end
	-- Back to when the reload began, so that cancelling can't skip a shot's wait.
	gun.ReadyAt = gun.FillsAt - stats.MagazineInAt
	gun.FillsAt = nil
end

return {
	updateReload = updateReload,
	tryFire = tryFire,
	tryWait = tryWait,
	startReload = startReload,
	cancelReload = cancelReload,
}
