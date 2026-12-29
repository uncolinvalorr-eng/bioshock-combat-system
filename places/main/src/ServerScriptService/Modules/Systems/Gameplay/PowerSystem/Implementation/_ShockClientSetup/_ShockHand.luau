--!strict
-- How the left R15 arm moves with the shock in it.

const HandGestures = require("../_HandGestures")

const pose = HandGestures.pose

-- Up at the left with the palm turned in, so the sparks on it can be seen.
const SHOULDER = Vector3.new(-1.3, -0.15, -0.2)
const IDLE = pose(SHOULDER, Vector3.new(-1.1, 0.72, -0.65), Vector3.new(-0.5, -0.3, 1), 5, 0)

-- Dips, then is thrown at the crosshair and held out. The bolt leaves at 0.15.
const THROWN = Vector3.new(-1.4, -0.05, -0.2)
const CAST: { HandGestures.Key } = {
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
const EQUIP: { HandGestures.Key } = {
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

return HandGestures.newHandAnimation(EQUIP, CAST, 2.5)
