--!strict

const CollectionService = game:GetService("CollectionService")
const RunService = game:GetService("RunService")

const CREATURE_TAG = "Creature"
-- Past this many studs from the camera's focus, a creature holds still.
const ANIMATE_DISTANCE = 110
const FULL_STRIDE_SPEED = 12
const STRIKE_TIME = 0.12
const RECOVER_TIME = 0.35
const FLASH_COLOR = Color3.fromRGB(255, 236, 130)

-- Angles are in radians, at the top of the wind-up. Positive lifts or leans back.
type Attack = {
	Lean: number,
	Arms: number,
	FrontLegs: number,
	Shake: number,
	IsFlashing: boolean,
}

const attacks: { [string]: Attack? } = {
	Swing = { Lean = 0.2, Arms = 2.3, FrontLegs = 0, Shake = 0, IsFlashing = true },
	Spit = { Lean = 0.35, Arms = 0, FrontLegs = 0, Shake = 0, IsFlashing = true },
	Fuse = { Lean = 0, Arms = 0, FrontLegs = 0, Shake = 0.16, IsFlashing = true },
	Smash = { Lean = 0.2, Arms = 2.8, FrontLegs = 0, Shake = 0, IsFlashing = false },
	Swipe = { Lean = 0.14, Arms = 0, FrontLegs = 0.9, Shake = 0, IsFlashing = false },
	Charge = { Lean = -0.1, Arms = 0, FrontLegs = -0.35, Shake = 0.02, IsFlashing = false },
	Slam = { Lean = 0.3, Arms = 0, FrontLegs = 1.3, Shake = 0, IsFlashing = false },
	Awaken = { Lean = 0.25, Arms = 0, FrontLegs = 0.5, Shake = 0.05, IsFlashing = false },
}

type Creature = {
	Model: Model,
	Root: BasePart,
	Joints: { [string]: Motor6D },
	LastPosition: Vector3,
	-- Smoothed, because the server moves creatures in small steps.
	Speed: number,
	Stride: number,
	Attack: Attack?,
	StartedAt: number,
	StrikeAt: number,
	Flash: Highlight?,
}

const creatures: { [Instance]: Creature? } = {}

local function endFlash(creature: Creature)
	if creature.Flash then
		creature.Flash:Destroy()
		creature.Flash = nil
	end
end

local function beginAttack(creature: Creature)
	const strikeAt = creature.Model:GetAttribute("StrikeAt")
	const attack = attacks[tostring(creature.Model:GetAttribute("Attack"))]
	endFlash(creature)
	creature.Attack = attack
	if not attack or typeof(strikeAt) ~= "number" then
		return
	end
	creature.StartedAt = workspace:GetServerTimeNow()
	creature.StrikeAt = strikeAt
	if attack.IsFlashing then
		const flash = Instance.new("Highlight")
		flash.FillColor = FLASH_COLOR
		flash.FillTransparency = 0.55
		flash.OutlineTransparency = 1
		flash.DepthMode = Enum.HighlightDepthMode.Occluded
		flash.Parent = creature.Model
		creature.Flash = flash
	end
end

local function add(instance: Instance)
	if not instance:IsA("Model") or not instance:IsDescendantOf(workspace) then
		return
	end
	const root = instance.PrimaryPart
	if not root then
		return
	end
	const joints: { [string]: Motor6D } = {}
	for _, descendant in instance:GetDescendants() do
		if descendant:IsA("Motor6D") then
			joints[descendant.Name] = descendant
		end
	end
	const creature: Creature = {
		Model = instance,
		Root = root,
		Joints = joints,
		LastPosition = root.Position,
		Speed = 0,
		-- So that a pack doesn't step in time.
		Stride = math.random() * 2 * math.pi,
		StartedAt = 0,
		StrikeAt = 0,
	}
	creatures[instance] = creature
	instance:GetAttributeChangedSignal("StrikeAt"):Connect(function()
		beginAttack(creature)
	end)
end

-- 1 at the top of the wind-up, below 0 as the blow lands, and then back to 0.
local function getSwing(creature: Creature, now: number): number
	if now < creature.StrikeAt then
		const length = math.max(creature.StrikeAt - creature.StartedAt, 0.05)
		const progress = math.clamp((now - creature.StartedAt) / length, 0, 1)
		return 1 - (1 - progress) ^ 3
	end
	const since = now - creature.StrikeAt
	if since < STRIKE_TIME then
		return 1 - 1.35 * since / STRIKE_TIME
	end
	return -0.35 * math.clamp(1 - (since - STRIKE_TIME) / RECOVER_TIME, 0, 1)
end

local function turn(creature: Creature, jointName: string, angle: number, roll: number)
	const joint = creature.Joints[jointName]
	if joint then
		joint.Transform = CFrame.Angles(angle, 0, roll)
	end
end

local function animate(creature: Creature, now: number, deltaTime: number)
	const position = creature.Root.Position
	const moved = (position - creature.LastPosition) * Vector3.new(1, 0, 1)
	creature.LastPosition = position
	const speed = if deltaTime > 0 then moved.Magnitude / deltaTime else 0
	creature.Speed += (math.min(speed, 40) - creature.Speed) * math.min(deltaTime * 10, 1)
	-- Longer legs take slower steps.
	creature.Stride += creature.Speed * deltaTime * 4 / creature.Root.Size.Y

	const walk = math.clamp(creature.Speed / FULL_STRIDE_SPEED, 0, 1)
	const step = math.sin(creature.Stride) * walk * 0.7
	const breath = math.sin(now * 2.2 + creature.Root.Size.X) * 0.025

	local lean, arms, frontLegs, shake, swing = 0, 0, 0, 0, 0
	const attack = creature.Attack
	if attack then
		swing = getSwing(creature, now)
		lean = attack.Lean * swing
		arms = attack.Arms * swing
		frontLegs = attack.FrontLegs * swing
		if now < creature.StrikeAt then
			shake = math.sin(now * 60) * attack.Shake * swing
		else
			endFlash(creature)
			if now > creature.StrikeAt + STRIKE_TIME + RECOVER_TIME then
				creature.Attack = nil
			end
		end
	end

	const sway = math.sin(creature.Stride) * walk * 0.05
	turn(creature, "Body", lean + breath, sway + shake)
	turn(creature, "Head", lean * 0.5 - breath * 2, -sway)
	turn(creature, "Jaw", -0.5 * math.abs(swing), 0)
	turn(creature, "Cap", lean * 0.6 + breath * 2, -sway * 2)
	turn(creature, "LeftArm", arms - step, 0)
	turn(creature, "RightArm", arms + step, 0)
	turn(creature, "LeftLeg", step, 0)
	turn(creature, "RightLeg", -step, 0)
	turn(creature, "LeftFrontLeg", frontLegs * 0.5 + step, 0)
	turn(creature, "RightFrontLeg", frontLegs - step, 0)
	turn(creature, "LeftBackLeg", -step, 0)
	turn(creature, "RightBackLeg", step, 0)
end

local function update(_time: number, deltaTime: number)
	const focus = workspace.CurrentCamera.Focus.Position
	const now = workspace:GetServerTimeNow()
	for _, creature in creatures do
		if creature and (creature.Root.Position - focus).Magnitude < ANIMATE_DISTANCE then
			animate(creature, now, deltaTime)
		end
	end
end

local Module = {}

function Module:Start()
	CollectionService:GetInstanceAddedSignal(CREATURE_TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(CREATURE_TAG):Connect(function(instance: Instance)
		creatures[instance] = nil
	end)
	for _, instance in CollectionService:GetTagged(CREATURE_TAG) do
		add(instance)
	end
	RunService.Stepped:Connect(update)
end

return Module
