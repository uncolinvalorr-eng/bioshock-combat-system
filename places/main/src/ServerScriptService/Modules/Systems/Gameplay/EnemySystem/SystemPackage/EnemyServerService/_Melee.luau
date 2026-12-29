--!strict
const Debris = game:GetService("Debris")

-- The eyes of a standard R15 avatar are about this far above its root part.
const EYE_OFFSET = Vector3.new(0, 1.5, 0)

local function findTargets(attacker: Model, aim: Vector3, boxSize: Vector3): { Model }
	const attackerHumanoid = attacker:FindFirstChildOfClass("Humanoid")
	const root = attackerHumanoid and attackerHumanoid.RootPart
	if not root then
		return {}
	end

	const overlap = OverlapParams.new()
	overlap.ExcludeInstances = { attacker }
	-- The box starts at the attacker's eyes, so nobody behind them is hit.
	const eyes = root.Position + EYE_OFFSET
	const boxCFrame = CFrame.lookAlong(eyes, aim) * CFrame.new(0, 0, -boxSize.Z / 2)

	local seen: { [Model]: boolean } = {}
	local targets: { Model } = {}
	for _, part in workspace:GetPartBoundsInBox(boxCFrame, boxSize, overlap) do
		const character = part:FindFirstAncestorOfClass("Model")
		if not character or seen[character] then
			continue
		end
		seen[character] = true

		const humanoid = character:FindFirstChildOfClass("Humanoid")
		const targetRoot = humanoid and humanoid.RootPart
		if not humanoid or humanoid.Health <= 0 or not targetRoot then
			continue
		end

		const wallCheck = RaycastParams.new()
		wallCheck.FilterType = Enum.RaycastFilterType.Exclude
		wallCheck.FilterDescendantsInstances = { attacker, character }
		wallCheck.RespectCanCollide = true
		const toTarget = targetRoot.Position - eyes
		if not workspace:Raycast(eyes, toTarget, wallCheck) then
			table.insert(targets, character)
		end
	end
	return targets
end

local function pushAway(
	attackerRoot: BasePart,
	targetRoot: BasePart,
	speed: number,
	duration: number
)
	const attachment = targetRoot:FindFirstChild("RootAttachment")
	const offset = targetRoot.Position - attackerRoot.Position
	const flat = Vector3.new(offset.X, 0, offset.Z)
	if not attachment or not attachment:IsA("Attachment") or flat.Magnitude < 0.01 then
		return
	end
	const direction = flat.Unit

	const push = Instance.new("LinearVelocity")
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	push.PrimaryTangentAxis = Vector3.xAxis
	push.SecondaryTangentAxis = Vector3.zAxis
	push.PlaneVelocity = Vector2.new(direction.X, direction.Z) * speed
	push.ForceLimitsEnabled = false
	push.Parent = targetRoot
	Debris:AddItem(push, duration)
end

return {
	findTargets = findTargets,
	pushAway = pushAway,
}
