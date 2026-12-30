--!strict

const Players = game:GetService("Players")
const Teams = game:GetService("Teams")

const Damage = require("@game/ServerScriptService/Modules/Utilities/Damage")
const MatchNetwork = require("./MatchNetwork")
const MatchRules = require("./MatchRules")

const CHECK_INTERVAL = 0.25

type Config = {
	-- Kills a team needs to win.
	Goal: number,
	-- Seconds a round lasts when nobody reaches the goal.
	Length: number,
	-- Seconds the result stays up before the next round.
	Break: number,
	-- Puts everyone who is playing back at their spawn.
	RespawnAll: () -> (),
}

local Module = {}

local config: Config? = nil

function Module:Configure(newConfig: Config)
	config = newConfig
end

local function setPhase(phase: MatchNetwork.Phase, length: number)
	-- The time goes first, so nobody sees the new phase with the old clock.
	MatchNetwork.State:SetAttribute("EndsAt", workspace:GetServerTimeNow() + length)
	MatchNetwork.State:SetAttribute("Phase", phase)
end

local function getScores(): { [string]: number }
	const scores: { [string]: number } = {}
	for _, team in Teams:GetTeams() do
		scores[team.Name] = (team:GetAttribute("Kills") or 0) :: number
	end
	return scores
end

local function isRoundOver(goal: number): boolean
	const endsAt = MatchNetwork.State:GetAttribute("EndsAt") :: number
	return MatchRules.isOver(getScores(), goal, endsAt - workspace:GetServerTimeNow())
end

-- Roblox's own player list shows whatever is in a folder with this name.
local function addStat(player: Player, name: string, amount: number)
	const stats = player:FindFirstChild("leaderstats")
	const stat = stats and stats:FindFirstChild(name)
	if stat and stat:IsA("IntValue") then
		stat.Value += amount
	end
end

local function resetScores()
	for _, team in Teams:GetTeams() do
		team:SetAttribute("Kills", 0)
	end
	for _, player in Players:GetPlayers() do
		const stats = player:FindFirstChild("leaderstats")
		for _, stat in if stats then stats:GetChildren() else {} do
			if stat:IsA("IntValue") then
				stat.Value = 0
			end
		end
	end
end

local function onDied(victim: Player, humanoid: Humanoid)
	const killer, cause = Damage.getKiller(humanoid)
	const team = killer and killer.Team
	const isCounted = config ~= nil
		and MatchNetwork.State:GetAttribute("Phase") == "Playing"
		and not isRoundOver(config.Goal)
	if isCounted then
		addStat(victim, "Deaths", 1)
		if killer and team then
			addStat(killer, "Kills", 1)
			team:SetAttribute("Kills", ((team:GetAttribute("Kills") or 0) :: number) + 1)
		end
	end
	-- Sent even when it doesn't count, because the victim's death screen needs it.
	MatchNetwork.Kill:FireAllClients(victim, killer, cause)
end

local function onPlayerAdded(player: Player)
	const stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, name in { "Kills", "Deaths" } do
		const stat = Instance.new("IntValue")
		stat.Name = name
		stat.Parent = stats
	end
	stats.Parent = player

	local function onCharacterAdded(character: Model)
		const humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and humanoid:IsA("Humanoid") then
			humanoid.Died:Once(function()
				onDied(player, humanoid)
			end)
		end
	end
	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		onCharacterAdded(player.Character)
	end
end

-- Someone still in the menu has no character and doesn't count.
local function hasBothTeams(): boolean
	for _, team in Teams:GetTeams() do
		local isReady = false
		for _, player in team:GetPlayers() do
			isReady = isReady or player.Character ~= nil
		end
		if not isReady then
			return false
		end
	end
	return true
end

local function runRoundsAsync(rules: Config)
	while true do
		resetScores()
		if not hasBothTeams() then
			setPhase("Waiting", 0)
			repeat
				task.wait(CHECK_INTERVAL)
			until hasBothTeams()
		end

		setPhase("Playing", rules.Length)
		repeat
			task.wait(CHECK_INTERVAL)
		until isRoundOver(rules.Goal)

		Damage.setAllowed(false)
		MatchNetwork.State:SetAttribute("Winner", MatchRules.getWinner(getScores()) or "")
		setPhase("Ended", rules.Break)
		task.wait(rules.Break)
		rules.RespawnAll()
		Damage.setAllowed(true)
	end
end

function Module:Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	if config then
		MatchNetwork.State:SetAttribute("Goal", config.Goal)
		task.spawn(runRoundsAsync, config)
	end
end

return Module
