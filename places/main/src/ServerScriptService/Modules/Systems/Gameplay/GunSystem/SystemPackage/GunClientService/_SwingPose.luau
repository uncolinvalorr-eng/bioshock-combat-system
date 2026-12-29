--!strict
-- The wrench's swing as key poses. The fist leads and the arm follows it, so the
-- wrench always turns in the hand and never around its own middle.

type Ease = "In" | "Out" | "Both"
type Key = { Time: number, Hand: Vector3, Turn: CFrame, Ease: Ease }

local function turn(pitch: number, yaw: number, roll: number): CFrame
	return CFrame.fromOrientation(math.rad(pitch), math.rad(yaw), math.rad(roll))
end

-- Hand is where the fist is, from where a gun rests. Ease is how the movement
-- toward a key goes. The hit lands at 0.2 seconds, at full speed.
const KEYS: { Key } = {
	{ Time = 0, Hand = Vector3.new(0.1, -0.14, 0.1), Turn = turn(60, 12, 55), Ease = "Both" },
	{ Time = 0.11, Hand = Vector3.new(0.34, 0.14, 0.28), Turn = turn(100, -15, 50), Ease = "Out" },
	{ Time = 0.2, Hand = Vector3.new(-0.42, 0.26, -0.2), Turn = turn(8, 38, 60), Ease = "In" },
	{
		Time = 0.32,
		Hand = Vector3.new(-1.22, -0.42, -0.15),
		Turn = turn(-35, 75, 60),
		Ease = "Out",
	},
	{ Time = 0.46, Hand = Vector3.new(-0.42, -1.02, 0.15), Turn = turn(10, 45, 58), Ease = "In" },
	{ Time = 0.62, Hand = Vector3.new(0.1, -0.14, 0.1), Turn = turn(60, 12, 55), Ease = "Out" },
}

local function ease(alpha: number, kind: Ease): number
	if kind == "In" then
		return alpha * alpha
	elseif kind == "Out" then
		return 1 - (1 - alpha) * (1 - alpha)
	end
	return alpha * alpha * (3 - 2 * alpha)
end

-- Returns the fist's place and turn this many seconds after the press.
return function(elapsed: number): CFrame
	for index = 2, #KEYS do
		const key = KEYS[index]
		if elapsed < key.Time then
			const last = KEYS[index - 1]
			const alpha = ease((elapsed - last.Time) / (key.Time - last.Time), key.Ease)
			return last.Turn:Lerp(key.Turn, alpha) + last.Hand:Lerp(key.Hand, alpha)
		end
	end
	return KEYS[1].Turn + KEYS[1].Hand
end
