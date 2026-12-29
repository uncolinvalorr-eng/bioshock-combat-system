--!strict
-- How the hand moves with the shock in it. Poses are measured like the gun's REST.

const GuiService = game:GetService("GuiService")

const PowerTypes = require("../../SystemPackage/PowerTypes")

type Key = { Time: number, Pose: CFrame }

local function pose(position: Vector3, pitch: number, yaw: number, roll: number): CFrame
	return CFrame.new(position)
		* CFrame.fromOrientation(math.rad(pitch), math.rad(yaw), math.rad(roll))
end

-- Up at the left with the palm turned in, so the sparks on it can be seen.
const IDLE = pose(Vector3.new(-1.26, 0.54, -0.45), 35, -15, 40)
const IDLE_SECONDS = 2.4

-- Dips, then is thrown at the crosshair and held out. The bolt leaves at 0.15.
const CAST: { Key } = {
	{ Time = 0, Pose = IDLE },
	{ Time = 0.1, Pose = pose(Vector3.new(-1.2, 0.25, -0.25), 45, -20, 45) },
	{ Time = 0.17, Pose = pose(Vector3.new(-1.4, 0.58, -0.95), -25, 5, 5) },
	{ Time = 0.55, Pose = pose(Vector3.new(-1.4, 0.6, -0.9), -18, 5, 8) },
	{ Time = 0.75, Pose = IDLE },
}
-- Comes up from below, then turns over once, as if looking at it.
const EQUIP: { Key } = {
	{ Time = 0, Pose = pose(Vector3.new(-1.26, -0.2, -0.3), 0, 0, 0) },
	{ Time = 0.3, Pose = pose(Vector3.new(-1.15, 0.62, -0.5), 55, -10, 80) },
	{ Time = 0.75, Pose = pose(Vector3.new(-1.15, 0.64, -0.5), 50, 10, -20) },
	{ Time = 1.1, Pose = IDLE },
}

local function sample(keys: { Key }, now: number): CFrame
	local before = keys[1]
	for _, key in keys do
		if key.Time >= now then
			const span = key.Time - before.Time
			const alpha = if span > 0 then (now - before.Time) / span else 1
			return before.Pose:Lerp(key.Pose, alpha * alpha * (3 - 2 * alpha))
		end
		before = key
	end
	return before.Pose
end

local function getPose(gesture: PowerTypes.Gesture, elapsed: number): CFrame
	const keys = if gesture == "Cast" then CAST else EQUIP
	const base = sample(keys, elapsed)
	const idling = math.clamp((elapsed - keys[#keys].Time) / 0.3, 0, 1)
	if idling == 0 or GuiService.ReducedMotionEnabled then
		return base
	end
	-- A slow float.
	const turn = elapsed * 2 * math.pi / IDLE_SECONDS
	const float = Vector3.new(math.sin(turn * 0.5) * 0.012, math.sin(turn) * 0.05, 0)
	return CFrame.new(float * idling)
		* base
		* CFrame.Angles(
			0,
			math.rad(3 * math.sin(turn * 0.5)) * idling,
			math.rad(5 * math.sin(turn)) * idling
		)
end

const ShockHand: PowerTypes.HandAnimation = {
	EquipLength = 1.1,
	CastLength = 0.75,
	Idle = 2.5,
	GetPose = getPose,
}

return ShockHand
