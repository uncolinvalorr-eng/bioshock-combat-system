--!strict
-- Tells a player where they were hit from when another player hurts them.

const Players = game:GetService("Players")

const Damage = require("@game/ServerScriptService/Modules/Utilities/Damage")
const EnemyNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EnemySystem/SystemPackage/EnemyNetwork"
)

-- A machine gun lands ten hits a second, and the view tilts at each message.
const HURT_GAP = 0.25

local Module = {}

function Module:Init()
	const lastSentAt: { [Player]: number? } = {}
	Damage.onDealt(function(character: Model, attacker: Player)
		const victim = Players:GetPlayerFromCharacter(character)
		const attackerCharacter = attacker.Character
		if not victim or not attackerCharacter then
			return
		end
		const now = os.clock()
		if now < (lastSentAt[victim] or 0) + HURT_GAP then
			return
		end
		lastSentAt[victim] = now
		EnemyNetwork.PlayerHurt:FireClient(victim, attackerCharacter:GetPivot().Position)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastSentAt[player] = nil
	end)
end

return Module
