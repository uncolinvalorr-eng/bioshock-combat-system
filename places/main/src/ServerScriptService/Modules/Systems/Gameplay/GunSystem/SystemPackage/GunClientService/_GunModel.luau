--!strict
-- The player's own arms and the weapon in them. Forward is -Z.

const GunTypes = require("../GunTypes")
const WeaponPose = require("./_WeaponPose")
const newArm = require("./_Arm")

export type Weapon = {
	Muzzle: Attachment?,
	Spray: ParticleEmitter?,
	Points: WeaponPose.Points,
	-- From the model's own space to where it sits in the right hand.
	Offset: Vector3,
}
export type GunModel = {
	Model: Model,
	LeftHand: BasePart,
	SetWeapon: (gun: GunTypes.GunStats) -> Weapon,
	Pose: (gun: CFrame, pose: WeaponPose.WeaponPose, left: GunTypes.ArmPose) -> (),
}
type Moving = { Part: BasePart, Joint: Motor6D, Rest: CFrame, Size: Vector3, Pivot: CFrame }

const RIGHT_SHOULDER = Vector3.new(1.3, -1.3, 1.2)
const RIGHT_ELBOW = Vector3.new(0.6, -1, 0.3)
const RIGHT_HAND = Vector3.new(0, -0.38, 0.36)
-- A bow's string never gets thinner than this share of its pulled length.
const THINNEST = 0.02

local function join(part0: BasePart, part1: BasePart): Motor6D
	const joint = Instance.new("Motor6D")
	joint.Part0 = part0
	joint.Part1 = part1
	joint.Parent = part0
	return joint
end

local function scaled(cframe: CFrame, scale: number): CFrame
	return cframe.Rotation + cframe.Position * scale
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

local function newSpray(muzzle: Attachment, range: number): ParticleEmitter
	const spray = Instance.new("ParticleEmitter")
	spray.Name = "Spray"
	spray.Texture = "rbxasset://textures/particles/fire_main.dds"
	spray.Lifetime = NumberRange.new(0.35, 0.5)
	spray.Speed = NumberRange.new(range * 1.8, range * 2.1)
	spray.Rate = 70
	spray.SpreadAngle = Vector2.new(4, 4)
	spray.Drag = 1
	spray.Rotation = NumberRange.new(-180, 180)
	spray.RotSpeed = NumberRange.new(-120, 120)
	spray.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(190, 60, 20))
	spray.Brightness = 2
	spray.LightEmission = 0.8
	spray.LightInfluence = 0
	spray.Size = NumberSequence.new(0.08, 2.4)
	spray.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(0.6, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	spray.EmissionDirection = Enum.NormalId.Front
	spray.Enabled = false
	spray.Parent = muzzle
	return spray
end

return function(character: Model, skin: Color3, scale: number): GunModel
	const model = Instance.new("Model")
	model.Name = "ViewModel"
	const root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one * 0.05
	root.Anchored = true
	root.Transparency = 1
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CastShadow = false
	root.Parent = model
	model.PrimaryPart = root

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

	local weaponModel: Model? = nil
	local body: Moving? = nil
	local offset = Vector3.zero
	local moving: { [string]: Moving } = {}

	local function addPart(template: BasePart, part0: BasePart, parent: Model): Moving
		const part = template:Clone()
		part.Size *= scale
		part.Anchored = false
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Massless = true
		const pivot = scaled(template.PivotOffset, scale)
		part.PivotOffset = pivot
		for _, child in part:GetChildren() do
			if child:IsA("Attachment") then
				child.Position *= scale
			end
		end
		part.Parent = parent
		const joint = join(part0, part)
		joint.C1 = pivot
		return {
			Part = part,
			Joint = joint,
			Rest = CFrame.identity,
			Size = part.Size,
			Pivot = pivot,
		}
	end

	local function setWeapon(gun: GunTypes.GunStats): Weapon
		if weaponModel then
			weaponModel:Destroy()
		end
		const newModel = Instance.new("Model")
		newModel.Name = gun.Name
		weaponModel = newModel
		const template = gun.Model:FindFirstChild("Body") :: BasePart
		const origin = template:GetPivot()

		local function getPoint(name: string): Vector3?
			const point = template:FindFirstChild(name)
			return if point and point:IsA("Attachment")
				then origin:PointToObjectSpace(template.CFrame * point.Position)
				else nil
		end
		offset = RIGHT_HAND - (getPoint("RightHand") or Vector3.zero)

		const newBody = addPart(template, root, newModel)
		body = newBody
		moving = {}
		const pivots: { [string]: Vector3 } = {}
		for _, child in gun.Model:GetChildren() do
			if child:IsA("BasePart") and child ~= template then
				const new = addPart(child, newBody.Part, newModel)
				new.Rest = origin:ToObjectSpace(child:GetPivot())
				moving[child.Name] = new
				pivots[child.Name] = new.Rest.Position + offset
			end
		end
		newModel.Parent = model

		const muzzle = newBody.Part:FindFirstChild("Muzzle")
		local spray: ParticleEmitter? = nil
		if muzzle and muzzle:IsA("Attachment") then
			if gun.Attack == "Spray" then
				spray = newSpray(muzzle, gun.Range)
			else
				newFlash(muzzle)
			end
		end
		const left = getPoint("LeftHand")
		return {
			Muzzle = if muzzle and muzzle:IsA("Attachment") then muzzle else nil,
			Spray = spray,
			Points = {
				RightHand = RIGHT_HAND,
				LeftHand = if left then left + offset else nil,
				Pivots = pivots,
			},
			Offset = offset,
		}
	end

	return {
		Model = model,
		LeftHand = leftArm.Hand,
		SetWeapon = setWeapon,
		Pose = function(gun: CFrame, pose: WeaponPose.WeaponPose, left: GunTypes.ArmPose)
			if body then
				body.Joint.C0 = scaled(gun * CFrame.new(offset), scale)
				for name, item in moving do
					const move = pose.Parts[name] or CFrame.identity
					item.Joint.C0 = body.Pivot * scaled(item.Rest * move, scale)
					item.Part.LocalTransparencyModifier = if pose.Hidden == name then 1 else 0
				end
			end
			const bowString = moving.String
			if bowString and body then
				-- It shortens toward the wheels at its front, which stay in place.
				const size = bowString.Size
				const length = size.Z * math.max(THINNEST, pose.Draw)
				if bowString.Part.Size.Z ~= length then
					bowString.Part.Size = Vector3.new(size.X, size.Y, length)
				end
				const front = bowString.Pivot:Inverse() * CFrame.new(0, 0, -size.Z / 2)
				bowString.Joint.C0 = body.Pivot * scaled(bowString.Rest, scale) * front
				bowString.Joint.C1 = CFrame.new(0, 0, -length / 2)
			end
			rightArm.Pose({
				Shoulder = pose.RightShoulder or RIGHT_SHOULDER,
				Hand = gun * RIGHT_HAND,
				Elbow = RIGHT_ELBOW,
				Wrist = CFrame.identity,
			})
			leftArm.Pose(left)
		end,
	}
end
