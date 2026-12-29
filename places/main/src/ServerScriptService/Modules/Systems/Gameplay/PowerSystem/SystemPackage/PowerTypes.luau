--!strict

--[[
	Where an R15 arm is, in studs from the view's middle. Elbow is the way the
	elbow points, which also turns the palm. Wrist bends the hand on the arm.
]]
export type ArmPose = { Shoulder: Vector3, Hand: Vector3, Elbow: Vector3, Wrist: CFrame }

export type PowerStats = {
	-- What the HUD and the smaller touch button call it.
	Title: string,
	ShortTitle: string,
	-- Its place in the order the player switches through.
	Slot: number,
	Energy: number,
	-- Seconds between casts.
	Cooldown: number,
	-- Seconds the hand takes to come up. The aim counts when it ends.
	Windup: number,
	Range: number,
}

-- What a client says it cast. None of it is checked yet.
export type Claim = {
	Origin: unknown,
	HitPart: unknown,
}

-- What every client needs to draw a cast.
export type Shown = {
	-- Where the cast ended.
	To: Vector3,
	-- Everyone else it reached from there.
	Spread: { Vector3 },
}

export type Gesture = "Equip" | "Cast"

-- How the hand moves in first person.
export type HandAnimation = {
	-- Seconds each gesture takes, and how long the hand then stays up.
	EquipLength: number,
	CastLength: number,
	Idle: number,
	-- Where the hand is, some seconds after the gesture started. It carries on
	-- into the idle.
	GetPose: (gesture: Gesture, elapsed: number) -> ArmPose,
}

return {}
