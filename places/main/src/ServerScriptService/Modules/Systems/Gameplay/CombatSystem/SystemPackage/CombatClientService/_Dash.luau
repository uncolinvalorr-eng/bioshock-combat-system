--!strict

const Debris = game:GetService("Debris")

const SPEED = 55
const DURATION = 0.22
-- Limited so a dash into a corner can't throw the player upward.
const MAX_ACCELERATION = 1500

--[[
	Throws the player the way they walk, or the way they face when standing still.
	Returns false when they can't dash now.
]]
local function dash(humanoid: Humanoid): boolean
	const root = humanoid.RootPart
	const attachment = root and root:FindFirstChild("RootAttachment")
	if not root or not attachment or not attachment:IsA("Attachment") then
		return false
	end
	if humanoid.Health <= 0 or humanoid.FloorMaterial == Enum.Material.Air then
		return false
	end

	const wanted = humanoid.MoveDirection
	const source = if wanted.Magnitude > 0.1 then wanted else root.CFrame.LookVector
	const direction = (source * Vector3.new(1, 0, 1)).Unit

	const push = Instance.new("LinearVelocity")
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	push.PrimaryTangentAxis = Vector3.xAxis
	push.SecondaryTangentAxis = Vector3.zAxis
	push.PlaneVelocity = Vector2.new(direction.X, direction.Z) * SPEED
	push.ForceLimitMode = Enum.ForceLimitMode.Magnitude
	push.MaxForce = root.AssemblyMass * MAX_ACCELERATION
	push.Parent = root
	Debris:AddItem(push, DURATION + 0.1)

	task.delay(DURATION, function()
		push:Destroy()
		const fall = math.min(root.AssemblyLinearVelocity.Y, 0)
		const walk = humanoid.MoveDirection * humanoid.WalkSpeed
		root.AssemblyLinearVelocity = Vector3.new(walk.X, fall, walk.Z)
	end)
	return true
end

return dash
