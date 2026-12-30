--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Damage = require("@game/ServerScriptService/Modules/Utilities/Damage")
const EnemyNetwork = require("./EnemyNetwork")
const EnemyTypes = require("./EnemyTypes")
const Melee = require("@self/_Melee")
const Ring = require("@self/_Ring")
const Walker = require("@self/_Walker")

const ENEMY_TAG = "Enemy"
-- The eyes of a standard R15 avatar are about this far above its root part.
const EYE_OFFSET = Vector3.new(0, 1.5, 0)
-- Seconds an enemy keeps walking to where it last saw a player.
const SEARCH_TIME = 4
-- An enemy that just saw someone stops and turns for this long, so the player
-- learns they were seen.
const NOTICE_TIME = 0.4
-- Seconds from the end of the wind-up until the arm has come down.
const STRIKE_TIME = 0.1
-- The longest network delay an attack waits for.
const MAX_DELAY = 0.2
-- An enemy shot from beyond its sight goes to the nearest player this close.
const HEARING = 120
-- Enemies aim to stop this much inside their reach.
const REACH_MARGIN = 0.5
-- How close to its own spot an enemy must be to attack. Without this, enemies
-- that arrive together attack from one clump.
const SPOT_MARGIN = 2.5
-- Waiting enemies keep this far apart when there is no room for a ring.
const ELBOW_ROOM = 4
const FLAT = Vector3.new(1, 0, 1)

local Module = {}

const rings: { [Player]: Ring.Ring? } = {}
-- When each stunned enemy wakes up.
const stunnedUntil: { [Instance]: number? } = {}

local function isStunned(model: Model): boolean
	return os.clock() < (stunnedUntil[model] or 0)
end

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

-- Finds the nearest player that the test accepts.
local function findNearestPlayer(
	position: Vector3,
	range: number,
	isFound: (character: Model, root: BasePart) -> boolean
): (Player?, BasePart?)
	local bestPlayer: Player? = nil
	local best: BasePart? = nil
	local bestDistance = range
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
			if distance < bestDistance and isFound(character, root) then
				bestPlayer, best, bestDistance = player, root, distance
			end
		end
	end
	return bestPlayer, best
end

local function findVisiblePlayer(position: Vector3, sight: number): (Player?, BasePart?)
	return findNearestPlayer(position, sight, function(character: Model, root: BasePart): boolean
		return canSee(position, character, root)
	end)
end

-- One step away from whoever is too close, the player included, else no step.
local function getRoomierPosition(root: BasePart, playerRoot: BasePart): Vector3
	const others = { playerRoot }
	for _, enemy in CollectionService:GetTagged(ENEMY_TAG) do
		const enemyRoot = enemy:FindFirstChild("HumanoidRootPart")
		if enemyRoot and enemyRoot ~= root and enemyRoot:IsA("BasePart") then
			table.insert(others, enemyRoot)
		end
	end
	local nearest: Vector3? = nil
	local nearestDistance = ELBOW_ROOM
	for _, other in others do
		const offset = (root.Position - other.Position) * FLAT
		if offset.Magnitude > 0.1 and offset.Magnitude < nearestDistance then
			nearest, nearestDistance = offset, offset.Magnitude
		end
	end
	if nearest then
		const position = root.Position + nearest.Unit * 2
		if Walker.isWayClear(root.Position, position) then
			return position
		end
	end
	return root.Position
end

local function attackAsync(
	model: Model,
	humanoid: Humanoid,
	targetRoot: BasePart,
	root: BasePart,
	player: Player,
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
	if isStunned(model) then
		return
	end
	model:SetAttribute("IsWinding", nil)
	-- The player saw the warning late, and their dodge arrives late too. Checking
	-- without waiting for that hits players who are already out of the way.
	task.wait(STRIKE_TIME + math.min(player:GetNetworkPing(), MAX_DELAY))
	if humanoid.Health <= 0 or isStunned(model) then
		return
	end
	for _, character in Melee.findTargets(model, aim, stats.HitBox) do
		const hitPlayer = Players:GetPlayerFromCharacter(character)
		const victim = character:FindFirstChildOfClass("Humanoid")
		if hitPlayer and victim and not character:FindFirstChildOfClass("ForceField") then
			Damage.deal(victim, stats.Damage, nil, "")
			EnemyNetwork.PlayerHurt:FireClient(hitPlayer, root.Position)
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
	-- A swimming enemy can't climb steps out of the water, so it wades.
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
	model:AddTag(ENEMY_TAG)
	model:PivotTo(CFrame.new(spawnPart.Position + Vector3.yAxis * 3) * CFrame.Angles(0, math.pi, 0))
	model.Parent = workspace

	local isDead = false
	local target: Player? = nil
	local function setTarget(newTarget: Player?)
		const oldRing = target and rings[target]
		if oldRing and target ~= newTarget then
			Ring.leaveRing(oldRing, model)
		end
		target = newTarget
	end

	humanoid.Died:Connect(function()
		isDead = true
		stunnedUntil[model] = nil
		setTarget(nil)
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

	const walker = Walker.newWalker(humanoid, root)

	local function chaseAsync(player: Player, targetRoot: BasePart)
		const ring = rings[player] or Ring.newRing()
		rings[player] = ring
		const attackDistance = stats.AttackReach - REACH_MARGIN
		const goal = Ring.getRingGoal(
			ring,
			model,
			root.Position,
			targetRoot.Position,
			attackDistance,
			function(from: Vector3, to: Vector3): boolean
				return Walker.isWayClear(from, to, player.Character)
			end
		)
		const distance = ((targetRoot.Position - root.Position) * FLAT).Magnitude
		const isInPlace = not goal or ((goal - root.Position) * FLAT).Magnitude < SPOT_MARGIN
		if Ring.isAttacker(ring, model) and distance <= stats.AttackReach and isInPlace then
			humanoid:MoveTo(root.Position)
			model:SetAttribute("State", "Attack")
			attackAsync(model, humanoid, targetRoot, root, player, stats)
			Ring.finishAttack(ring, model)
		elseif goal then
			Walker.walkAsync(walker, goal, player.Character)
		elseif Ring.isAttacker(ring, model) then
			humanoid:MoveTo(root.Position)
		else
			humanoid:MoveTo(getRoomierPosition(root, targetRoot))
		end
	end

	local lastSeen = root.Position
	local searchUntil = 0
	local lastHealth = humanoid.Health
	humanoid.HealthChanged:Connect(function(health: number)
		if health < lastHealth and not target then
			const _, shooterRoot = findNearestPlayer(root.Position, HEARING, function(): boolean
				return true
			end)
			if shooterRoot then
				lastSeen = shooterRoot.Position
				searchUntil = os.clock() + SEARCH_TIME
			end
		end
		lastHealth = health
	end)

	task.spawn(function()
		local side = 1
		while not isDead do
			if isStunned(model) then
				setTarget(nil)
				model:SetAttribute("State", "Stunned")
				humanoid:MoveTo(root.Position)
				-- It wakes up angry, not calm.
				searchUntil = os.clock() + SEARCH_TIME
				task.wait(0.1)
				continue
			end
			const player, targetRoot = findVisiblePlayer(root.Position, stats.Sight)
			setTarget(player)
			if player and targetRoot then
				const isCalm = os.clock() >= searchUntil
				lastSeen = targetRoot.Position
				searchUntil = os.clock() + SEARCH_TIME
				if isCalm then
					model:SetAttribute("State", "Notice")
					humanoid:MoveTo(root.Position)
					const away = (lastSeen - root.Position) * FLAT
					if away.Magnitude > 0.1 then
						root.CFrame = CFrame.lookAlong(root.Position, away)
					end
					task.wait(NOTICE_TIME)
				else
					model:SetAttribute("State", "Chase")
					chaseAsync(player, targetRoot)
				end
			elseif os.clock() < searchUntil then
				model:SetAttribute("State", "Search")
				Walker.walkAsync(walker, lastSeen)
			else
				model:SetAttribute("State", "Patrol")
				-- Without a patrol, this walks it back to its post.
				const goal = spawnPart.Position + Vector3.xAxis * patrol * side
				if ((goal - root.Position) * FLAT).Magnitude < 1.5 then
					side = -side
				else
					Walker.walkAsync(walker, goal)
				end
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
	local function onSpawnAdded(instance: Instance)
		if instance:IsA("BasePart") then
			task.spawn(spawnAsync, instance, stats)
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(onSpawnAdded)
	for _, instance in CollectionService:GetTagged(tag) do
		onSpawnAdded(instance)
	end
end

--[[
	Stops an enemy, and any swing it has started, for some seconds. Does nothing
	to anyone who isn't an enemy. A shorter stun never cuts a longer one.
]]
function Module:Stun(model: Model, duration: number)
	const humanoid = model:FindFirstChildOfClass("Humanoid")
	if model:HasTag(ENEMY_TAG) and humanoid and humanoid.Health > 0 then
		stunnedUntil[model] = math.max(stunnedUntil[model] or 0, os.clock() + duration)
		model:SetAttribute("IsWinding", nil)
		-- Its own loop may still be waiting on an attack, so this shows it now.
		model:SetAttribute("State", "Stunned")
		if humanoid.RootPart then
			humanoid:MoveTo(humanoid.RootPart.Position)
		end
	end
end

function Module:Start()
	Players.PlayerRemoving:Connect(function(player: Player)
		rings[player] = nil
	end)
end

return Module
