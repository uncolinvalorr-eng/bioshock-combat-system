--!strict

export type PowerStats = {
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

return {}
