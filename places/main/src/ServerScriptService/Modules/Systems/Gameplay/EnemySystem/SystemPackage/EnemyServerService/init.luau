--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const EnemyNetwork = require("./EnemyNetwork")
const EnemyTypes = require("./EnemyTypes")
const Melee = require("@self/_Melee")

const ENEMY_TAG = "Enemy"

local Module = {}

local function findPlayerNear(position: Vector3, sight: number): BasePart?
	local best: BasePart? = nil
	local bestDistance = sight
	for _, player in Players:GetPlayers() do
		const humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		const root = humanoid and humanoid.RootPart
		if humanoid and humanoid.Health > 0 and root then
			const distance = (root.Position - position).Magnitude
			if distance < bestDistance then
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
		if player and victim then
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
				const offset = targetRoot.Position - root.Position
				if offset.Magnitude > stats.AttackReach then
					humanoid:MoveTo(targetRoot.Position)
				else
					humanoid:MoveTo(root.Position)
					attackAsync(model, humanoid, targetRoot, root, stats)
				end
			elseif patrol > 0 and os.clock() > turnAt then
				turnAt = os.clock() + 2 * patrol / humanoid.WalkSpeed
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
