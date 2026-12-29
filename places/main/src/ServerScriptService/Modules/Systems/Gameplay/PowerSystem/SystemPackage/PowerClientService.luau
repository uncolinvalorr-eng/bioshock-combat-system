--!strict

const Players = game:GetService("Players")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const PowerNetwork = require("./PowerNetwork")
const PowerTypes = require("./PowerTypes")

const RAISE_TIME = 0.1
const EQUIP_RAISE_TIME = 0.25
const DROP_TIME = 0.3
const AFTERGLOW = 0.3

type Show = (caster: Player, shown: PowerTypes.Shown) -> ()
type Power = {
	Stats: PowerTypes.PowerStats,
	Show: Show,
	Hand: PowerTypes.HandAnimation,
}

const energy = Vide.source(PowerNetwork.MaxEnergy)

local Module = {
	-- A source for the HUD.
	Energy = energy,
}

const powers: { [string]: Power? } = {}
const blockers: { () -> boolean } = {}
local selected: string? = nil
local gesture: PowerTypes.Gesture = "Cast"
local startedAt = -math.huge
local raisedAt = -math.huge
local lowerAt = -math.huge
local gestureEndsAt = -math.huge
local readyAt = 0

--[[
	Adds a power, what a cast of it looks like, and how the hand moves. The first
	one added is the one the player casts.
]]
function Module:RegisterPower(
	name: string,
	stats: PowerTypes.PowerStats,
	show: Show,
	hand: PowerTypes.HandAnimation
)
	powers[name] = { Stats = stats, Show = show, Hand = hand }
	selected = selected or name
end

-- Casting is refused while any registered function returns true.
function Module:AddBlocker(isBlocked: () -> boolean)
	table.insert(blockers, isBlocked)
end

local function getRaiseTime(forGesture: PowerTypes.Gesture): number
	return if forGesture == "Cast" then RAISE_TIME else EQUIP_RAISE_TIME
end

-- Starts a movement of the hand, from wherever the hand is now.
local function startGesture(newGesture: PowerTypes.Gesture, hand: PowerTypes.HandAnimation)
	const now = os.clock()
	if now >= lowerAt then
		-- A hand that is still dropping goes back up from where it is.
		const left = math.clamp(1 - (now - lowerAt) / DROP_TIME, 0, 1)
		raisedAt = now - left * getRaiseTime(newGesture)
	end
	gesture = newGesture
	startedAt = now
	gestureEndsAt = now + (if newGesture == "Cast" then hand.CastLength else hand.EquipLength)
	lowerAt = gestureEndsAt + hand.Idle
end

-- Shows the power in the hand, as when the player spawns with it.
function Module:Equip()
	const power = if selected then powers[selected] else nil
	if power then
		startGesture("Equip", power.Hand)
	end
end

-- Puts the hand back on the gun, once any cast it's in the middle of is over.
function Module:Lower()
	const now = os.clock()
	const soonest = if gesture == "Cast" then math.max(now, gestureEndsAt) else now
	lowerAt = math.min(lowerAt, soonest)
end

-- True from the press until a moment after the cast.
function Module:IsCasting(): boolean
	return gesture == "Cast" and os.clock() < gestureEndsAt + AFTERGLOW
end

--[[
	Returns how far the casting hand has left the gun, from 0 to 1, and the pose
	of its arm while it has.
]]
function Module:GetHandPose(): (number, PowerTypes.ArmPose?)
	const power = if selected then powers[selected] else nil
	const now = os.clock()
	if not power or now >= lowerAt + DROP_TIME then
		return 0, nil
	end
	const up = math.clamp((now - raisedAt) / getRaiseTime(gesture), 0, 1)
	const down = math.clamp((now - lowerAt) / DROP_TIME, 0, 1)
	const raise = up * (1 - down)
	return raise * raise * (3 - 2 * raise), power.Hand.GetPose(gesture, now - startedAt)
end

local function isBlocked(): boolean
	for _, check in blockers do
		if check() then
			return true
		end
	end
	return false
end

local function getLiveCharacter(): Model?
	const character = Players.LocalPlayer.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if humanoid and humanoid.Health > 0 then character else nil
end

local function send(name: string, stats: PowerTypes.PowerStats)
	const character = getLiveCharacter()
	if not character then
		return
	end
	-- Aimed now and not at the press, so it goes where the crosshair is.
	const view = workspace.CurrentCamera.CFrame
	const rayParams = RaycastParams.new()
	rayParams.ExcludeInstances = { character }
	rayParams.IgnoreWater = true
	const result = workspace:Raycast(view.Position, view.LookVector * stats.Range, rayParams)
	PowerNetwork.Cast:FireServer(
		name,
		view.Position,
		view.LookVector,
		if result then result.Instance else nil
	)
end

--[[
	Casts the selected power, unless it's cooling down, blocked, or too expensive.
]]
function Module:Cast()
	const name = selected
	const power = if name then powers[name] else nil
	const now = os.clock()
	if
		not name
		or not power
		or now < readyAt
		or energy() < power.Stats.Energy
		or not getLiveCharacter()
		or isBlocked()
	then
		return
	end
	startGesture("Cast", power.Hand)
	readyAt = now + power.Stats.Cooldown
	task.delay(power.Stats.Windup, send, name, power.Stats)
end

function Module:Start()
	const player = Players.LocalPlayer
	local function update()
		const value = player:GetAttribute(PowerNetwork.EnergyAttribute)
		if typeof(value) == "number" then
			energy(value)
		end
	end
	player:GetAttributeChangedSignal(PowerNetwork.EnergyAttribute):Connect(update)
	update()

	PowerNetwork.Shown.OnClientEvent:Connect(
		function(caster: Player, name: string, shown: PowerTypes.Shown)
			const power = powers[name]
			if power then
				power.Show(caster, shown)
			end
		end
	)
	UserInputService.InputBegan:Connect(function(input: InputObject, isHandled: boolean)
		const isCastKey = input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonL1
		if isCastKey and not isHandled then
			Module:Cast()
		end
	end)
end

return Module
