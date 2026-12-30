--!strict

const Players = game:GetService("Players")

--[[
	True when `model` is the character of someone on `team`, the attacker included.
	Attacks that land later should keep the team from when they started, because a
	player who leaves has none.
]]
local function isTeammate(team: Team?, model: Instance): boolean
	const player = Players:GetPlayerFromCharacter(model)
	return team ~= nil and player ~= nil and player.Team == team
end

return isTeammate
