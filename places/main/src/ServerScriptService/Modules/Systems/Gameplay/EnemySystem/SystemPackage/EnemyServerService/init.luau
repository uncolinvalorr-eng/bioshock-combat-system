--!strict

const CollectionService = game:GetService("CollectionService")
const PhysicsService = game:GetService("PhysicsService")
const Players = game:GetService("Players")

const AnimalCatalog = require("@game/ServerScriptService/Modules/Animals/AnimalCatalog")
const Body = require("@self/_Body")
const Boss = require("@self/_Boss")
const CreatureModel = require("@game/ServerScriptService/Modules/Animals/CreatureModel")
const EnemyTypes = require("./EnemyTypes")
const Mob = require("@self/_Mob")
const MobCatalog = require("./MobCatalog")

const ENEMY_TAG = "Enemy"
const ENEMY_GROUP = "Enemies"
const PLAYER_GROUP = "PlayerCharacters"
const TICK = 0.1
const WAKE_DISTANCE = 42
const PUSH_TIME = 0.12
const SHOT_LIFETIME = 2.2
const AWAKEN_AT = 0.5

type Enemy = EnemyTypes.Enemy

type Shot = {
	Part: BasePart,
	Damage: number,
	HitRange: number,
	ExpiresAt: number,
}

-- Every player fights alone, so each has their own enemies.
type Fight = {
	Enemies: { Enemy },
	Shots: { Shot },
}

type DefeatedCallback = (owner: Player, enemy: Enemy) -> ()

const fights: { [Player]: Fight? } = {}
const defeatedCallbacks: { DefeatedCallback } = {}

local function getFight(owner: Player): Fight
	const current = fights[owner]
	if current then
		return current
	end
	const fight: Fight = { Enemies = {}, Shots = {} }
	fights[owner] = fight
	return fight
end

local function getTarget(owner: Player): EnemyTypes.Target?
	const character = owner.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	const root = humanoid and humanoid.RootPart
	if not humanoid or not root or humanoid.Health <= 0 then
		return nil
	end
	return { Humanoid = humanoid, Root = root }
end

local function hurtOwner(owner: Player, amount: number)
	const target = getTarget(owner)
	if target then
		target.Humanoid:TakeDamage(amount)
	end
end

-- The owner's HUD draws the boss bar from these.
local function publishBoss(enemy: Enemy, boss: EnemyTypes.BossState)
	const look = AnimalCatalog.getLook(enemy.Name, boss.IsRevealed)
	enemy.Owner:SetAttribute("BossName", look.DisplayName)
	enemy.Owner:SetAttribute("BossHealth", enemy.Health / enemy.MaxHealth)
	enemy.Owner:SetAttribute("BossIsVariant", boss.IsRevealed)
end

local function hideBoss(owner: Player)
	owner:SetAttribute("BossName", nil)
end

local function wake(enemy: Enemy)
	if enemy.IsAwake then
		return
	end
	enemy.IsAwake = true
	enemy.Root.Anchored = false
	enemy.Root:SetNetworkOwner(nil)

	const boss = enemy.Boss
	if boss then
		publishBoss(enemy, boss)
		task.spawn(Boss.fightAsync, enemy, boss, {
			GetTarget = function()
				return getTarget(enemy.Owner)
			end,
			HurtOwner = function(amount: number)
				hurtOwner(enemy.Owner, amount)
			end,
			Reveal = function()
				CreatureModel.paint(enemy.Model, true)
				publishBoss(enemy, boss)
			end,
		})
	end
end

local function addEnemy(
	owner: Player,
	name: string,
	model: Model,
	health: number,
	position: Vector3,
	parent: Instance
): Enemy
	const root = model.PrimaryPart :: BasePart
	-- Sleeping enemies are anchored, so a full area costs no physics.
	root.Anchored = true
	root.CollisionGroup = ENEMY_GROUP
	model:PivotTo(
		CFrame.new(position + Vector3.new(0, root.Size.Y / 2 + 0.05, 0))
			* CFrame.Angles(0, math.random() * 2 * math.pi, 0)
	)
	const mover, turner = Body.addMotors(root)
	model.Parent = parent
	CollectionService:AddTag(model, ENEMY_TAG)

	const enemy: Enemy = {
		Owner = owner,
		Name = name,
		Model = model,
		Root = root,
		Mover = mover,
		Turner = turner,
		Radius = math.max(root.Size.X, root.Size.Z) / 2,
		Health = health,
		MaxHealth = health,
		IsAwake = false,
		IsDead = false,
		PushedUntil = 0,
	}
	table.insert(getFight(owner).Enemies, enemy)
	return enemy
end

local function shoot(fight: Fight, enemy: Enemy, stats: EnemyTypes.MobStats, target: BasePart)
	const offset = Body.flatOffset(enemy.Root.Position, target.Position)
	if offset.Magnitude < 0.1 then
		return
	end
	const part = Instance.new("Part")
	part.Name = "Shot"
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.one * 1.4
	part.Color = Color3.fromRGB(196, 110, 255)
	part.Material = Enum.Material.Neon
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Position = enemy.Root.Position + offset.Unit * 2

	const attachment = Instance.new("Attachment")
	attachment.Parent = part
	const flight = Instance.new("LinearVelocity")
	flight.Attachment0 = attachment
	flight.MaxForce = math.huge
	flight.VectorVelocity = offset.Unit * (stats.ShotSpeed or 0)
	flight.Parent = part

	part.Parent = enemy.Model.Parent
	part:SetNetworkOwner(nil)
	table.insert(fight.Shots, {
		Part = part :: BasePart,
		Damage = stats.Damage,
		HitRange = stats.HitRange,
		ExpiresAt = os.clock() + SHOT_LIFETIME,
	})
end

local function updateShots(owner: Player, fight: Fight, target: EnemyTypes.Target?, now: number)
	for index = #fight.Shots, 1, -1 do
		const shot = fight.Shots[index]
		const isHit = target ~= nil
			and Body.flatOffset(shot.Part.Position, target.Root.Position).Magnitude
				<= shot.HitRange
		if isHit then
			hurtOwner(owner, shot.Damage)
		end
		if isHit or now >= shot.ExpiresAt then
			shot.Part:Destroy()
			table.remove(fight.Shots, index)
		end
	end
end

local function forget(fight: Fight, enemy: Enemy)
	enemy.IsDead = true
	const index = table.find(fight.Enemies, enemy)
	if index then
		table.remove(fight.Enemies, index)
	end
end

local function explode(fight: Fight, enemy: Enemy, radius: number)
	const blast = Instance.new("Explosion")
	-- Only the picture: the damage is already done, and it must not throw parts.
	blast.BlastPressure = 0
	blast.DestroyJointRadiusPercent = 0
	blast.ExplosionType = Enum.ExplosionType.NoCraters
	blast.BlastRadius = radius
	blast.Position = enemy.Root.Position
	blast.Parent = enemy.Model.Parent
	forget(fight, enemy)
	enemy.Model:Destroy()
end

local function updateFight(owner: Player, fight: Fight, now: number)
	const target = getTarget(owner)
	updateShots(owner, fight, target, now)
	-- A copy, because a mob that blows up leaves the list.
	for _, enemy in table.clone(fight.Enemies) do
		if not target then
			if enemy.IsAwake and enemy.Mob then
				Body.stop(enemy)
			end
			continue
		end
		const distance = Body.flatOffset(enemy.Root.Position, target.Root.Position).Magnitude
		if not enemy.IsAwake then
			if distance > WAKE_DISTANCE then
				continue
			end
			wake(enemy)
		end
		const mob = enemy.Mob
		if not mob or not Mob.think(enemy, mob, target, now) then
			continue
		end
		if mob.Stats.ShotSpeed then
			shoot(fight, enemy, mob.Stats, target.Root)
		elseif distance <= mob.Stats.HitRange then
			hurtOwner(owner, mob.Stats.Damage)
		end
		if mob.Stats.DiesOnStrike then
			explode(fight, enemy, mob.Stats.HitRange)
		end
	end
end

local function defeat(fight: Fight, enemy: Enemy)
	forget(fight, enemy)
	if enemy.Boss then
		hideBoss(enemy.Owner)
	end
	for _, callback in defeatedCallbacks do
		task.spawn(callback, enemy.Owner, enemy)
	end
	enemy.Model:Destroy()
end

-- Returns the damage dealt. A variant can't die before it has shown itself.
local function hurt(fight: Fight, enemy: Enemy, amount: number): number
	const boss = enemy.Boss
	local lowest = 0
	if boss then
		if boss.IsInvulnerable then
			return 0
		end
		if boss.IsSecretVariant and not boss.IsRevealed then
			lowest = enemy.MaxHealth * AWAKEN_AT
		end
	end
	const dealt = math.clamp(enemy.Health - lowest, 0, amount)
	enemy.Health -= dealt
	if boss then
		if lowest > 0 and enemy.Health <= lowest then
			boss.IsAwakenPending = true
		end
		publishBoss(enemy, boss)
	end
	if enemy.Health <= 0 then
		defeat(fight, enemy)
	end
	return dealt
end

local function push(enemy: Enemy, direction: Vector3, speed: number)
	const isHeavy = enemy.Boss ~= nil or (enemy.Mob ~= nil and enemy.Mob.Stats.IsHeavy == true)
	if enemy.IsDead or isHeavy or direction.Magnitude < 0.1 then
		return
	end
	enemy.PushedUntil = os.clock() + PUSH_TIME
	Body.move(enemy, direction.Unit * speed)
end

local function onCharacterAdded(character: Model)
	local function join(instance: Instance)
		if instance:IsA("BasePart") then
			instance.CollisionGroup = PLAYER_GROUP
		end
	end
	character.DescendantAdded:Connect(join)
	for _, descendant in character:GetDescendants() do
		join(descendant)
	end
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		onCharacterAdded(player.Character)
	end
end

local Module = {}

function Module:Init()
	PhysicsService:RegisterCollisionGroup(ENEMY_GROUP)
	PhysicsService:RegisterCollisionGroup(PLAYER_GROUP)
	-- A crowd hurts the player but never boxes them in, so a dash always works.
	PhysicsService:CollisionGroupSetCollidable(ENEMY_GROUP, PLAYER_GROUP, false)
end

function Module:Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		Module:Clear(player)
	end)
	task.spawn(function()
		while true do
			const now = os.clock()
			for owner, fight in fights do
				if fight then
					updateFight(owner, fight, now)
				end
			end
			task.wait(TICK)
		end
	end)
end

--[[
	Calls back when a player beats an enemy, before its model is removed.
]]
function Module:OnDefeated(callback: DefeatedCallback)
	table.insert(defeatedCallbacks, callback)
end

-- position is the point on the floor where it stands.
function Module:SpawnMob(owner: Player, mobName: string, position: Vector3, parent: Instance)
	const stats = MobCatalog.get(mobName)
	const model = CreatureModel.build(mobName, false)
	const enemy = addEnemy(owner, mobName, model, stats.Health, position, parent)
	enemy.Mob = { Stats = stats, RestUntil = 0 }
end

function Module:SpawnBoss(owner: Player, animalName: string, position: Vector3, parent: Instance)
	const animal = AnimalCatalog.get(animalName)
	const model = CreatureModel.build(animalName, false)
	const enemy = addEnemy(owner, animalName, model, animal.MaxHealth, position, parent)
	enemy.Boss = {
		IsSecretVariant = math.random() < animal.VariantChance,
		IsAwakenPending = false,
		IsRevealed = false,
		IsInvulnerable = false,
	}
end

--[[
	Hurts the owner's enemies inside the strike and returns where each hit landed.
]]
function Module:Strike(owner: Player, strike: EnemyTypes.Strike): { EnemyTypes.Hit }
	const hits: { EnemyTypes.Hit } = {}
	const fight = fights[owner]
	if not fight then
		return hits
	end
	for _, enemy in table.clone(fight.Enemies) do
		const offset = Body.flatOffset(strike.Origin, enemy.Root.Position)
		const gap = offset.Magnitude - enemy.Radius
		if gap > strike.Range then
			continue
		end
		-- Something touching the attacker is hit from any side.
		if gap > 1 and offset.Unit:Dot(strike.Direction) < strike.MinDot then
			continue
		end
		const position = enemy.Root.Position + Vector3.new(0, enemy.Root.Size.Y / 2, 0)
		wake(enemy)
		const dealt = hurt(fight, enemy, strike.Damage)
		push(enemy, offset, strike.PushSpeed)
		table.insert(hits, { Position = position, Amount = dealt })
	end
	return hits
end

function Module:Clear(owner: Player)
	const fight = fights[owner]
	if not fight then
		return
	end
	fights[owner] = nil
	hideBoss(owner)
	for _, enemy in fight.Enemies do
		enemy.IsDead = true
		enemy.Model:Destroy()
	end
	for _, shot in fight.Shots do
		shot.Part:Destroy()
	end
end

return Module
