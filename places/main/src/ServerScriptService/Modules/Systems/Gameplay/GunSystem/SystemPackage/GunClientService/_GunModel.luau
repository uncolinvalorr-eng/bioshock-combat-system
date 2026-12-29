--!strict
-- The player's own arms and a machine gun built from plain parts. Forward is -Z.

const GunTypes = require("../GunTypes")
const newArm = require("./_Arm")

export type GunModel = {
	Model: Model,
	Muzzle: Attachment,
	LeftHand: BasePart,
	Pose: (gun: CFrame, magazine: CFrame, left: GunTypes.ArmPose) -> (),
}

const DARK = Color3.fromRGB(92, 96, 102)
const BRASS = Color3.fromRGB(158, 118, 62)
const WOOD = Color3.fromRGB(88, 54, 34)
const RIGHT_SHOULDER = Vector3.new(1.3, -1.3, 1.2)
const RIGHT_ELBOW = Vector3.new(0.6, -1, 0.3)
const RIGHT_HAND = Vector3.new(0, -0.38, 0.36)

local function newPart(name: string, size: Vector3, material: Enum.Material, color: Color3): Part
	const part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Material = material
	part.Color = color
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	return part
end

local function join(part0: BasePart, part1: BasePart, offset: CFrame): Motor6D
	const joint = Instance.new("Motor6D")
	joint.Part0 = part0
	joint.Part1 = part1
	joint.C0 = offset
	joint.Parent = part0
	return joint
end

local function newFlash(muzzle: Attachment)
	const flash = Instance.new("ParticleEmitter")
	flash.Name = "Flash"
	flash.Texture = "rbxasset://textures/particles/explosion01_implosion_main.dds"
	flash.Lifetime = NumberRange.new(0.04, 0.06)
	flash.Speed = NumberRange.new(0)
	flash.Rotation = NumberRange.new(-180, 180)
	flash.Color = ColorSequence.new(Color3.fromRGB(255, 200, 120))
	flash.Brightness = 5
	flash.LightEmission = 1
	flash.LightInfluence = 0
	flash.Size = NumberSequence.new(0.6, 0.8)
	flash.Transparency = NumberSequence.new(0, 0.3)
	flash.LockedToPart = true
	flash.EmissionDirection = Enum.NormalId.Front
	flash.Enabled = false
	flash:SetAttribute("EmitCount", 1)
	flash.Parent = muzzle

	const smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Lifetime = NumberRange.new(0.4, 0.7)
	smoke.Speed = NumberRange.new(2, 4)
	smoke.SpreadAngle = Vector2.new(15, 15)
	smoke.Rotation = NumberRange.new(-180, 180)
	smoke.RotSpeed = NumberRange.new(-45, 45)
	smoke.Color = ColorSequence.new(Color3.fromRGB(120, 120, 120))
	smoke.LightInfluence = 1
	smoke.Size = NumberSequence.new(0.2, 1)
	smoke.Transparency = NumberSequence.new(0.7, 1)
	smoke.EmissionDirection = Enum.NormalId.Front
	smoke.Enabled = false
	smoke:SetAttribute("EmitCount", 2)
	smoke.Parent = muzzle

	const light = Instance.new("PointLight")
	light.Enabled = false
	light.Brightness = 2
	light.Range = 12
	light.Color = Color3.fromRGB(255, 200, 120)
	light.Parent = muzzle
end

return function(character: Model, skin: Color3, scale: number): GunModel
	const model = Instance.new("Model")
	model.Name = "ViewModel"
	const root = newPart("Root", Vector3.one * 0.1, Enum.Material.SmoothPlastic, DARK)
	root.Anchored = true
	root.Transparency = 1
	root.Parent = model
	model.PrimaryPart = root

	const receiver = newPart("Receiver", Vector3.new(0.22, 0.26, 1.1), Enum.Material.Metal, DARK)
	receiver.Parent = model
	const gunJoint = join(root, receiver, CFrame.identity)

	local function add(
		name: string,
		size: Vector3,
		offset: CFrame,
		material: Enum.Material,
		color: Color3,
		isTube: boolean?
	)
		const part = newPart(name, size, material, color)
		if isTube then
			part.Shape = Enum.PartType.Cylinder
		end
		part.Parent = model
		join(receiver, part, offset)
	end
	-- A cylinder's length runs along X, so turn it to face forward.
	const forward = CFrame.Angles(0, math.pi / 2, 0)
	const metal = Enum.Material.Metal
	add(
		"Barrel",
		Vector3.new(0.9, 0.12, 0.12),
		CFrame.new(0, 0.05, -0.97) * forward,
		metal,
		DARK,
		true
	)
	add(
		"Shroud",
		Vector3.new(0.45, 0.2, 0.2),
		CFrame.new(0, 0.05, -0.76) * forward,
		metal,
		BRASS,
		true
	)
	add(
		"MuzzleRing",
		Vector3.new(0.1, 0.17, 0.17),
		CFrame.new(0, 0.05, -1.35) * forward,
		metal,
		BRASS,
		true
	)
	add("FrontSight", Vector3.new(0.02, 0.12, 0.04), CFrame.new(0, 0.17, -1.28), metal, DARK)
	add(
		"RearSightLeft",
		Vector3.new(0.02, 0.09, 0.04),
		CFrame.new(-0.04, 0.195, 0.35),
		metal,
		BRASS
	)
	add(
		"RearSightRight",
		Vector3.new(0.02, 0.09, 0.04),
		CFrame.new(0.04, 0.195, 0.35),
		metal,
		BRASS
	)
	add("Band", Vector3.new(0.24, 0.05, 0.9), CFrame.new(0, 0.02, 0), metal, BRASS)
	add(
		"Handguard",
		Vector3.new(0.19, 0.18, 0.5),
		CFrame.new(0, -0.13, -0.77),
		Enum.Material.Wood,
		WOOD
	)
	add(
		"Grip",
		Vector3.new(0.16, 0.42, 0.2),
		CFrame.new(0, -0.32, 0.3) * CFrame.Angles(0.3, 0, 0),
		Enum.Material.Wood,
		WOOD
	)
	add(
		"Stock",
		Vector3.new(0.15, 0.26, 0.7),
		CFrame.new(0, -0.07, 0.88) * CFrame.Angles(-0.12, 0, 0),
		Enum.Material.Wood,
		WOOD
	)

	add(
		"TopTube",
		Vector3.new(1.06, 0.2, 0.2),
		CFrame.new(0, 0.08, -0.01) * forward,
		metal,
		DARK,
		true
	)
	add(
		"Port",
		Vector3.new(0.02, 0.09, 0.26),
		CFrame.new(0.108, 0.07, -0.12),
		metal,
		Color3.fromRGB(24, 24, 26)
	)
	add("Bolt", Vector3.new(0.12, 0.05, 0.05), CFrame.new(0.15, 0.07, 0.1), metal, BRASS, true)
	add("GuardBottom", Vector3.new(0.05, 0.03, 0.26), CFrame.new(0, -0.27, 0.1), metal, DARK)
	add("GuardFront", Vector3.new(0.05, 0.14, 0.03), CFrame.new(0, -0.195, -0.02), metal, DARK)
	add(
		"Trigger",
		Vector3.new(0.03, 0.09, 0.03),
		CFrame.new(0, -0.17, 0.1) * CFrame.Angles(-0.3, 0, 0),
		metal,
		BRASS
	)
	for ring = 0, 3 do
		add(
			"Fin",
			Vector3.new(0.03, 0.17, 0.17),
			CFrame.new(0, 0.05, -1.03 - ring * 0.07) * forward,
			metal,
			DARK,
			true
		)
	end
	add("Butt", Vector3.new(0.16, 0.34, 0.05), CFrame.new(0, -0.115, 1.245), metal, BRASS)

	const magazine = newPart("Magazine", Vector3.new(0.13, 0.55, 0.22), metal, DARK)
	magazine.Parent = model
	const magazineJoint = join(receiver, magazine, CFrame.identity)

	const muzzle = Instance.new("Attachment")
	muzzle.Name = "Muzzle"
	muzzle.Position = Vector3.new(0, 0.05, -1.42)
	muzzle.Parent = receiver
	newFlash(muzzle)

	model:ScaleTo(scale)

	-- A Humanoid is what draws the player's shirt on the arms.
	const arms = Instance.new("Model")
	arms.Name = "Arms"
	const humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.RequiresNeck = false
	humanoid.EvaluateStateMachine = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.Parent = arms
	for _, child in character:GetChildren() do
		if child:IsA("Shirt") or child:IsA("BodyColors") then
			const copy: Instance = (child :: Instance):Clone()
			copy.Parent = arms
		end
	end
	const rightArm = newArm("Right", character, root, arms, skin, scale)
	const leftArm = newArm("Left", character, root, arms, skin, scale)
	arms.Parent = model

	local function place(joint: Motor6D, cframe: CFrame)
		joint.C0 = cframe.Rotation + cframe.Position * scale
	end

	return {
		Model = model,
		Muzzle = muzzle,
		LeftHand = leftArm.Hand,
		Pose = function(gun: CFrame, magazineOffset: CFrame, left: GunTypes.ArmPose)
			place(gunJoint, gun)
			place(magazineJoint, CFrame.new(0, -0.38, -0.15) * magazineOffset)
			rightArm.Pose({
				Shoulder = RIGHT_SHOULDER,
				Hand = gun * RIGHT_HAND,
				Elbow = RIGHT_ELBOW,
				Wrist = CFrame.identity,
			})
			leftArm.Pose(left)
		end,
	}
end
