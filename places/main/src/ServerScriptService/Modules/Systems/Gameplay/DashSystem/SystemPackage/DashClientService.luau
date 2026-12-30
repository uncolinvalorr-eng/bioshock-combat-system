--!strict

const Debris = game:GetService("Debris")
const Players = game:GetService("Players")
const SoundService = game:GetService("SoundService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const SPEED = 50
const DURATION = 0.2
const COOLDOWN = 1.1
-- Reaches full speed in about a thirtieth of a second.
const MAX_ACCELERATION = 1500
const FLAT = Vector3.new(1, 0, 1)
-- Seconds for the view to widen, and to settle after the dash.
const VIEW_IN = 0.05
const VIEW_OUT = 0.2

const lastDashAt = Vide.source(-math.huge)

local Module = {
	Cooldown = COOLDOWN,
	-- A source for the dash button. It changes only when a dash really starts.
	LastDashAt = lastDashAt,
}

local sound: Sound? = nil
local trySpend: (() -> boolean)? = nil
local startedAt = -math.huge
local side = 0
const blockers: { () -> boolean } = {}

--[[
	Sets what a dash costs. The function takes the cost and returns whether the
	player could pay it.
]]
function Module:SetCost(newTrySpend: () -> boolean)
	trySpend = newTrySpend
end

-- Dashing is refused while any registered function returns true.
function Module:AddBlocker(isBlocked: () -> boolean)
	table.insert(blockers, isBlocked)
end

function Module:SetSound(newSound: Sound)
	newSound.Parent = SoundService
	sound = newSound
end

--[[
	Returns how strongly the view should show the dash, from 0 to 1, and how far
	to the right the dash goes, from -1 to 1.
]]
function Module:GetView(): (number, number)
	const elapsed = os.clock() - startedAt
	if elapsed < DURATION then
		return math.min(elapsed / VIEW_IN, 1), side
	end
	return math.max(1 - (elapsed - DURATION) / VIEW_OUT, 0), side
end

--[[
	Dashes where the player is walking, or backward from standing. Does nothing
	in the air, during the cooldown, or when the cost can't be paid.
]]
function Module:Dash()
	const character = Players.LocalPlayer.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	const root = humanoid and humanoid.RootPart
	const attachment = root and root:FindFirstChild("RootAttachment")
	if not humanoid or not root or not attachment or not attachment:IsA("Attachment") then
		return
	end
	const now = os.clock()
	const isOnGround = humanoid.FloorMaterial ~= Enum.Material.Air
	if now < startedAt + COOLDOWN or humanoid.Health <= 0 or not isOnGround then
		return
	end
	for _, isBlocked in blockers do
		if isBlocked() then
			return
		end
	end
	if trySpend and not trySpend() then
		return
	end
	startedAt = now
	lastDashAt(now)

	const wanted = humanoid.MoveDirection
	const flat = (if wanted.Magnitude > 0.1 then wanted else -root.CFrame.LookVector) * FLAT
	const direction = flat.Unit
	side = direction:Dot(workspace.CurrentCamera.CFrame.RightVector)

	-- Sets the speed itself, so every avatar goes equally far. A force would move
	-- a heavy one less.
	const push = Instance.new("LinearVelocity")
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	push.PrimaryTangentAxis = Vector3.xAxis
	push.SecondaryTangentAxis = Vector3.zAxis
	push.PlaneVelocity = Vector2.new(direction.X, direction.Z) * SPEED
	-- With no limit it presses into a corner until the wall throws the player.
	push.ForceLimitMode = Enum.ForceLimitMode.Magnitude
	push.MaxForce = root.AssemblyMass * MAX_ACCELERATION
	push.Parent = root
	Debris:AddItem(push, DURATION + 0.1)
	if sound then
		sound:Play()
	end

	task.delay(DURATION, function()
		push:Destroy()
		-- Without this the leftover speed keeps the player sliding.
		const walk = humanoid.MoveDirection * humanoid.WalkSpeed
		root.AssemblyLinearVelocity =
			Vector3.new(walk.X, math.min(root.AssemblyLinearVelocity.Y, 0), walk.Z)
	end)
end

function Module:Start()
	UserInputService.InputBegan:Connect(function(input: InputObject, isHandled: boolean)
		const isDashKey = input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonB
		if isDashKey and not isHandled then
			Module:Dash()
		end
	end)
end

return Module
