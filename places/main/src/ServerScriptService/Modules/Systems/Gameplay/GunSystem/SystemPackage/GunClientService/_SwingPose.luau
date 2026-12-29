--!strict
-- The wrench's two swings as key poses with a smooth curve through them. The
-- fist and the wrench have their own keys, so the wrench can trail the fist on
-- the way back and whip past it on the way through.

type Key = { Time: number, Value: Vector3 }
type Swing = { Hand: { Key }, Turn: { Key }, Roll: { Key } }
export type SwingMoment = {
	-- 1 goes from right to left, and 2 comes back.
	Swing: number,
	SinceStart: number,
	-- How long after the swing before it this one started.
	Gap: number,
	Time: number,
}

const BLEND_TIME = 0.11

local function key(time: number, x: number, y: number, z: number): Key
	return { Time = time, Value = Vector3.new(x, y, z) }
end

-- Hand is where the fist is, from where a gun rests. Turn is the wrench's pitch,
-- yaw, and roll in degrees. Roll is how the view tilts. Both hits land at 0.2.
const REST_HAND = Vector3.new(0, -0.08, 0.15)
-- The front of the wrench faces the player, with the toothed bar behind it on the
-- left. The same roll runs through both swings, because a fist can't let the
-- handle spin.
const REST_TURN = Vector3.new(62, -54, 280)
-- The forearm comes in from the lower right at rest. It moves in behind the fist
-- as that crosses the view, and drops as the fist rises, which keeps the arm's cut end out of sight.
const REST_SHOULDER = Vector3.new(1.5, -0.9, 1)
const SWING_SHOULDER = Vector3.new(1.1, -1, 1.6)
const CROSSED_AT = -0.6
const SHOULDER_DROP = 7
const SWINGS: { Swing } = {
	{
		Hand = {
			key(0, 0, -0.08, 0.15),
			key(0.05, 0.06, -0.08, 0.22),
			key(0.13, 0.3, 0.2, 0.32),
			key(0.2, 0, 0.22, -0.15),
			key(0.27, -0.65, -0.1, -0.2),
			key(0.38, -1.02, -0.36, -0.02),
			key(0.52, -0.96, -0.46, 0.08),
			key(0.75, -0.4, -0.34, 0.2),
			key(0.93, 0.03, -0.1, 0.16),
			key(1.05, 0, -0.08, 0.15),
		},
		Turn = {
			key(0, 62, -54, 280),
			key(0.06, 72, -72, 280),
			key(0.145, 64, -112, 280),
			key(0.2, 16, 58, 290),
			key(0.245, -2, 88, 294),
			key(0.33, -14, 106, 296),
			key(0.47, -15, 108, 295),
			key(0.75, 34, 20, 286),
			key(0.95, 64, -57, 279),
			key(1.05, 62, -54, 280),
		},
		Roll = {
			key(0, 0, 0, 0),
			key(0.13, -0.9, 0, 0),
			key(0.24, 1.8, 0, 0),
			key(0.55, 0, 0, 0),
		},
	},
	{
		Hand = {
			key(0, -1, -0.36, 0.05),
			key(0.13, -1.05, -0.02, 0.15),
			key(0.2, -0.45, 0.14, -0.25),
			key(0.27, 0.14, 0.18, -0.1),
			key(0.38, 0.26, 0.08, 0.16),
			key(0.52, 0.22, -0.03, 0.2),
			key(0.75, 0.05, -0.09, 0.17),
			key(0.9, 0, -0.08, 0.15),
		},
		Turn = {
			key(0, -10, 100, 294),
			key(0.14, 24, 116, 292),
			key(0.2, 16, 34, 286),
			key(0.245, 22, -14, 280),
			key(0.33, 42, -72, 276),
			key(0.47, 56, -84, 277),
			key(0.75, 64, -66, 280),
			key(0.9, 62, -54, 280),
		},
		Roll = {
			key(0, 0, 0, 0),
			key(0.13, 0.9, 0, 0),
			key(0.24, -1.6, 0, 0),
			key(0.55, 0, 0, 0),
		},
	},
}

-- How fast the curve moves through a key. It is still at both ends.
local function getSlope(keys: { Key }, index: number): Vector3
	const before, after = keys[index - 1], keys[index + 1]
	if not before or not after then
		return Vector3.zero
	end
	return (after.Value - before.Value) / (after.Time - before.Time)
end

local function read(keys: { Key }, time: number): Vector3
	for index = 2, #keys do
		const to = keys[index]
		if time < to.Time then
			const from = keys[index - 1]
			const length = to.Time - from.Time
			const part = math.max(0, time - from.Time) / length
			const part2, part3 = part * part, part * part * part
			return from.Value * (2 * part3 - 3 * part2 + 1)
				+ getSlope(keys, index - 1) * length * (part3 - 2 * part2 + part)
				+ to.Value * (3 * part2 - 2 * part3)
				+ getSlope(keys, index) * length * (part3 - part2)
		end
	end
	return keys[#keys].Value
end

local function toPose(hand: Vector3, turn: Vector3): CFrame
	return CFrame.fromOrientation(math.rad(turn.X), math.rad(turn.Y), math.rad(turn.Z)) + hand
end

-- Returns the fist's place and turn, the shoulder, and how far the view tilts in
-- degrees.
return function(moment: SwingMoment): (CFrame, Vector3, number)
	const swing = SWINGS[moment.Swing]
	const elapsed = moment.SinceStart
	local hand, turn = REST_HAND, REST_TURN
	local roll = 0
	if swing then
		hand, turn = read(swing.Hand, elapsed), read(swing.Turn, elapsed)
		roll = read(swing.Roll, elapsed).X
		if elapsed < BLEND_TIME then
			-- Carries on from wherever the swing before had got to.
			const last = SWINGS[3 - moment.Swing]
			const part = elapsed / BLEND_TIME
			const blend = part * part * (3 - 2 * part)
			hand = read(last.Hand, moment.Gap + elapsed):Lerp(hand, blend)
			turn = read(last.Turn, moment.Gap + elapsed):Lerp(turn, blend)
		end
	end
	const uncrossed = math.clamp((hand.X - CROSSED_AT) / (REST_HAND.X - CROSSED_AT), 0, 1)
	const near = uncrossed * uncrossed * (3 - 2 * uncrossed)
	const lift = math.max(0, hand.Y - REST_HAND.Y)
	const shoulder = SWING_SHOULDER:Lerp(REST_SHOULDER, near) - Vector3.yAxis * SHOULDER_DROP * lift
	-- Breathing, so the arm is never frozen.
	const breath = math.sin(moment.Time * 1.7)
	hand += Vector3.yAxis * 0.012 * breath
	turn += Vector3.new(1.2 * breath, 0.8 * math.sin(moment.Time * 1.1), 0)
	return toPose(hand, turn), shoulder, roll
end
