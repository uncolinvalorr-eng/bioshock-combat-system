--!strict

const Body = require("./_Body")
const EnemyTypes = require("../EnemyTypes")

const SWIPE_SIZE = Vector2.new(13, 14)
const SWIPE_DAMAGE = 14
const SWIPE_WIND_UP = 0.75

const CHARGE_WIDTH = 9
const CHARGE_LENGTH = 44
const CHARGE_SPEED = 80
const CHARGE_DAMAGE = 22
const CHARGE_WIND_UP = 0.95
-- How close the charging body gets before it counts as a hit.
const CHARGE_REACH = 7

const SLAM_RADIUS = 17
const SLAM_DAMAGE = 28
const SLAM_WIND_UP = 1.05

const AWAKEN_TIME = 1.6

type Mood = {
	Speed: number,
	DamageScale: number,
	Rest: number,
	-- Charges made in a row.
	Charges: number,
}

const CALM: Mood = { Speed = 13, DamageScale = 1, Rest = 1.1, Charges = 1 }
const AWAKENED: Mood = { Speed = 17, DamageScale = 1.3, Rest = 0.6, Charges = 2 }

export type Hooks = {
	GetTarget: () -> EnemyTypes.Target?,
	HurtOwner: (amount: number) -> (),
	Reveal: () -> (),
}

local function getMood(state: EnemyTypes.BossState): Mood
	return if state.IsRevealed then AWAKENED else CALM
end

-- Shows the danger area for the whole wind-up, then leaves time for a dodge that
-- was made on time to reach the server.
local function windUpAsync(boss: EnemyTypes.Enemy, telegraph: Part, duration: number)
	task.wait(duration)
	telegraph:Destroy()
	task.wait(Body.getDodgeGrace(boss.Owner))
end

-- area's -Z end is the far end, and size is its width and length.
local function isInArea(area: CFrame, size: Vector2, point: Vector3): boolean
	const position = area:PointToObjectSpace(point)
	return math.abs(position.X) <= size.X / 2 and math.abs(position.Z) <= size.Y / 2
end

local function swipeAsync(boss: EnemyTypes.Enemy, hooks: Hooks, direction: Vector3, mood: Mood)
	const area = CFrame.lookAlong(Body.getFeet(boss), direction)
		* CFrame.new(0, 0, -SWIPE_SIZE.Y / 2)
	const telegraph = Body.newTelegraph(area, SWIPE_SIZE)
	telegraph.Parent = boss.Model.Parent
	Body.showAttack(boss, "Swipe", SWIPE_WIND_UP)
	windUpAsync(boss, telegraph, SWIPE_WIND_UP)

	const target = hooks.GetTarget()
	if not boss.IsDead and target and isInArea(area, SWIPE_SIZE, target.Root.Position) then
		hooks.HurtOwner(SWIPE_DAMAGE * mood.DamageScale)
	end
end

local function chargeAsync(boss: EnemyTypes.Enemy, hooks: Hooks, direction: Vector3, mood: Mood)
	const size = Vector2.new(CHARGE_WIDTH, CHARGE_LENGTH)
	const area = CFrame.lookAlong(Body.getFeet(boss), direction)
		* CFrame.new(0, 0, -CHARGE_LENGTH / 2)
	const telegraph = Body.newTelegraph(area, size)
	telegraph.Parent = boss.Model.Parent
	Body.showAttack(boss, "Charge", CHARGE_WIND_UP)
	windUpAsync(boss, telegraph, CHARGE_WIND_UP)

	const stopAt = os.clock() + CHARGE_LENGTH / CHARGE_SPEED
	local hasHit = false
	while not boss.IsDead and os.clock() < stopAt do
		Body.move(boss, direction * CHARGE_SPEED)
		const target = hooks.GetTarget()
		if target and not hasHit and isInArea(area, size, target.Root.Position) then
			const offset = Body.flatOffset(boss.Root.Position, target.Root.Position)
			if offset.Magnitude <= CHARGE_REACH then
				hasHit = true
				hooks.HurtOwner(CHARGE_DAMAGE * mood.DamageScale)
			end
		end
		task.wait()
	end
	Body.stop(boss)
end

local function slamAsync(boss: EnemyTypes.Enemy, hooks: Hooks, mood: Mood)
	const center = Body.getFeet(boss)
	const telegraph = Body.newRoundTelegraph(center, SLAM_RADIUS)
	telegraph.Parent = boss.Model.Parent
	Body.showAttack(boss, "Slam", SLAM_WIND_UP)
	windUpAsync(boss, telegraph, SLAM_WIND_UP)

	const target = hooks.GetTarget()
	if
		not boss.IsDead
		and target
		and Body.flatOffset(center, target.Root.Position).Magnitude <= SLAM_RADIUS
	then
		hooks.HurtOwner(SLAM_DAMAGE * mood.DamageScale)
	end
end

local function attackAsync(
	boss: EnemyTypes.Enemy,
	state: EnemyTypes.BossState,
	hooks: Hooks,
	target: EnemyTypes.Target
)
	const mood = getMood(state)
	const offset = Body.flatOffset(boss.Root.Position, target.Root.Position)
	const direction = if offset.Magnitude > 0.1 then offset.Unit else boss.Root.CFrame.LookVector
	Body.stop(boss)
	Body.face(boss, direction)

	const isClose = offset.Magnitude < SWIPE_SIZE.Y - 2
	if isClose and state.IsRevealed and math.random() < 0.4 then
		slamAsync(boss, hooks, mood)
	elseif isClose and math.random() < 0.75 then
		swipeAsync(boss, hooks, direction, mood)
	else
		chargeAsync(boss, hooks, direction, mood)
		for _ = 2, mood.Charges do
			const nextTarget = hooks.GetTarget()
			if boss.IsDead or not nextTarget then
				return
			end
			const nextOffset = Body.flatOffset(boss.Root.Position, nextTarget.Root.Position)
			if nextOffset.Magnitude > 0.1 then
				Body.face(boss, nextOffset)
				chargeAsync(boss, hooks, nextOffset.Unit, mood)
			end
		end
	end
end

local function awakenAsync(boss: EnemyTypes.Enemy, state: EnemyTypes.BossState, hooks: Hooks)
	state.IsInvulnerable = true
	state.IsAwakenPending = false
	state.IsRevealed = true
	Body.stop(boss)
	hooks.Reveal()
	Body.showAttack(boss, "Awaken", AWAKEN_TIME)
	task.wait(AWAKEN_TIME)
	state.IsInvulnerable = false
end

-- Walks at the player until close, or for long enough that a charge is due.
local function approachAsync(boss: EnemyTypes.Enemy, hooks: Hooks, mood: Mood)
	const chargeAt = os.clock() + 1.6
	while not boss.IsDead and os.clock() < chargeAt do
		const target = hooks.GetTarget()
		if not target then
			break
		end
		const offset = Body.flatOffset(boss.Root.Position, target.Root.Position)
		if offset.Magnitude < SWIPE_SIZE.Y - 5 then
			break
		end
		Body.face(boss, offset)
		Body.move(boss, offset.Unit * mood.Speed)
		task.wait(0.1)
	end
	if not boss.IsDead then
		Body.stop(boss)
	end
end

local Module = {}

--[[
	Fights until the boss is dead or cleared away. A variant changes only between
	attacks, never in the middle of one.
]]
function Module.fightAsync(boss: EnemyTypes.Enemy, state: EnemyTypes.BossState, hooks: Hooks)
	while not boss.IsDead do
		if state.IsAwakenPending then
			awakenAsync(boss, state, hooks)
			continue
		end
		const mood = getMood(state)
		approachAsync(boss, hooks, mood)
		const target = hooks.GetTarget()
		if target and not boss.IsDead then
			attackAsync(boss, state, hooks, target)
		end
		task.wait(mood.Rest)
	end
end

return Module
