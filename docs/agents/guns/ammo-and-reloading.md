# Ammo and reloading

Part of `guns.md`. Read that first for what applies to every part.

## Ammo and reloading (ours)

The server owns the ammo and the timer. The animation only shows what the server already decided.

1. The player presses reload. The client tells the server, sending nothing else, and plays the animation once the last
   shot's wait is over.
2. The server calls `startReload`. If it returns false, it tells the client to stop the animation.
3. **The bullets count when the new magazine is in**, not when the animation ends (`MagazineInAt`).
4. **The gun can fire when the hand is back** (`ReloadLength`).
5. If the player dies, swaps weapons, or is stunned, call `cancelReload` and stop the animation on the client. A magazine
   that was already in stays in. Before that, nothing changes.
6. The server sends the new ammo and reserve to the client after each change, and the screen shows those numbers.
7. **Watch for the end of the reload.** `updateReload` runs only when something reads the ammo, so the screen kept the old
   number in our test. In one `RunService.Heartbeat` connection, call it for each gun whose `FillsAt` has passed, then send
   the ammo.

```lua
const LAG_MARGIN = 0.05

type GunStats = {
	Magazine: number,
	Interval: number,
	MagazineInAt: number,
	ReloadLength: number,
}
type GunState = {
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
```

- **One table per gun, per player**, kept on the server while the gun is put away. Otherwise swapping refills it.
- **Bullets left in the old magazine return to the reserve.** Players reload early all the time, so losing them feels
  like a punishment.
- **Reload by itself** when the player fires an empty gun and has a reserve. Play a dry click if the reserve is empty.
- Firing never cancels a reload. The client ignores the button until the gun is ready.
- **Match the animation to the numbers:** `track:Play(0.05, 1, track.Length / stats.ReloadLength)`. `Length` is 0 until the
  animation has loaded, so check that first. The body animation others see gets the same speed.
