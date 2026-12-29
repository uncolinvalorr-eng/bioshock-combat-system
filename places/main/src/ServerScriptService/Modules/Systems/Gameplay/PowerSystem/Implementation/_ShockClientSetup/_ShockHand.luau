--!strict
-- How the left R15 arm moves with the shock in it. Poses are measured like the
-- gun's REST.

const GuiService = game:GetService("GuiService")

const PowerTypes = require("../../SystemPackage/PowerTypes")

type Key = { Time: number, Pose: PowerTypes.ArmPose }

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

-- Up at the left with the palm turned in, so the sparks on it can be seen.
const SHOULDER = Vector3.new(-1.3, -0.15, -0.2)
const IDLE = pose(SHOULDER, Vector3.new(-1.1, 0.72, -0.65), Vector3.new(-0.5, -0.3, 1), 5, 0)
const IDLE_SECONDS = 2.4

-- Dips, then is thrown at the crosshair and held out. The bolt leaves at 0.15.
const THROWN = Vector3.new(-1.4, -0.05, -0.2)
const CAST: { Key } = {
	{ Time = 0, Pose = IDLE },
	{
		Time = 0.1,
		Pose = pose(SHOULDER, Vector3.new(-1.2, 0.45, -0.25), Vector3.new(-0.6, -0.4, 1), -12, 0),
	},
	{
		Time = 0.17,
		Pose = pose(THROWN, Vector3.new(-1.05, 0.7, -1.05), Vector3.new(-0.6, -1, 0.3), 20, 0),
	},
	{
		Time = 0.55,
		Pose = pose(THROWN, Vector3.new(-1.05, 0.72, -1), Vector3.new(-0.6, -1, 0.3), 16, 0),
	},
	{ Time = 0.75, Pose = IDLE },
}
-- Comes up from below, then the arm turns over once, as if looking at it.
const EQUIP: { Key } = {
	{
		Time = 0,
		Pose = pose(SHOULDER, Vector3.new(-1.2, -0.3, -0.3), Vector3.new(-0.5, -0.3, 1), 0, 0),
	},
	{
		Time = 0.3,
		Pose = pose(SHOULDER, Vector3.new(-1, 0.75, -0.65), Vector3.new(-1, 0, 0.1), 0, 0),
	},
	{
		Time = 0.75,
		Pose = pose(SHOULDER, Vector3.new(-1, 0.77, -0.65), Vector3.new(0.5, -0.3, 1), -10, 0),
	},
	{ Time = 1.1, Pose = IDLE },
}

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

local function getPose(gesture: PowerTypes.Gesture, elapsed: number): PowerTypes.ArmPose
	const keys = if gesture == "Cast" then CAST else EQUIP
	const base = sample(keys, elapsed)
	const idling = math.clamp((elapsed - keys[#keys].Time) / 0.3, 0, 1)
	if idling == 0 or GuiService.ReducedMotionEnabled then
		return base
	end
	-- A slow float, with the wrist and elbow following a little behind.
	const turn = elapsed * 2 * math.pi / IDLE_SECONDS
	const float = Vector3.new(math.sin(turn * 0.5) * 0.012, math.sin(turn) * 0.05, 0)
	return {
		Shoulder = base.Shoulder,
		Hand = base.Hand + float * idling,
		Elbow = base.Elbow + Vector3.xAxis * math.sin(turn * 0.5) * 0.12 * idling,
		Wrist = base.Wrist * CFrame.Angles(math.rad(7 * math.sin(turn - 0.8)) * idling, 0, 0),
	}
end

const ShockHand: PowerTypes.HandAnimation = {
	EquipLength = 1.1,
	CastLength = 0.75,
	Idle = 2.5,
	GetPose = getPose,
}

return ShockHand
