--!strict
-- Flies the bullets and bolts the player sees. The hit is already decided when
-- one leaves, so these are only for looks.

const RunService = game:GetService("RunService")

type Flying = {
	Model: BasePart,
	From: Vector3,
	Way: Vector3,
	Length: number,
	Speed: number,
	StartedAt: number,
	OnArrive: (part: BasePart) -> (),
}

-- Slower than a real bullet, so that it can be seen crossing a room.
const BULLET_SPEED = 260
const BOLT_SPEED = 170
const BULLET_SIZE = 0.13
const BULLET_LENGTH = 0.5
const TAIL_LENGTH = 1.4
const STICK_DEPTH = 0.35

const flying: { Flying } = {}
local isRunning = false

local function setUp(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

local function addMesh(part: BasePart, meshType: Enum.MeshType)
	const mesh = Instance.new("SpecialMesh")
	mesh.MeshType = meshType
	mesh.Parent = part
end

-- A brass bullet with a short glow behind it.
local function newBullet(): BasePart
	const bullet = Instance.new("Part")
	bullet.Name = "Bullet"
	bullet.Size = Vector3.new(BULLET_SIZE, BULLET_SIZE, BULLET_LENGTH)
	bullet.Material = Enum.Material.Neon
	bullet.Color = Color3.fromRGB(255, 150, 60)
	setUp(bullet)
	addMesh(bullet, Enum.MeshType.Sphere)

	const front = Instance.new("Attachment")
	front.Parent = bullet
	const back = Instance.new("Attachment")
	back.Position = Vector3.new(0, 0, TAIL_LENGTH)
	back.Parent = bullet
	const tail = Instance.new("Beam")
	tail.Attachment0 = front
	tail.Attachment1 = back
	tail.Width0 = BULLET_SIZE * 0.8
	tail.Width1 = 0
	tail.FaceCamera = true
	tail.Segments = 1
	tail.LightEmission = 1
	tail.LightInfluence = 0
	tail.Color = ColorSequence.new(Color3.fromRGB(255, 170, 70))
	tail.Transparency = NumberSequence.new(0.4, 1)
	tail.Parent = bullet
	return bullet
end

local function step()
	const now = os.clock()
	for index = #flying, 1, -1 do
		const item = flying[index]
		const gone = (now - item.StartedAt) * item.Speed
		if gone < item.Length then
			const position = item.From + item.Way * gone
			item.Model.CFrame = CFrame.lookAlong(position, item.Way)
		else
			table.remove(flying, index)
			item.OnArrive(item.Model)
		end
	end
end

local function launch(item: Flying, parent: Instance)
	if not isRunning then
		isRunning = true
		RunService.PreRender:Connect(step)
	end
	item.Model.CFrame = CFrame.lookAlong(item.From, item.Way)
	item.Model.Parent = parent
	table.insert(flying, item)
end

local Module = {}

-- `onArrive` runs when the bullet gets there, or at once when the barrel is
-- already past that point.
function Module.fireBullet(
	from: Vector3,
	to: Vector3,
	aim: Vector3,
	parent: Instance,
	onArrive: () -> ()
)
	const away = to - from
	if away:Dot(aim) <= BULLET_LENGTH then
		onArrive()
		return
	end
	launch({
		Model = newBullet(),
		From = from,
		Way = away.Unit,
		Length = away.Magnitude,
		Speed = BULLET_SPEED,
		StartedAt = os.clock(),
		OnArrive = function(part: BasePart)
			part:Destroy()
			onArrive()
		end,
	}, parent)
end

--[[
	Flies a copy of `template`. It stays stuck in what it hit for `stuckTime`
	seconds, or goes away at once when that is 0.
]]
function Module.fireBolt(
	template: BasePart,
	from: Vector3,
	to: Vector3,
	aim: Vector3,
	parent: Instance,
	stuckTime: number
)
	const bolt = template:Clone()
	setUp(bolt)
	bolt.PivotOffset = CFrame.identity
	local start = from
	-- Against a wall the bolt starts in it.
	if (to - from):Dot(aim) <= 0 then
		start = to - aim * 0.1
	end
	const away = to - start
	const way = away.Unit
	launch({
		Model = bolt,
		From = start,
		Way = way,
		Length = away.Magnitude,
		Speed = BOLT_SPEED,
		StartedAt = os.clock(),
		OnArrive = function(part: BasePart)
			if stuckTime <= 0 then
				part:Destroy()
				return
			end
			part.CFrame = CFrame.lookAlong(to - way * (part.Size.Z / 2 - STICK_DEPTH), way)
			task.delay(stuckTime, part.Destroy, part)
		end,
	}, parent)
end

return Module
