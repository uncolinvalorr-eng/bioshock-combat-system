--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const EnemyNetwork = require("./EnemyNetwork")
const EnemyTypes = require("./EnemyTypes")
const Melee = require("@self/_Melee")

const ENEMY_TAG = "Enemy"
-- The eyes of a standard R15 avatar are about this far above its root part.
const EYE_OFFSET = Vector3.new(0, 1.5, 0)
-- Seconds an enemy keeps walking to where it last saw a player.
const SEARCH_TIME = 2

local Module = {}

local function canSee(from: Vector3, character: Model, targetRoot: BasePart): boolean
	const rayParams = RaycastParams.new()
	const ignored: { Instance } = CollectionService:GetTagged(ENEMY_TAG)
	table.insert(ignored, character)
	rayParams.ExcludeInstances = ignored
	rayParams.RespectCanCollide = true
	rayParams.IgnoreWater = true
	const eyes = from + EYE_OFFSET
	return workspace:Raycast(eyes, targetRoot.Position + EYE_OFFSET - eyes, rayParams) == nil
end

local function findPlayerNear(position: Vector3, sight: number): BasePart?
	local best: BasePart? = nil
	local bestDistance = sight
	for _, player in Players:GetPlayers() do
		const character = player.Character
		const humanoid = character and character:FindFirstChildOfClass("Humanoid")
		const root = humanoid and humanoid.RootPart
		-- A player who just spawned has a force field.
		if
			character
			and humanoid
			and humanoid.Health > 0
			and root
			and not character:FindFirstChildOfClass("ForceField")
		then
			const distance = (root.Position - position).Magnitude
			if distance < bestDistance and canSee(position, character, root) then
				best, bestDistance = root, distance
			end
		end
	end
	return best
end

local function attackAsync(
	model: Model,
	humanoid: Humanoid,
	targetRoot: BasePart,
	root: BasePart,
	stats: EnemyTypes.EnemyStats
)
	const flat = (targetRoot.Position - root.Position) * Vector3.new(1, 0, 1)
	if flat.Magnitude < 0.1 then
		return
	end
	-- The direction is fixed at the start, so stepping aside avoids the hit.
	const aim = flat.Unit
	root.CFrame = CFrame.lookAlong(root.Position, aim)
	model:SetAttribute("IsWinding", true)
	task.wait(stats.Windup)
	model:SetAttribute("IsWinding", nil)
	if humanoid.Health <= 0 then
		return
	end
	for _, character in Melee.findTargets(model, aim, stats.HitBox) do
		const player = Players:GetPlayerFromCharacter(character)
		const victim = character:FindFirstChildOfClass("Humanoid")
		if player and victim and not character:FindFirstChildOfClass("ForceField") then
			victim:TakeDamage(stats.Damage)
			EnemyNetwork.PlayerHurt:FireClient(player, root.Position)
		end
	end
	task.wait(stats.Recovery)
end

local function spawnAsync(spawnPart: BasePart, stats: EnemyTypes.EnemyStats)
	const patrolValue = spawnPart:GetAttribute("Patrol")
	const patrol = if typeof(patrolValue) == "number" then patrolValue else 0
	const description = Instance.new("HumanoidDescription")
	description.HeadColor = stats.Skin
	description.LeftArmColor = stats.Skin
	description.RightArmColor = stats.Skin
	description.TorsoColor = stats.Shirt
	description.LeftLegColor = stats.Trousers
	description.RightLegColor = stats.Trousers
	const model =
		Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	model.Name = "Enemy"
	const humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.WalkSpeed = stats.WalkSpeed
	model:AddTag(ENEMY_TAG)
	model:PivotTo(CFrame.new(spawnPart.Position + Vector3.yAxis * 3) * CFrame.Angles(0, math.pi, 0))
	model.Parent = workspace

	local isDead = false
	humanoid.Died:Connect(function()
		isDead = true
		task.wait(stats.RespawnTime)
		model:Destroy()
		spawnAsync(spawnPart, stats)
	end)
	const root = humanoid.RootPart
	if not root then
		return
	end
	-- The server moves it, so a player standing close can't take over its physics.
	root:SetNetworkOwner(nil)

	task.spawn(function()
		local side = 1
		local turnAt = 0
		while not isDead do
			const targetRoot = findPlayerNear(root.Position, stats.Sight)
			if targetRoot then
				turnAt = os.clock() + SEARCH_TIME
				const offset = targetRoot.Position - root.Position
				if offset.Magnitude > stats.AttackReach then
					humanoid:MoveTo(targetRoot.Position)
				else
					humanoid:MoveTo(root.Position)
					attackAsync(model, humanoid, targetRoot, root, stats)
				end
			elseif os.clock() > turnAt then
				-- Without a patrol, this walks it back to its post.
				turnAt = os.clock() + math.max(1, 2 * patrol / humanoid.WalkSpeed)
				humanoid:MoveTo(spawnPart.Position + Vector3.xAxis * patrol * side)
				side = -side
			end
			task.wait(0.15)
		end
	end)
end

--[[
	Keeps one enemy alive at each part with this tag. A number attribute "Patrol"
	on the part makes the enemy pace that many studs to each side.
]]
function Module:RegisterSpawnTag(tag: string, stats: EnemyTypes.EnemyStats)
	for _, instance in CollectionService:GetTagged(tag) do
		if instance:IsA("BasePart") then
			task.spawn(spawnAsync, instance, stats)
		end
	end
end

return Module
