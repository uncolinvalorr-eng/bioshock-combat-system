--!strict

const Body = require("./_Body")
const EnemyTypes = require("../EnemyTypes")

-- Follows the mob, and goes away with its model if it dies first.
local function showArea(enemy: EnemyTypes.Enemy, stats: EnemyTypes.MobStats)
	const area = Body.newRoundTelegraph(Body.getFeet(enemy), stats.HitRange)
	area.Massless = true
	const weld = Instance.new("WeldConstraint")
	weld.Part0 = enemy.Root
	weld.Part1 = area
	weld.Parent = area
	area.Anchored = false
	area.Parent = enemy.Model
	task.delay(stats.WindUp, function()
		area:Destroy()
	end)
end

local Module = {}

--[[
	Runs a few times a second while the mob is awake. Returns true on the moment
	its attack goes off.
]]
function Module.think(
	enemy: EnemyTypes.Enemy,
	mob: EnemyTypes.MobState,
	target: EnemyTypes.Target,
	now: number
): boolean
	const stats = mob.Stats
	const offset = Body.flatOffset(enemy.Root.Position, target.Root.Position)
	if now < enemy.PushedUntil then
		return false
	end

	if mob.StrikeAt then
		Body.stop(enemy)
		if now < mob.StrikeAt then
			return false
		end
		mob.StrikeAt = nil
		mob.RestUntil = now + stats.Rest
		return true
	end

	Body.face(enemy, offset)
	if offset.Magnitude > stats.AttackRange then
		Body.move(enemy, offset.Unit * stats.Speed)
		return false
	end

	Body.stop(enemy)
	if now >= mob.RestUntil then
		local windUp = stats.WindUp
		if stats.ShowsArea then
			windUp += Body.getDodgeGrace(enemy.Owner)
			showArea(enemy, stats)
		end
		mob.StrikeAt = now + windUp
		Body.showAttack(enemy, stats.Attack, windUp)
	end
	return false
end

return Module
