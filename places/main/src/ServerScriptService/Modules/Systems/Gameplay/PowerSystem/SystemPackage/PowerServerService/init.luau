--!strict

const Players = game:GetService("Players")

const PowerNetwork = require("./PowerNetwork")
const PowerTypes = require("./PowerTypes")
const CasterRecord = require("@self/_CasterRecord")
const ShotCheck = require("@game/ServerScriptService/Modules/Utilities/ShotCheck")
const Stun = require("@game/ServerScriptService/Modules/Utilities/Stun")

-- Energy a second. Slow, so a power is a choice and not a second gun.
const REFILL = 4
const REFILL_INTERVAL = 0.25

type Cast = (
	player: Player,
	character: Model,
	aim: Vector3,
	claim: PowerTypes.Claim
) -> PowerTypes.Shown
type Power = { Stats: PowerTypes.PowerStats, Cast: Cast }

local Module = {}

const powers: { [string]: Power? } = {}
const records: { [Player]: CasterRecord.CasterRecord? } = {}

--[[
	Adds a power everyone can cast. The function decides who is hit, from claims
	the client may have made up, and returns what to show.
]]
function Module:RegisterPower(name: string, stats: PowerTypes.PowerStats, cast: Cast)
	powers[name] = { Stats = stats, Cast = cast }
end

local function onCast(
	player: Player,
	name: unknown,
	origin: unknown,
	direction: unknown,
	hitPart: unknown
)
	const record = records[player]
	const power = if typeof(name) == "string" then powers[name] else nil
	const aim = ShotCheck.readAim(direction)
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if
		not record
		or not power
		or not aim
		or not character
		or not humanoid
		or humanoid.Health <= 0
		or Stun.isStunned(character)
		or not CasterRecord.tryCast(record, name :: string, power.Stats, os.clock())
	then
		return
	end
	player:SetAttribute(PowerNetwork.EnergyAttribute, record.Energy)
	-- Attacking ends spawn protection.
	const shield = character:FindFirstChildOfClass("ForceField")
	if shield then
		shield:Destroy()
	end
	const shown = power.Cast(player, character, aim, { Origin = origin, HitPart = hitPart })
	PowerNetwork.Shown:FireAllClients(player, name, shown)
end

local function refillAsync()
	while true do
		task.wait(REFILL_INTERVAL)
		for player, record in records do
			if record and record.Energy < PowerNetwork.MaxEnergy then
				record.Energy =
					math.min(PowerNetwork.MaxEnergy, record.Energy + REFILL * REFILL_INTERVAL)
				player:SetAttribute(PowerNetwork.EnergyAttribute, record.Energy)
			end
		end
	end
end

-- The record belongs to the player, so dying doesn't reset a cooldown.
local function onPlayerAdded(player: Player)
	records[player] = CasterRecord.newRecord(PowerNetwork.MaxEnergy)
	player:SetAttribute(PowerNetwork.EnergyAttribute, PowerNetwork.MaxEnergy)
end

function Module:Start()
	PowerNetwork.Cast.OnServerEvent:Connect(onCast)
	Players.PlayerRemoving:Connect(function(player: Player)
		records[player] = nil
	end)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	task.spawn(refillAsync)
end

return Module
