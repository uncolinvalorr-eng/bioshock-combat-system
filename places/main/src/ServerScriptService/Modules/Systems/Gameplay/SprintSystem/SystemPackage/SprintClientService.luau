--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const WALK_SPEED = 16
const SPRINT_SPEED = 22
const MAX_STAMINA = 100
-- Per second.
const DRAIN = 25
const REFILL = 15

const stamina = Vide.source(MAX_STAMINA)
const isSprintOn = Vide.source(false)

local Module = {
	Stamina = stamina,
	MaxStamina = MAX_STAMINA,
	IsSprintOn = isSprintOn,
}

const blockers: { () -> boolean } = {}
const holds: { () -> boolean } = {}

-- Sprinting stops while any registered function returns true.
function Module:AddBlocker(isBlocked: () -> boolean)
	table.insert(blockers, isBlocked)
end

-- The player can't walk at all while any registered function returns true.
function Module:AddHold(isHeld: () -> boolean)
	table.insert(holds, isHeld)
end

--[[
	Turns sprinting on or off, for a button that is tapped instead of held.
]]
function Module:ToggleSprint()
	isSprintOn(not isSprintOn())
end

--[[
	Takes stamina for a move. Takes nothing and returns false when there is too
	little.
]]
function Module:TrySpend(amount: number): boolean
	if stamina() < amount then
		return false
	end
	stamina(stamina() - amount)
	return true
end

local function isAnyTrue(checks: { () -> boolean }): boolean
	for _, check in checks do
		if check() then
			return true
		end
	end
	return false
end

local function step(deltaTime: number)
	const character = Players.LocalPlayer.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	-- Running out ends the sprint. Otherwise each frame would refill a sliver and
	-- spend it, and the speed would flicker.
	if stamina() <= 0 then
		isSprintOn(false)
	end
	const isHeld = isAnyTrue(holds)
	const isSprinting = isSprintOn()
		and humanoid.MoveDirection.Magnitude > 0.1
		and not isHeld
		and not isAnyTrue(blockers)
	if isHeld then
		humanoid.WalkSpeed = 0
	else
		humanoid.WalkSpeed = if isSprinting then SPRINT_SPEED else WALK_SPEED
	end
	const change = if isSprinting then -DRAIN else REFILL
	stamina(math.clamp(stamina() + change * deltaTime, 0, MAX_STAMINA))
end

local function isSprintKey(input: InputObject): boolean
	return input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonL3
end

function Module:Start()
	UserInputService.InputBegan:Connect(function(input: InputObject, isHandled: boolean)
		if isSprintKey(input) and not isHandled then
			isSprintOn(true)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if isSprintKey(input) then
			isSprintOn(false)
		end
	end)
	RunService.PreSimulation:Connect(step)
end

return Module
