--!strict
-- A short stun for a player, kept as an attribute on their character so that both
-- sides can read it. Only the server may start one.

const ATTRIBUTE = "StunnedUntil"
-- After a stun ends, how long until the same player can be stunned again.
-- Without it, two casters could hold someone still for good.
const GAP = 2

const Module = { Attribute = ATTRIBUTE, Gap = GAP }

local function getEnd(character: Instance): number
	const value = character:GetAttribute(ATTRIBUTE)
	return if typeof(value) == "number" then value else -math.huge
end

--[[
	Stuns the character unless it was stunned a moment ago. Returns whether it did.
]]
function Module.apply(character: Instance, seconds: number): boolean
	const now = workspace:GetServerTimeNow()
	if now < getEnd(character) + GAP then
		return false
	end
	character:SetAttribute(ATTRIBUTE, now + seconds)
	return true
end

--[[
	Returns the seconds left, or 0. `grace` counts a stun that ended up to that
	long ago, for judging what a player with a slow connection saw.
]]
function Module.getTimeLeft(character: Instance, grace: number?): number
	return math.max(0, getEnd(character) + (grace or 0) - workspace:GetServerTimeNow())
end

function Module.isStunned(character: Instance, grace: number?): boolean
	return Module.getTimeLeft(character, grace) > 0
end

return Module
