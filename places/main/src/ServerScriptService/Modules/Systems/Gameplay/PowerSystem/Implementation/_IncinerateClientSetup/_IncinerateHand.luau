--!strict
-- How the left R15 arm moves with the fire in it: it cups a flame, draws it in,
-- snaps it at the crosshair, then drops out of sight and comes back relit.

const HandGestures = require("../_HandGestures")

const pose = HandGestures.pose

const SHOULDER = Vector3.new(-1.3, -0.15, -0.2)
const THROWN = Vector3.new(-1.4, -0.05, -0.2)
-- The elbow is straight below the hand, so the arm stands up like a torch.
const IDLE = pose(SHOULDER, Vector3.new(-1.2, 0.65, -0.8), Vector3.new(0, -1, -0.3), 6, 0)
const BELOW = pose(SHOULDER, Vector3.new(-1.2, -0.3, -0.3), Vector3.new(-0.5, -0.3, 1), 0, 0)

-- The elbow swings from one side to the other between 0.18 and 0.28, which rolls
-- the whole arm over. That roll is the snap. The fire leaves at 0.3.
const CAST: { HandGestures.Key } = {
	{ Time = 0, Pose = IDLE },
	{
		Time = 0.18,
		Pose = pose(SHOULDER, Vector3.new(-1.12, 0.42, -0.35), Vector3.new(0.5, -0.3, 1), -12, 0),
	},
	{
		Time = 0.28,
		Pose = pose(THROWN, Vector3.new(-1.02, 0.74, -1.02), Vector3.new(-0.9, -0.8, 0.2), 18, 0),
	},
	{
		Time = 0.65,
		Pose = pose(THROWN, Vector3.new(-1.04, 0.71, -0.98), Vector3.new(-0.9, -0.8, 0.2), 14, 0),
	},
	{ Time = 0.88, Pose = BELOW },
	{ Time = 1.25, Pose = IDLE },
}
-- Comes up low, turns over once with nothing in it, then the flame takes.
const EQUIP: { HandGestures.Key } = {
	{ Time = 0, Pose = BELOW },
	{
		Time = 0.3,
		Pose = pose(SHOULDER, Vector3.new(-1.05, 0.5, -0.65), Vector3.new(-1, 0, 0.1), 0, 0),
	},
	{
		Time = 0.7,
		Pose = pose(SHOULDER, Vector3.new(-1, 0.6, -0.68), Vector3.new(0.5, -0.3, 1), -8, 0),
	},
	{ Time = 1.2, Pose = IDLE },
}

return HandGestures.newHandAnimation(EQUIP, CAST, 2.5)
