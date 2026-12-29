--!strict
-- Higher returns to rest sooner. At 14, most of the kick is gone after 0.3 seconds.
const RECOIL_SPEED = 14

export type Recoil = { Position: Vector2, Velocity: Vector2 }

-- `peak` is how far one shot tilts the view, in degrees: X is up, Y is to the left.
local function addRecoil(recoil: Recoil, peak: Vector2)
	recoil.Velocity += peak * math.rad(1) * RECOIL_SPEED * math.exp(1)
end

-- Call once a frame, after the camera moves and before the view model does.
local function applyRecoil(recoil: Recoil, camera: Camera, deltaTime: number)
	const before = recoil.Position
	const decay = math.exp(-RECOIL_SPEED * deltaTime)
	const drift = recoil.Velocity + before * RECOIL_SPEED
	recoil.Position = (before + drift * deltaTime) * decay
	recoil.Velocity = (recoil.Velocity - drift * RECOIL_SPEED * deltaTime) * decay

	const change = recoil.Position - before
	camera.CFrame *= CFrame.Angles(change.X, change.Y, 0)
end

return {
	addRecoil = addRecoil,
	applyRecoil = applyRecoil,
}
