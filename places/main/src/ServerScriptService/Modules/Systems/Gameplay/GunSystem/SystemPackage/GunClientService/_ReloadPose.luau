--!strict
-- The reload table in first-person.md as key poses, at 30 frames a second.
-- Gun and magazine poses are offsets from where they rest.

type Key = { Frame: number, Value: CFrame }

const END_FRAME = 94
const HAND_REST = Vector3.new(0, -0.36, -0.75)
const MAGAZINE_GRIP = Vector3.new(0, -0.72, -0.15)

local function pose(
	x: number,
	y: number,
	z: number,
	pitch: number,
	yaw: number,
	roll: number
): CFrame
	return CFrame.new(x, y, z)
		* CFrame.fromOrientation(math.rad(pitch), math.rad(yaw), math.rad(roll))
end

const GUN: { Key } = {
	{ Frame = 0, Value = CFrame.identity },
	{ Frame = 6, Value = pose(0, 0.02, 0, 4, 4, -5) },
	{ Frame = 13, Value = pose(-0.04, 0.06, 0.05, 12, 12, -20) },
	{ Frame = 16, Value = pose(-0.04, -0.02, 0.05, 8, 12, -23) },
	{ Frame = 21, Value = pose(-0.04, 0.05, 0.05, 13, 12, -21) },
	{ Frame = 36, Value = pose(-0.04, 0.05, 0.05, 13, 14, -22) },
	{ Frame = 56, Value = pose(-0.05, 0.06, 0.05, 15, 20, -30) },
	{ Frame = 60, Value = pose(-0.05, 0.13, 0.05, 18, 20, -31) },
	{ Frame = 65, Value = pose(-0.05, 0.06, 0.05, 14, 20, -30) },
	{ Frame = 72, Value = pose(-0.03, 0.05, 0.03, 9, 10, -16) },
	{ Frame = 82, Value = pose(0, -0.02, 0, -1.5, -1, 2) },
	{ Frame = 88, Value = pose(0, 0.005, 0, 0.5, 0, -0.5) },
	{ Frame = END_FRAME, Value = CFrame.identity },
}
const MAGAZINE: { Key } = {
	{ Frame = 12, Value = CFrame.identity },
	{ Frame = 15, Value = pose(0, -0.4, 0, 0, 0, 0) },
	{ Frame = 20, Value = pose(-0.5, -1.7, 0.5, 20, 0, 0) },
	{ Frame = 37, Value = pose(-0.6, -1.7, 0.5, 20, 0, 0) },
	{ Frame = 47, Value = pose(-0.08, -0.75, 0.08, 12, 0, 6) },
	{ Frame = 51, Value = pose(0, -0.42, 0.02, 7, 0, 0) },
	{ Frame = 54, Value = pose(0, -0.2, 0, 0, 0, 0) },
	{ Frame = 57, Value = pose(0, -0.19, 0, 0, 0, 0) },
	{ Frame = 60, Value = CFrame.identity },
}

local function sample(keys: { Key }, frame: number): CFrame
	local before = keys[1]
	for _, key in keys do
		if key.Frame >= frame then
			const span = key.Frame - before.Frame
			const alpha = if span > 0 then (frame - before.Frame) / span else 1
			return before.Value:Lerp(key.Value, alpha * alpha * (3 - 2 * alpha))
		end
		before = key
	end
	return before.Value
end

-- `alpha` runs from 0 to 1 over the whole reload.
return function(alpha: number): (CFrame, CFrame, Vector3)
	const frame = alpha * END_FRAME
	const magazine = sample(MAGAZINE, frame)
	const grip = (CFrame.new(0, -0.38, -0.15) * magazine)
		* (MAGAZINE_GRIP - Vector3.new(0, -0.38, -0.15))

	local hand = HAND_REST
	if frame < 5 then
		hand = HAND_REST:Lerp(HAND_REST + Vector3.new(-0.25, -0.1, 0.05), frame / 5)
	elseif frame < 11 then
		hand = (HAND_REST + Vector3.new(-0.25, -0.1, 0.05)):Lerp(grip, (frame - 5) / 6)
	elseif frame < 72 then
		hand = grip
	elseif frame < 78 then
		hand = grip:Lerp(HAND_REST, (frame - 72) / 6)
	end
	return sample(GUN, frame), magazine, hand
end
