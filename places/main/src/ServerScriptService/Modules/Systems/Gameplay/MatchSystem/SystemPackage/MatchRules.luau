--!strict
-- The rules of a round. It has no Roblox calls, so a spec can test it.

local Module = {}

--[[
	Returns the name with the most kills, or nil when the best two are level.
]]
function Module.getWinner(scores: { [string]: number }): string?
	local best: string? = nil
	local bestKills = -1
	for name, kills in scores do
		if kills > bestKills then
			best, bestKills = name, kills
		elseif kills == bestKills then
			best = nil
		end
	end
	return best
end

function Module.isOver(scores: { [string]: number }, goal: number, timeLeft: number): boolean
	for _, kills in scores do
		if kills >= goal then
			return true
		end
	end
	return timeLeft <= 0
end

--[[
	Writes seconds as minutes and seconds, such as 9:05.
]]
function Module.formatTime(seconds: number): string
	const whole = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

return Module
