--!strict
-- Turns key poses into the movement of the casting arm. Every power uses it, so
-- they all move in one style. Poses are measured like the gun's REST.

const GuiService = game:GetService("GuiService")

const PowerTypes = require("../SystemPackage/PowerTypes")

export type Key = { Time: number, Pose: PowerTypes.ArmPose }

const FLOAT_SECONDS = 2.4

-- `curl` bends the wrist back, as when showing the palm. Even 12 degrees can show a notch
-- between the blocks of the hand and the arm, seen from the side.
local function pose(
	shoulder: Vector3,
	hand: Vector3,
	elbow: Vector3,
	curl: number,
	tilt: number
): PowerTypes.ArmPose
	return {
		Shoulder = shoulder,
		Hand = hand,
		Elbow = elbow,
		Wrist = CFrame.Angles(math.rad(curl), 0, math.rad(tilt)),
	}
end

local function sample(keys: { Key }, now: number): PowerTypes.ArmPose
	local before = keys[1]
	for _, key in keys do
		if key.Time >= now then
			const span = key.Time - before.Time
			const part = if span > 0 then (now - before.Time) / span else 1
			const alpha = part * part * (3 - 2 * part)
			const from, to = before.Pose, key.Pose
			return {
				Shoulder = from.Shoulder:Lerp(to.Shoulder, alpha),
				Hand = from.Hand:Lerp(to.Hand, alpha),
				Elbow = from.Elbow:Lerp(to.Elbow, alpha),
				Wrist = from.Wrist:Lerp(to.Wrist, alpha),
			}
		end
		before = key
	end
	return before.Pose
end

--[[
	Makes a power's hand movement. Both lists end in the power's idle pose, where
	the hand floats slowly for `idle` seconds before it goes back to the gun.
]]
local function newHandAnimation(
	equip: { Key },
	cast: { Key },
	idle: number
): PowerTypes.HandAnimation
	return {
		EquipLength = equip[#equip].Time,
		CastLength = cast[#cast].Time,
		Idle = idle,
		GetPose = function(gesture: PowerTypes.Gesture, elapsed: number): PowerTypes.ArmPose
			const keys = if gesture == "Cast" then cast else equip
			const base = sample(keys, elapsed)
			const idling = math.clamp((elapsed - keys[#keys].Time) / 0.3, 0, 1)
			if idling == 0 or GuiService.ReducedMotionEnabled then
				return base
			end
			-- The wrist and elbow follow a little behind the hand.
			const turn = elapsed * 2 * math.pi / FLOAT_SECONDS
			const float = Vector3.new(math.sin(turn * 0.5) * 0.012, math.sin(turn) * 0.05, 0)
			const lag = CFrame.Angles(math.rad(7 * math.sin(turn - 0.8)) * idling, 0, 0)
			return {
				Shoulder = base.Shoulder,
				Hand = base.Hand + float * idling,
				Elbow = base.Elbow + Vector3.xAxis * math.sin(turn * 0.5) * 0.12 * idling,
				Wrist = base.Wrist * lag,
			}
		end,
	}
end

return {
	pose = pose,
	newHandAnimation = newHandAnimation,
}
