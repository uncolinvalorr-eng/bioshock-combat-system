--!strict
-- The reload table in first-person.md as key poses, at 30 frames a second.
-- Gun and magazine poses are offsets from where they rest.

const GunTypes = require("../GunTypes")

type Key = { Frame: number, Value: CFrame }

const END_FRAME = 94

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

-- A bottle in front of the gun slides forward before it drops.
const BOTTLE: { Key } = {
	{ Frame = 12, Value = CFrame.identity },
	{ Frame = 17, Value = pose(0, 0, -0.25, 0, 0, 25) },
	{ Frame = 24, Value = pose(-0.6, -1.7, -0.1, -20, 0, 40) },
	{ Frame = 37, Value = pose(-0.6, -1.7, -0.1, -20, 0, 40) },
	{ Frame = 49, Value = pose(0, -0.06, -0.3, -4, 0, 40) },
	{ Frame = 54, Value = pose(0, 0, -0.06, 0, 0, 40) },
	{ Frame = 60, Value = CFrame.identity },
}
-- A revolver's drum swings out on its left. The hand leaves for new bullets.
const DRUM: { Key } = {
	{ Frame = 12, Value = CFrame.identity },
	{ Frame = 18, Value = pose(-0.3, -0.06, 0, 0, 0, 40) },
	{ Frame = 52, Value = pose(-0.3, -0.06, 0, 0, 0, 160) },
	{ Frame = 60, Value = CFrame.identity },
}
const DRUM_HAND: { Key } = {
	{ Frame = 20, Value = CFrame.identity },
	{ Frame = 30, Value = pose(-0.4, -1.4, 0.4, 0, 0, 0) },
	{ Frame = 36, Value = pose(-0.4, -1.4, 0.4, 0, 0, 0) },
	{ Frame = 46, Value = CFrame.identity },
}
-- Shells go in under the gun one at a time, then the pump slides once.
const SHELL_HAND: { Key } = {
	{ Frame = 14, Value = pose(-0.1, -0.9, 0.3, 0, 0, 0) },
	{ Frame = 22, Value = CFrame.identity },
	{ Frame = 32, Value = pose(-0.1, -0.9, 0.3, 0, 0, 0) },
	{ Frame = 40, Value = CFrame.identity },
	{ Frame = 50, Value = pose(-0.1, -0.9, 0.3, 0, 0, 0) },
	{ Frame = 58, Value = CFrame.identity },
	{ Frame = 66, Value = pose(0, -0.1, 0, 0, 0, 0) },
}
const PUMP: { Key } = {
	{ Frame = 78, Value = CFrame.identity },
	{ Frame = 83, Value = pose(0, 0, 0.22, 0, 0, 0) },
	{ Frame = 89, Value = CFrame.identity },
}
-- The hand pulls the string back, then lays a new bolt on the rail.
const STRING_HAND: { Key } = {
	{ Frame = 14, Value = pose(0, 0, -0.75, 0, 0, 0) },
	{ Frame = 34, Value = CFrame.identity },
	{ Frame = 46, Value = pose(-0.5, -1.4, 0.2, 0, 0, 0) },
	{ Frame = 60, Value = pose(0, 0.02, -0.3, 0, 0, 0) },
	{ Frame = 70, Value = pose(0, 0.02, -0.3, 0, 0, 0) },
}
const DART: { Key } = {
	{ Frame = 46, Value = pose(-0.5, -1.4, 0.5, 0, 0, 0) },
	{ Frame = 60, Value = pose(0, 0.05, -0.1, 0, 0, 0) },
	{ Frame = 68, Value = CFrame.identity },
}
const PARTS: { [GunTypes.Handling]: { Key }? } = {
	Magazine = MAGAZINE,
	Bottle = BOTTLE,
	Drum = DRUM,
	Shells = PUMP,
	Bow = DART,
}
const HANDS: { [GunTypes.Handling]: { Key }? } = {
	Drum = DRUM_HAND,
	Shells = SHELL_HAND,
	Bow = STRING_HAND,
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

export type Hold = {
	-- Where the left hand is when nothing is being reloaded.
	Rest: Vector3,
	-- The point the reloaded part turns on, and where the hand takes hold.
	Pivot: Vector3,
	Grip: Vector3,
}

--[[
	How the gun, the part being replaced, and the left hand move. `alpha` runs from
	0 to 1 over the whole reload.
]]
return function(handling: GunTypes.Handling, alpha: number, hold: Hold): (CFrame, CFrame, Vector3)
	const frame = alpha * END_FRAME
	const partKeys = PARTS[handling]
	const part = if partKeys then sample(partKeys, frame) else CFrame.identity
	const handKeys = HANDS[handling]
	const grip = if handKeys
		then hold.Grip + sample(handKeys, frame).Position
		else (CFrame.new(hold.Pivot) * part) * (hold.Grip - hold.Pivot)

	const reach = hold.Rest + Vector3.new(-0.25, -0.1, 0.05)
	local hand = hold.Rest
	if frame < 5 then
		hand = hold.Rest:Lerp(reach, frame / 5)
	elseif frame < 11 then
		hand = reach:Lerp(grip, (frame - 5) / 6)
	elseif frame < 72 then
		hand = grip
	elseif frame < 78 then
		hand = grip:Lerp(hold.Rest, (frame - 72) / 6)
	end
	return sample(GUN, frame), part, hand
end
