--!strict

const Players = game:GetService("Players")
const Teams = game:GetService("Teams")

local Module = {}

--[[
	Returns the team with the fewest players, and the first of them when some are
	level. `counts` holds how many players each team has.
]]
function Module:PickTeam(teams: { Team }, counts: { [Team]: number? }): Team?
	local best: Team? = nil
	local bestCount = math.huge
	for _, team in teams do
		const count = counts[team] or 0
		if count < bestCount then
			best, bestCount = team, count
		end
	end
	return best
end

local function onPlayerAdded(player: Player)
	const teams = Teams:GetTeams()
	const counts: { [Team]: number? } = {}
	for _, team in teams do
		counts[team] = #team:GetPlayers()
	end
	player.Team = Module:PickTeam(teams, counts)
end

-- In Init, so everyone has a team before anything can spawn them.
function Module:Init()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
end

return Module
