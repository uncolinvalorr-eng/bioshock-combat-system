--!strict

const CollectionService = game:GetService("CollectionService")
const RunService = game:GetService("RunService")

const ENEMY_TAG = "Enemy"
const RAISE_ANGLE = math.rad(165)
const TREMBLE_ANGLE = math.rad(14)
const TREMBLE_SPEED = 18
const POSED = { "Head", "LeftUpperArm", "RightUpperArm", "UpperTorso" }

type Turn = { Base: CFrame, Result: CFrame }

local Module = {}

const raised: { [Instance]: number } = {}
-- Each enemy's last turn for each part it poses.
const turns: { [Instance]: { [string]: Turn? }? } = {}
local noticeSound: Sound? = nil

--[[
	Sets the sound an enemy makes when it first sees a player.
]]
function Module:SetNoticeSound(sound: Sound)
	noticeSound = sound
end

local function playNotice(enemy: Model)
	const root = enemy:FindFirstChild("HumanoidRootPart")
	if not noticeSound or not root then
		return
	end
	const sound = noticeSound:Clone()
	sound.PlaybackSpeed *= 0.9 + 0.2 * math.random()
	sound.Parent = root
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
end

--[[
	Runs the first function for every enemy now and later, and the second when it
	is gone.
]]
function Module:ObserveEnemies(onAdded: (enemy: Model) -> (), onRemoved: (enemy: Model) -> ())
	local function add(instance: Instance)
		if instance:IsA("Model") then
			onAdded(instance)
		end
	end
	CollectionService:GetInstanceAddedSignal(ENEMY_TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(ENEMY_TAG):Connect(function(instance)
		if instance:IsA("Model") then
			onRemoved(instance)
		end
	end)
	for _, instance in CollectionService:GetTagged(ENEMY_TAG) do
		task.spawn(add, instance)
	end
end

--[[
	Turns a joint on top of its animation. A joint that no animation is moving
	keeps last frame's turn, so adding to it every frame would twist it further
	and further. This remembers its own turn and takes that off first.
]]
local function turnJoint(enemy: Instance, partName: string, turn: CFrame)
	const part = enemy:FindFirstChild(partName)
	const joint = part and part:FindFirstChildWhichIsA("AnimationConstraint")
	if not joint then
		return
	end
	const enemyTurns = turns[enemy] or {}
	turns[enemy] = enemyTurns
	const last = enemyTurns[partName]
	const current = joint.Transform
	const base = if last and current:FuzzyEq(last.Result, 1e-4) then last.Base else current
	joint.Transform = base * turn
	enemyTurns[partName] = { Base = base, Result = joint.Transform }
end

-- Raises an arm before a hit, so the player can see the attack coming, and
-- shakes a stunned enemy, each part in its own way.
local function poseEnemies(deltaTime: number)
	const now = os.clock() * TREMBLE_SPEED
	for _, enemy in CollectionService:GetTagged(ENEMY_TAG) do
		const target = if enemy:GetAttribute("IsWinding") then 1 else 0
		const last = raised[enemy] or 0
		const amount = last + (target - last) * (1 - math.exp(-14 * deltaTime))
		raised[enemy] = amount
		const shake = if enemy:GetAttribute("State") == "Stunned" then TREMBLE_ANGLE else 0
		for index, partName in POSED do
			const x = math.noise(now, index + 0.5) * shake
			const z = math.noise(now, index + 10.5) * shake
			const raise = if partName == "RightUpperArm" then RAISE_ANGLE * amount else 0
			turnJoint(enemy, partName, CFrame.Angles(raise + x, 0, z))
		end
	end
end

function Module:Start()
	RunService.PreSimulation:Connect(poseEnemies)
	Module:ObserveEnemies(function(enemy)
		enemy:GetAttributeChangedSignal("State"):Connect(function()
			if enemy:GetAttribute("State") == "Notice" then
				playNotice(enemy)
			end
		end)
	end, function() end)
	CollectionService:GetInstanceRemovedSignal(ENEMY_TAG):Connect(function(enemy)
		raised[enemy] = nil
		turns[enemy] = nil
	end)
end

return Module
