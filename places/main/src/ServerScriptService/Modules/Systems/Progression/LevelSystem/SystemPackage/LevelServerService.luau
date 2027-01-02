--!strict

const Players = game:GetService("Players")

-- The test has nothing to unlock past this level.
const MAX_LEVEL = 3
const XP_PER_LEVEL = 60

type LevelUpCallback = (player: Player, level: number) -> ()

const levelUpCallbacks: { LevelUpCallback } = {}

local function getXpNeeded(level: number): number
	return level * XP_PER_LEVEL
end

-- Attributes carry progress to the player's HUD. Nothing is saved yet.
local function setProgress(player: Player, level: number, xp: number)
	player:SetAttribute("Level", level)
	player:SetAttribute("Xp", xp)
	player:SetAttribute("XpNeeded", if level < MAX_LEVEL then getXpNeeded(level) else 0)
end

local function onPlayerAdded(player: Player)
	setProgress(player, 1, 0)
end

local Module = {}

function Module:Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
end

function Module:OnLevelUp(callback: LevelUpCallback)
	table.insert(levelUpCallbacks, callback)
end

function Module:GetLevel(player: Player): number
	return (player:GetAttribute("Level") :: number?) or 1
end

function Module:AddXp(player: Player, amount: number)
	local level = Module:GetLevel(player)
	if level >= MAX_LEVEL then
		return
	end
	local xp = ((player:GetAttribute("Xp") :: number?) or 0) + amount
	const before = level
	while level < MAX_LEVEL and xp >= getXpNeeded(level) do
		xp -= getXpNeeded(level)
		level += 1
	end
	setProgress(player, level, if level < MAX_LEVEL then xp else 0)
	for reached = before + 1, level do
		for _, callback in levelUpCallbacks do
			callback(player, reached)
		end
	end
end

return Module
