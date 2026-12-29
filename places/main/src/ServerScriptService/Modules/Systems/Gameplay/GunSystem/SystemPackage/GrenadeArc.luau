--!strict
-- The path of a grenade, the same on the server and on every screen.

const SPEED = 95
const LIFT = 8
const FALL = 90

const GrenadeArc = {
	-- Seconds until it explodes in the air.
	Fuse = 4,
}

function GrenadeArc.getVelocity(aim: Vector3): Vector3
	return aim * SPEED + Vector3.yAxis * LIFT
end

function GrenadeArc.getPosition(from: Vector3, velocity: Vector3, elapsed: number): Vector3
	return from + velocity * elapsed - Vector3.yAxis * (FALL / 2 * elapsed ^ 2)
end

return GrenadeArc
