--!strict

const CollectionService = game:GetService("CollectionService")
const RunService = game:GetService("RunService")

const ENEMY_TAG = "Enemy"
const RAISE_ANGLE = math.rad(165)

local Module = {}

const raised: { [Instance]: number } = {}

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

-- Raises an arm before a hit, so the player can see the attack coming.
local function poseEnemies(deltaTime: number)
	for _, enemy in CollectionService:GetTagged(ENEMY_TAG) do
		const target = if enemy:GetAttribute("IsWinding") then 1 else 0
		const now = raised[enemy] or 0
		const amount = now + (target - now) * (1 - math.exp(-14 * deltaTime))
		raised[enemy] = amount
		const arm = enemy:FindFirstChild("RightUpperArm")
		const joint = arm and arm:FindFirstChildWhichIsA("AnimationConstraint")
		const humanoid = enemy:FindFirstChildOfClass("Humanoid")
		const animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if joint and not (animator and animator.EvaluationThrottled) then
			joint.Transform *= CFrame.Angles(RAISE_ANGLE * amount, 0, 0)
		end
	end
end

function Module:Start()
	RunService.PreSimulation:Connect(poseEnemies)
	CollectionService:GetInstanceRemovedSignal(ENEMY_TAG):Connect(function(enemy)
		raised[enemy] = nil
	end)
end

return Module
