--!strict

const EnemyTypes = require("../EnemyTypes")

const FLAT = Vector3.new(1, 0, 1)
-- Studs a second, each second. Limited so a wall stops a body without throwing it.
const MAX_ACCELERATION = 600

const TELEGRAPH_COLOR = Color3.fromRGB(230, 50, 40)
const TELEGRAPH_HEIGHT = 0.3
-- The server sees the player's dodge late, by at least this much.
const DODGE_GRACE = 0.1
const MAX_PING_GRACE = 0.2

local Module = {}

--[[
	Adds what moves and turns a root part. It never tips over, and gravity still
	holds it on the floor.
]]
function Module.addMotors(root: BasePart): (LinearVelocity, AlignOrientation)
	-- Without friction, bodies slide around each other and around rocks.
	root.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 100, 100)

	const attachment = Instance.new("Attachment")
	attachment.Parent = root

	const mover = Instance.new("LinearVelocity")
	mover.Attachment0 = attachment
	mover.RelativeTo = Enum.ActuatorRelativeTo.World
	mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	mover.PrimaryTangentAxis = Vector3.xAxis
	mover.SecondaryTangentAxis = Vector3.zAxis
	mover.PlaneVelocity = Vector2.zero
	mover.ForceLimitMode = Enum.ForceLimitMode.Magnitude
	-- Not AssemblyMass, which is infinite while the part is anchored.
	mover.MaxForce = root.Mass * MAX_ACCELERATION
	mover.Parent = root

	const turner = Instance.new("AlignOrientation")
	turner.Mode = Enum.OrientationAlignmentMode.OneAttachment
	turner.Attachment0 = attachment
	turner.MaxTorque = math.huge
	turner.Responsiveness = 30
	turner.CFrame = root.CFrame.Rotation
	turner.Parent = root

	return mover, turner
end

function Module.flatOffset(from: Vector3, to: Vector3): Vector3
	return (to - from) * FLAT
end

function Module.move(enemy: EnemyTypes.Enemy, velocity: Vector3)
	enemy.Mover.PlaneVelocity = Vector2.new(velocity.X, velocity.Z)
end

function Module.stop(enemy: EnemyTypes.Enemy)
	enemy.Mover.PlaneVelocity = Vector2.zero
end

function Module.face(enemy: EnemyTypes.Enemy, offset: Vector3)
	if offset.Magnitude > 0.1 then
		enemy.Turner.CFrame = CFrame.lookAlong(Vector3.zero, offset)
	end
end

-- Tells every client to play a wind-up that lands after this many seconds.
function Module.showAttack(enemy: EnemyTypes.Enemy, attackName: string, windUp: number)
	enemy.Model:SetAttribute("Attack", attackName)
	-- Last, because clients start when this one changes.
	enemy.Model:SetAttribute("StrikeAt", workspace:GetServerTimeNow() + windUp)
end

function Module.getFeet(enemy: EnemyTypes.Enemy): Vector3
	return enemy.Root.Position - Vector3.new(0, enemy.Root.Size.Y / 2, 0)
end

-- Seconds to wait after a telegraph disappears, so a dodge made on time counts.
function Module.getDodgeGrace(owner: Player): number
	return DODGE_GRACE + math.min(owner:GetNetworkPing(), MAX_PING_GRACE)
end

-- The red danger area on the floor. size is its width and length.
function Module.newTelegraph(area: CFrame, size: Vector2): Part
	const part = Instance.new("Part")
	part.Name = "Telegraph"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Color = TELEGRAPH_COLOR
	part.Material = Enum.Material.Neon
	part.Transparency = 0.55
	part.Size = Vector3.new(size.X, TELEGRAPH_HEIGHT, size.Y)
	part.CFrame = area
	return part
end

function Module.newRoundTelegraph(center: Vector3, radius: number): Part
	const part = Module.newTelegraph(CFrame.new(center), Vector2.zero)
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(TELEGRAPH_HEIGHT, radius * 2, radius * 2)
	part.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.pi / 2)
	return part
end

return Module
