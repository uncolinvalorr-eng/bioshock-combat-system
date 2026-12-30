--!strict
-- Hurts someone and remembers who did it, so a kill can be credited. Every attack
-- by a player goes through here.

const Players = game:GetService("Players")

-- A player who falls or burns to death this long after a hit was killed by it.
const CREDIT_TIME = 10

type OnDealt = (character: Model, attacker: Player, cause: string) -> ()

local isAllowed = true
const listeners: { OnDealt } = {}

local Module = {}

--[[
	Calls the function each time a player hurts somebody else.
]]
function Module.onDealt(listener: OnDealt)
	table.insert(listeners, listener)
end

--[[
	Turns all damage through here on or off, for the pause between rounds.
]]
function Module.setAllowed(newIsAllowed: boolean)
	isAllowed = newIsAllowed
end

--[[
	`attacker` is nil for harm nobody else did, such as a player shocking
	themselves. It leaves an earlier attacker's credit in place. Returns whether
	anything was dealt.
]]
function Module.deal(humanoid: Humanoid, amount: number, attacker: Player?, cause: string): boolean
	const character = humanoid.Parent
	if
		not isAllowed
		or humanoid.Health <= 0
		or not character
		or character:FindFirstChildOfClass("ForceField")
	then
		return false
	end
	const isByOther = attacker ~= nil and attacker.Character ~= character
	if attacker and isByOther then
		humanoid:SetAttribute("AttackerId", attacker.UserId)
		humanoid:SetAttribute("AttackedAt", os.clock())
		humanoid:SetAttribute("AttackCause", cause)
	end
	humanoid:TakeDamage(amount)
	if attacker and isByOther and character:IsA("Model") then
		for _, listener in listeners do
			listener(character, attacker, cause)
		end
	end
	return true
end

--[[
	Returns who gets the kill and what they used, or nil when nobody hurt the
	player lately.
]]
function Module.getKiller(humanoid: Humanoid): (Player?, string)
	const id = humanoid:GetAttribute("AttackerId")
	const at = humanoid:GetAttribute("AttackedAt")
	if typeof(id) ~= "number" or typeof(at) ~= "number" or os.clock() - at > CREDIT_TIME then
		return nil, ""
	end
	return Players:GetPlayerByUserId(id), tostring(humanoid:GetAttribute("AttackCause"))
end

return Module
