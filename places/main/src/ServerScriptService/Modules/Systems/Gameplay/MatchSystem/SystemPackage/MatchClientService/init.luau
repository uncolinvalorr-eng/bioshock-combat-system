--!strict

const Players = game:GetService("Players")
const Teams = game:GetService("Teams")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const MatchNetwork = require("./MatchNetwork")
const deathScreen = require("@self/_DeathScreen")
const killFeed = require("@self/_KillFeed")
const resultPanel = require("@self/_ResultPanel")
const scoreStrip = require("@self/_ScoreStrip")

const source = Vide.source

const REFRESH = 0.2
const MAX_LINES = 4
const LINE_TIME = 6

type Line = killFeed.Line

const isPlaying = source(false)
const phase = source("Waiting" :: MatchNetwork.Phase)
-- Whole seconds, so the screen changes once a second.
const timeLeft = source(0)
const title = source("")
const results = source({} :: { resultPanel.TeamResult })
const lines = source({} :: { Line })
const isDead = source(false)
const death = source({ Killer = nil, Cause = "" } :: deathScreen.Death)
const respawnLeft = source(0)
local respawnAt = 0

local Module = {}

local function addLine(text: string, phoneText: string)
	const line: Line = { Text = text, PhoneText = phoneText }
	const newLines = table.clone(lines())
	table.insert(newLines, line)
	if #newLines > MAX_LINES then
		table.remove(newLines, 1)
	end
	lines(newLines)
	task.delay(LINE_TIME, function()
		const index = table.find(lines(), line)
		if index then
			const shorter = table.clone(lines())
			table.remove(shorter, index)
			lines(shorter)
		end
	end)
end

-- Names are drawn as rich text, so a < in one would break the line.
local function writeName(player: Player): string
	const shown = if player == Players.LocalPlayer then "You" else player.DisplayName
	const safe = shown:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
	return `<font color="#{player.TeamColor.Color:ToHex()}"><b>{safe}</b></font>`
end

local function updateRespawnLeft()
	respawnLeft(math.max(0, math.ceil(respawnAt - os.clock())))
end

local function showDeath(killer: Player?, cause: string)
	respawnAt = os.clock() + Players.RespawnTime
	Vide.batch(function()
		death({
			Killer = if killer
				then { Name = killer.DisplayName, Color = killer.TeamColor.Color }
				else nil,
			Cause = cause,
		})
		updateRespawnLeft()
		isDead(true)
	end)
end

local function onKill(victim: Player?, killer: Player?, cause: string)
	-- Either may have left before the message arrived.
	if not victim then
		return
	end
	if victim == Players.LocalPlayer then
		showDeath(killer, cause)
	end
	if killer then
		const from, to = writeName(killer), writeName(victim)
		addLine(`{from}  {cause}  {to}`, `{from} killed {to}`)
	else
		const text = `{writeName(victim)} died`
		addLine(text, text)
	end
end

local function readStat(player: Player, name: string): number
	const stats = player:FindFirstChild("leaderstats")
	const stat = stats and stats:FindFirstChild(name)
	return if stat and stat:IsA("IntValue") then stat.Value else 0
end

local function readResults(): { resultPanel.TeamResult }
	const ownTeam = Players.LocalPlayer.Team
	const list: { resultPanel.TeamResult } = {}
	for _, team in Teams:GetTeams() do
		const players: { resultPanel.PlayerScore } = {}
		for _, player in team:GetPlayers() do
			table.insert(players, {
				Name = player.DisplayName,
				Kills = readStat(player, "Kills"),
				Deaths = readStat(player, "Deaths"),
				IsSelf = player == Players.LocalPlayer,
			})
		end
		table.sort(players, function(first, second)
			if first.Kills ~= second.Kills then
				return first.Kills > second.Kills
			end
			return first.Deaths < second.Deaths
		end)
		const result = {
			Name = team.Name,
			Color = team.TeamColor.Color,
			Kills = (team:GetAttribute("Kills") or 0) :: number,
			Players = players,
		}
		table.insert(list, if team == ownTeam then 1 else #list + 1, result)
	end
	return list
end

local function readTitle(): string
	const winner = MatchNetwork.State:GetAttribute("Winner")
	const ownTeam = Players.LocalPlayer.Team
	if not winner or winner == "" then
		return "DRAW"
	end
	return if ownTeam and winner == ownTeam.Name then "YOUR TEAM WINS" else "YOUR TEAM LOST"
end

local function refresh()
	const endsAt = (MatchNetwork.State:GetAttribute("EndsAt") or 0) :: number
	const newPhase = (MatchNetwork.State:GetAttribute("Phase") or "Waiting") :: MatchNetwork.Phase
	if newPhase == "Playing" and phase() ~= "Playing" then
		const goal = MatchNetwork.State:GetAttribute("Goal")
		const text = `First team to {goal} kills wins`
		addLine(text, text)
	end
	Vide.batch(function()
		updateRespawnLeft()
		timeLeft(math.max(0, math.ceil(endsAt - workspace:GetServerTimeNow())))
		results(readResults())
		title(readTitle())
		phase(newPhase)
	end)
end

local function mountAsync()
	-- The result has the score too, so the rest makes way for it.
	local function isInRound(): boolean
		return isPlaying() and phase() ~= "Ended"
	end
	const playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	Vide.mount(function()
		return scoreStrip({
			IsShown = isInRound,
			Phase = phase,
			TimeLeft = timeLeft,
			Teams = results,
		})
	end, playerGui)
	Vide.mount(function()
		return killFeed({ IsShown = isInRound, Lines = lines })
	end, playerGui)
	Vide.mount(function()
		return resultPanel({
			IsShown = function()
				return isPlaying() and phase() == "Ended"
			end,
			Title = title,
			TimeLeft = timeLeft,
			Teams = results,
		})
	end, playerGui)
	Vide.mount(function()
		return deathScreen({
			IsShown = function()
				return isDead() and isInRound()
			end,
			Death = death,
			TimeLeft = respawnLeft,
		})
	end, playerGui)
	while true do
		refresh()
		task.wait(REFRESH)
	end
end

function Module:Start()
	const player = Players.LocalPlayer
	MatchNetwork.Kill.OnClientEvent:Connect(onKill)
	-- Nothing shows behind the menu.
	player.CharacterAdded:Connect(function()
		isPlaying(true)
		isDead(false)
	end)
	isPlaying(player.Character ~= nil)
	task.spawn(mountAsync)
end

return Module
