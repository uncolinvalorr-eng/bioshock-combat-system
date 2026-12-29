--!strict
-- Who may cast what, and when. It has no Roblox calls, so a spec can test it.

const PowerTypes = require("../PowerTypes")

export type CasterRecord = {
	Energy: number,
	ReadyAt: { [string]: number },
	NextCastAt: number,
}

-- Seconds between any two powers. Bolts closer together than this would flash
-- more than 3 times a second, which can trigger seizures.
const CAST_GAP = 0.4
-- Messages can arrive a little closer together than they were sent.
const LAG_MARGIN = 0.05

local function newRecord(energy: number): CasterRecord
	return { Energy = energy, ReadyAt = {}, NextCastAt = 0 }
end

-- Spends the energy and starts the cooldown. Changes nothing when it refuses.
local function tryCast(
	record: CasterRecord,
	name: string,
	stats: PowerTypes.PowerStats,
	now: number
): boolean
	const readyAt = math.max(record.NextCastAt, record.ReadyAt[name] or 0)
	if record.Energy < stats.Energy or now < readyAt - LAG_MARGIN then
		return false
	end
	-- Counting from readyAt when it's later stops the margin from adding up.
	const castAt = math.max(now, readyAt)
	record.Energy -= stats.Energy
	record.ReadyAt[name] = castAt + stats.Cooldown
	record.NextCastAt = castAt + CAST_GAP
	return true
end

return {
	newRecord = newRecord,
	tryCast = tryCast,
}
