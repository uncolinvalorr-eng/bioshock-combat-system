--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const GunNetwork = require("./GunNetwork")
const GunTypes = require("./GunTypes")
const Ammo = require("@self/_Ammo")
const Grenades = require("@self/_Grenades")
const Damage = require("@game/ServerScriptService/Modules/Utilities/Damage")
const ShotCheck = require("@game/ServerScriptService/Modules/Utilities/ShotCheck")
const Stun = require("@game/ServerScriptService/Modules/Utilities/Stun")

-- Swapping can't be used to skip a slow weapon's wait. The screen takes longer.
const SWAP_WAIT = 0.25
-- The attacker saw the stun late and their hit arrives late. This is the most
-- that is made up for.
const MAX_STUN_GRACE = 0.25

type Config = {
	Guns: { GunTypes.GunStats },
	-- The one in hand after spawning.
	First: number,
	-- What stops bullets.
	Walls: { Instance },
}
type Loadout = {
	Current: number,
	SwappedAt: number,
	States: { Ammo.GunState },
}

local Module = {}

local config: Config? = nil
const loadouts: { [Player]: Loadout } = {}

function Module:Configure(newConfig: Config)
	config = newConfig
end

local function sendAmmo(player: Player, index: number, isRefused: boolean)
	const state = loadouts[player].States[index]
	GunNetwork.Ammo:FireClient(player, index, state.Ammo, state.Reserve, isRefused)
end

local function tryUse(state: Ammo.GunState, gun: GunTypes.GunStats, now: number): boolean
	if gun.Attack == "Swing" then
		return Ammo.tryWait(state, gun, now)
	end
	return Ammo.tryFire(state, gun, now)
end

local function showToOthers(shooter: Player, index: number, aim: Vector3, hasHit: boolean)
	for _, player in Players:GetPlayers() do
		if player ~= shooter then
			GunNetwork.Shown:FireClient(player, shooter, index, aim, hasHit)
		end
	end
end

local function onShoot(player: Player, origin: unknown, direction: unknown, hits: unknown)
	const loadout = loadouts[player]
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	const aim = ShotCheck.readAim(direction)
	if
		not config
		or not loadout
		or not character
		or not humanoid
		or humanoid.Health <= 0
		or not aim
	then
		return
	end
	const index = loadout.Current
	const gun = config.Guns[index]
	const now = os.clock()
	if
		Stun.isStunned(character)
		or now < loadout.SwappedAt + SWAP_WAIT
		or not tryUse(loadout.States[index], gun, now)
	then
		-- The player's screen already counted this shot down.
		sendAmmo(player, index, false)
		return
	end
	-- Attacking ends spawn protection.
	const shield = character:FindFirstChildOfClass("ForceField")
	if shield then
		shield:Destroy()
	end
	sendAmmo(player, index, false)

	if gun.Attack == "Grenade" then
		showToOthers(player, index, aim, false)
		Grenades.launch(player, character, origin, aim, gun, config.Walls)
		return
	end
	if typeof(hits) ~= "table" then
		return
	end
	const grace = math.min(player:GetNetworkPing(), MAX_STUN_GRACE)
	local hasHit, hasHitHard = false, false
	for pellet = 1, gun.Pellets do
		const hitPart = (hits :: { unknown })[pellet]
		const target = ShotCheck.checkHit(character, origin, aim, hitPart, gun.Range, config.Walls)
		if target then
			const isHead = (hitPart :: BasePart).Name == "Head"
			const isStunned = Stun.isStunned(target.Parent :: Instance, grace)
			const bonus = if isStunned then gun.StunnedBonus else 1
			const damage = (if isHead then gun.HeadDamage else gun.Damage) * bonus
			Damage.deal(target, damage, player, gun.Name)
			hasHit = true
			hasHitHard = hasHitHard or isHead or bonus > 1
		end
	end
	showToOthers(player, index, aim, hasHit)
	if hasHit then
		GunNetwork.HitConfirmed:FireClient(player, hasHitHard)
	end
end

local function onEquip(player: Player, index: unknown)
	const loadout = loadouts[player]
	if not config or not loadout or typeof(index) ~= "number" or not config.Guns[index] then
		return
	end
	if index == loadout.Current then
		return
	end
	const now = os.clock()
	const old = loadout.Current
	Ammo.cancelReload(loadout.States[old], config.Guns[old], now)
	loadout.Current = index
	loadout.SwappedAt = now
	player:SetAttribute(GunNetwork.EquippedAttribute, index)
	player:SetAttribute(GunNetwork.ReloadAttribute, nil)
	sendAmmo(player, old, false)
	sendAmmo(player, index, false)
end

local function giveFullGuns(player: Player)
	if not config then
		return
	end
	const states: { Ammo.GunState } = {}
	for index, gun in config.Guns do
		states[index] = { Ammo = gun.Magazine, Reserve = gun.Reserve, ReadyAt = 0 }
	end
	loadouts[player] = { Current = config.First, SwappedAt = 0, States = states }
	player:SetAttribute(GunNetwork.EquippedAttribute, config.First)
	player:SetAttribute(GunNetwork.ReloadAttribute, nil)
	for index in config.Guns do
		sendAmmo(player, index, false)
	end
end

-- Every life starts with full guns. Nothing in the map gives ammo back.
local function onPlayerAdded(player: Player)
	giveFullGuns(player)
	player.CharacterAdded:Connect(function()
		giveFullGuns(player)
	end)
end

function Module:Start()
	GunNetwork.Shoot.OnServerEvent:Connect(onShoot)
	GunNetwork.Equip.OnServerEvent:Connect(onEquip)
	GunNetwork.Reload.OnServerEvent:Connect(function(player: Player)
		const loadout = loadouts[player]
		if loadout and config then
			const index = loadout.Current
			const state, now = loadout.States[index], os.clock()
			const isStarted = Ammo.startReload(state, config.Guns[index], now)
			if isStarted then
				const endsAt = workspace:GetServerTimeNow() + state.ReadyAt - now
				player:SetAttribute(GunNetwork.ReloadAttribute, endsAt)
			end
			sendAmmo(player, index, not isStarted)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		loadouts[player] = nil
	end)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end

	RunService.Heartbeat:Connect(function()
		if not config then
			return
		end
		Grenades.step(config.Walls)
		-- Bullets move only when the ammo is next read, so the screen needs someone
		-- to look when a reload ends.
		const now = os.clock()
		for player, loadout in loadouts do
			const index = loadout.Current
			const state = loadout.States[index]
			if state.FillsAt and now >= state.FillsAt then
				Ammo.updateReload(state, config.Guns[index], now)
				sendAmmo(player, index, false)
			end
		end
	end)
end

return Module
