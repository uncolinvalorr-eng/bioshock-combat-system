--!strict
-- Turns what a weapon is doing into where its parts and the left hand go.

const GunTypes = require("../GunTypes")
const getSwingPose = require("./_SwingPose")
const reloadPose = require("./_ReloadPose")

export type Points = {
	-- All in the gun's own space, where the right hand is always in one place.
	RightHand: Vector3,
	LeftHand: Vector3?,
	Pivots: { [string]: Vector3 },
}
export type Moment = {
	-- From 0 to 1 while reloading.
	Reload: number?,
	-- Seconds since the last attack, and how many there have been.
	SinceShot: number,
	Shots: number,
	-- Which of the two swings this is, and how long after the last one it began.
	-- 0 is no swing yet.
	Swing: number,
	Gap: number,
	Ammo: number,
	IsFiring: boolean,
	Time: number,
}
export type WeaponPose = {
	Gun: CFrame,
	Hand: Vector3,
	-- Where the right arm comes from, when not from the usual place.
	RightShoulder: Vector3?,
	-- How far the view tilts, in degrees.
	Roll: number,
	Parts: { [string]: CFrame },
	-- How far a bow's string is pulled, from 0 to 1.
	Draw: number,
	Hidden: string?,
}

-- Where the left hand waits when the weapon needs only one.
const LOWERED = Vector3.new(-0.7, -1.6, 0)
const RELOADED: { [GunTypes.Handling]: { Part: string, Grip: Vector3 }? } = {
	Magazine = { Part = "Magazine", Grip = Vector3.new(0, -0.3, 0) },
	Bottle = { Part = "Bottle", Grip = Vector3.new(0, -0.2, -0.2) },
	Drum = { Part = "Drum", Grip = Vector3.new(-0.4, -0.06, 0) },
	Shells = { Part = "Pump", Grip = Vector3.new(0, -0.12, 0.85) },
	Bow = { Part = "Dart", Grip = Vector3.new(0, 0.1, 0) },
}

-- Rises to 1 over `up` seconds, then falls back over `down`.
local function bump(elapsed: number, wait: number, up: number, down: number): number
	const now = elapsed - wait
	if now <= 0 or now >= up + down then
		return 0
	end
	const part = if now < up then now / up else 1 - (now - up) / down
	return part * part * (3 - 2 * part)
end

return function(handling: GunTypes.Handling, points: Points, moment: Moment): WeaponPose
	const reloaded = RELOADED[handling]
	const pivot = if reloaded then points.Pivots[reloaded.Part] else nil
	const rest = points.LeftHand or LOWERED
	const parts: { [string]: CFrame } = {}
	local gun, hand = CFrame.identity, rest
	const reload = moment.Reload
	if reloaded and pivot then
		const hold = { Rest = rest, Pivot = pivot, Grip = pivot + reloaded.Grip }
		gun, parts[reloaded.Part], hand = reloadPose(handling, reload or 0, hold)
	end

	const elapsed = moment.SinceShot
	parts.Trigger = CFrame.Angles(math.rad(-18) * bump(elapsed, 0, 0.03, 0.12), 0, 0)
	local draw = 1
	local hidden: string? = nil
	local rightShoulder: Vector3? = nil
	local roll = 0
	if handling == "Magazine" then
		parts.Bolt = CFrame.new(0, 0, 0.12 * bump(elapsed, 0, 0.02, 0.06))
	elseif handling == "Drum" then
		-- Each shot turns the drum by one of its six holes.
		const turned = moment.Shots - 1 + math.clamp(elapsed / 0.12, 0, 1)
		parts.Drum *= CFrame.Angles(0, 0, math.rad(60) * turned)
		parts.Hammer = CFrame.Angles(math.rad(30) * bump(elapsed, 0.05, 0.08, 0.05), 0, 0)
	elseif handling == "Shells" then
		const slide = 0.22 * bump(elapsed, 0.28, 0.14, 0.18)
		parts.Pump *= CFrame.new(0, 0, slide)
		-- The left hand is what moves the pump.
		if not reload then
			hand += Vector3.zAxis * slide
		else
			hand += Vector3.zAxis * (if reload > 0.83 then parts.Pump.Position.Z else 0)
		end
		parts.Bolt = CFrame.new(0, 0, parts.Pump.Position.Z)
	elseif handling == "Bow" then
		if reload then
			const frame = reload * 94
			draw = math.clamp((frame - 14) / 20, 0, 1)
			parts.Crank = CFrame.Angles(-draw * 4 * math.pi, 0, 0)
			hidden = if frame < 46 then "Dart" else nil
		elseif moment.Ammo <= 0 then
			draw = 0
			hidden = "Dart"
		end
	elseif handling == "Bottle" then
		parts.Valve = CFrame.Angles(0, if moment.IsFiring then moment.Time * 6 else 0, 0)
	elseif handling == "Melee" then
		const fist, shoulder, tilt = getSwingPose({
			Swing = moment.Swing,
			SinceStart = elapsed,
			Gap = moment.Gap,
			Time = moment.Time,
		})
		gun = fist * CFrame.new(-points.RightHand)
		rightShoulder = shoulder
		roll = tilt
	end
	return {
		Gun = gun,
		Hand = hand,
		RightShoulder = rightShoulder,
		Roll = roll,
		Parts = parts,
		Draw = draw,
		Hidden = hidden,
	}
end
