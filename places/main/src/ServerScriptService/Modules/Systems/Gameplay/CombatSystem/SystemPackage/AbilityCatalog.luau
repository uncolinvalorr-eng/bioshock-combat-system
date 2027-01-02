--!strict

export type AbilityName = "Basic" | "Slam"

export type Ability = {
	DisplayName: string,
	UnlockLevel: number,
	-- Seconds between uses.
	Cooldown: number,
	Range: number,
	-- 1 is straight ahead, 0 is directly beside, and -1 is all around.
	MinDot: number,
	Damage: number,
	PushSpeed: number,
}

const abilities: { [string]: Ability? } = {
	Basic = {
		DisplayName = "Attack",
		UnlockLevel = 1,
		Cooldown = 0.35,
		Range = 9,
		MinDot = 0.3,
		Damage = 12,
		PushSpeed = 20,
	},
	Slam = {
		DisplayName = "Ground Slam",
		UnlockLevel = 3,
		Cooldown = 6,
		Range = 15,
		MinDot = -1,
		Damage = 45,
		PushSpeed = 45,
	},
}

local Module = {}

-- Returns nil for an unknown name, because names also arrive from clients.
function Module.find(abilityName: string): Ability?
	return abilities[abilityName]
end

function Module.get(abilityName: AbilityName): Ability
	return abilities[abilityName] :: Ability
end

--[[
	The abilities that open up on exactly this level.
]]
function Module.getUnlockedAt(level: number): { Ability }
	const unlocked: { Ability } = {}
	for _, ability in abilities do
		if ability and ability.UnlockLevel == level then
			table.insert(unlocked, ability)
		end
	end
	return unlocked
end

return Module
