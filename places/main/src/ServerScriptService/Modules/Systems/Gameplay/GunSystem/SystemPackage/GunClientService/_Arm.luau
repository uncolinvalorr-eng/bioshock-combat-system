--!strict
-- One of the player's own R15 arms, copied from their character for the
-- first-person view. It bends at the rig's shoulder, elbow, and wrist.

const GunTypes = require("../GunTypes")

export type Side = "Left" | "Right"
export type Arm = {
	Hand: BasePart,
	Pose: (pose: GunTypes.ArmPose) -> (),
}
type Limb = { Part: BasePart, Top: Vector3, Bottom: Vector3 }

-- Every avatar's arm is fitted to this length, so the poses suit all of them.
const LENGTH = 1.05
-- Never quite straight, so it keeps a bend at the elbow.
const STRETCH = 0.97
const DEFAULT_SIZES = {
	UpperArm = Vector3.new(1, 1.17, 1),
	LowerArm = Vector3.new(1, 1.05, 1),
	Hand = Vector3.new(1, 0.3, 1),
}

local function getJoint(part: BasePart?, name: string): Vector3?
	const attachment = part and part:FindFirstChild(name)
	return if attachment and attachment:IsA("Attachment") then attachment.Position else nil
end

-- Copies a limb with only what changes how it looks.
local function copyPart(source: BasePart?, size: Vector3, skin: Color3): BasePart
	local part: BasePart
	if source then
		part = source:Clone()
		for _, child in part:GetChildren() do
			if not (child:IsA("SurfaceAppearance") or child:IsA("DataModelMesh")) then
				child:Destroy()
			end
		end
	else
		part = Instance.new("Part")
		part.Size = size
		part.Color = skin
		part.Material = Enum.Material.SmoothPlastic
	end
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	-- The camera hides the real arms in first person, and the copy starts hidden.
	part.LocalTransparencyModifier = 0
	return part
end

local function getLimb(
	character: Model,
	name: string,
	size: Vector3,
	joints: { Top: string, Bottom: string? },
	skin: Color3
): Limb
	const found = character:FindFirstChild(name)
	const source = if found and found:IsA("BasePart") then found else nil
	const half = Vector3.yAxis * (if source then source.Size.Y else size.Y) / 2
	return {
		Part = copyPart(source, size, skin),
		Top = getJoint(source, joints.Top) or half,
		Bottom = (if joints.Bottom then getJoint(source, joints.Bottom) else nil) or -half,
	}
end

local function join(name: string, part0: BasePart, part1: BasePart, top: Vector3): Motor6D
	const motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = part0
	motor.Part1 = part1
	motor.C1 = CFrame.new(top)
	motor.Parent = part1
	return motor
end

-- Turns a limb so its length runs from `top` to `bottom` and its back faces
-- `back`, the way the elbow points.
local function turnLimb(top: Vector3, bottom: Vector3, back: Vector3): CFrame
	const up = (top - bottom).Unit
	const behind = (back - up * back:Dot(up)).Unit
	return CFrame.fromMatrix(Vector3.zero, up:Cross(behind), up, behind)
end

--[[
	Copies an arm of `character` into `model` and hangs it from `root`. Everything
	is built `scale` times its size.
]]
local function newArm(
	side: Side,
	character: Model,
	root: BasePart,
	model: Model,
	skin: Color3,
	scale: number
): Arm
	const upper = getLimb(
		character,
		side .. "UpperArm",
		DEFAULT_SIZES.UpperArm,
		{ Top = side .. "ShoulderRigAttachment", Bottom = side .. "ElbowRigAttachment" },
		skin
	)
	const lower = getLimb(
		character,
		side .. "LowerArm",
		DEFAULT_SIZES.LowerArm,
		{ Top = side .. "ElbowRigAttachment", Bottom = side .. "WristRigAttachment" },
		skin
	)
	const hand = getLimb(
		character,
		side .. "Hand",
		DEFAULT_SIZES.Hand,
		{ Top = side .. "WristRigAttachment" },
		skin
	)

	local upperLength = upper.Top.Y - upper.Bottom.Y
	local lowerLength = lower.Top.Y - lower.Bottom.Y + hand.Top.Y
	const fit = LENGTH / (upperLength + lowerLength)
	upperLength *= fit
	lowerLength *= fit
	const size = fit * scale
	for _, limb in { upper, lower, hand } do
		limb.Part.Size *= size
		limb.Part.Parent = model
	end

	-- The rig's shoulder is on the inner side of the arm. Hanging the arm from
	-- its middle keeps the elbow in line with it.
	const shoulder = join(side .. "Shoulder", root, upper.Part, Vector3.yAxis * upper.Top.Y * size)
	const elbow = join(side .. "Elbow", upper.Part, lower.Part, lower.Top * size)
	const wrist = join(side .. "Wrist", lower.Part, hand.Part, hand.Top * size)

	return {
		Hand = hand.Part,
		Pose = function(pose: GunTypes.ArmPose)
			-- The shoulder is out of view, so it comes along when the hand is too
			-- far from it.
			const away = pose.Hand - pose.Shoulder
			const direction = away.Unit
			const distance = math.clamp(
				away.Magnitude,
				math.abs(upperLength - lowerLength) + 0.05,
				(upperLength + lowerLength) * STRETCH
			)
			const from = pose.Hand - direction * distance
			const along = (distance ^ 2 + upperLength ^ 2 - lowerLength ^ 2) / (2 * distance)
			const out = math.sqrt(math.max(0, upperLength ^ 2 - along ^ 2))
			const back = (pose.Elbow - direction * pose.Elbow:Dot(direction)).Unit
			const bend = from + direction * along + back * out

			const upperTurn = turnLimb(from, bend, back)
			const lowerTurn = turnLimb(bend, pose.Hand, back)
			shoulder.C0 = CFrame.new(from * scale) * upperTurn
			elbow.C0 = CFrame.new(upper.Bottom * size) * upperTurn:Inverse() * lowerTurn
			wrist.C0 = CFrame.new(lower.Bottom * size) * pose.Wrist
		end,
	}
end

return newArm
