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
-- How long a new movement takes to leave the pose before it.
const BLEND_TIME = 0.12

type Show = (caster: Player, shown: PowerTypes.Shown) -> ()
type Power = {
	Stats: PowerTypes.PowerStats,
	Show: Show,
	Hand: PowerTypes.HandAnimation,
}

const energy = Vide.source(PowerNetwork.MaxEnergy)
const title = Vide.source("")
const shortTitle = Vide.source("")

local Module = {
	-- Sources for the HUD and the touch buttons.
	Energy = energy,
	Title = title,
	ShortTitle = shortTitle,
}

const powers: { [string]: Power? } = {}
const blockers: { () -> boolean } = {}
local selected: string? = nil
local gesture: PowerTypes.Gesture = "Cast"
local startedAt = -math.huge
local raisedAt = -math.huge
local lowerAt = -math.huge
local gestureEndsAt = -math.huge
local lastPose: PowerTypes.ArmPose? = nil
local blendFrom: PowerTypes.ArmPose? = nil
const readyTimes: { [string]: number? } = {}

local function takeUp(name: string, stats: PowerTypes.PowerStats)
	selected = name
	title(stats.Title)
	shortTitle(stats.ShortTitle)
end

--[[
	Adds a power, what a cast of it looks like, and how the hand moves. The one
	in the lowest slot is the one the player starts with.
]]
function Module:RegisterPower(
	name: string,
	stats: PowerTypes.PowerStats,
	show: Show,
	hand: PowerTypes.HandAnimation
)
	powers[name] = { Stats = stats, Show = show, Hand = hand }
	const first = if selected then powers[selected] else nil
	if not first or stats.Slot < first.Stats.Slot then
		takeUp(name, stats)
	end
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
	blendFrom = if now < lowerAt + DROP_TIME then lastPose else nil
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

function Module:GetSelected(): string?
	return selected
end

-- Takes up the next power, or the one before with -1. It does nothing in the
-- middle of a cast.
function Module:Cycle(step: number)
	const now = os.clock()
	if gesture == "Cast" and now < gestureEndsAt then
		return
	end
	const names: { string } = {}
	for name in powers do
		table.insert(names, name)
	end
	table.sort(names, function(a: string, b: string): boolean
		const first, second = powers[a], powers[b]
		return first ~= nil and second ~= nil and first.Stats.Slot < second.Stats.Slot
	end)
	const index = if selected then table.find(names, selected) else nil
	const name = names[((index or 1) - 1 + step) % #names + 1]
	const power = powers[name]
	if power and name ~= selected then
		takeUp(name, power.Stats)
		self:Equip()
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

-- The hand's latest movement, and the seconds since it began.
function Module:GetGesture(): (PowerTypes.Gesture, number)
	return gesture, os.clock() - startedAt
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
	local pose = power.Hand.GetPose(gesture, now - startedAt)
	const blend = math.clamp((now - startedAt) / BLEND_TIME, 0, 1)
	const from = blendFrom
	if from and blend < 1 then
		pose = {
			Shoulder = from.Shoulder:Lerp(pose.Shoulder, blend),
			Hand = from.Hand:Lerp(pose.Hand, blend),
			Elbow = from.Elbow:Lerp(pose.Elbow, blend),
			Wrist = from.Wrist:Lerp(pose.Wrist, blend),
		}
	end
	lastPose = pose
	return raise * raise * (3 - 2 * raise), pose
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
		or now < (readyTimes[name] or 0)
		or (gesture == "Cast" and now < gestureEndsAt)
		or energy() < power.Stats.Energy
		or not getLiveCharacter()
		or isBlocked()
	then
		return
	end
	startGesture("Cast", power.Hand)
	readyTimes[name] = now + power.Stats.Cooldown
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
		if isHandled then
			return
		elseif isCastKey then
			Module:Cast()
		elseif input.KeyCode == Enum.KeyCode.X or input.KeyCode == Enum.KeyCode.DPadUp then
			Module:Cycle(1)
		end
	end)
end

return Module
