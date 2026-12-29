--!strict
const GuiService = game:GetService("GuiService")

export type MuzzleFlash = {
	Bursts: { [ParticleEmitter]: number },
	Light: PointLight?,
	LightTime: number,
	Shots: number,
}

-- `interval` is the gun's time between shots.
local function newMuzzleFlash(muzzle: Attachment, interval: number): MuzzleFlash
	const bursts: { [ParticleEmitter]: number } = {}
	for _, child in muzzle:GetChildren() do
		if child:IsA("ParticleEmitter") then
			const count = child:GetAttribute("EmitCount")
			bursts[child] = if typeof(count) == "number" then count else 1
		end
	end
	return {
		Bursts = bursts,
		Light = muzzle:FindFirstChildWhichIsA("PointLight"),
		-- A fast gun keeps its light on between shots, so the room doesn't strobe.
		LightTime = if interval < 0.2 then interval + 0.05 else 0.05,
		Shots = 0,
	}
end

local function playMuzzleFlash(flash: MuzzleFlash)
	for emitter, count in flash.Bursts do
		emitter:Emit(count)
	end

	const light = flash.Light
	if not light or GuiService.ReducedMotionEnabled then
		return
	end
	flash.Shots += 1
	const shot = flash.Shots
	light.Enabled = true
	task.delay(flash.LightTime, function()
		-- A newer shot has its own timer.
		if flash.Shots == shot then
			light.Enabled = false
		end
	end)
end

return {
	newMuzzleFlash = newMuzzleFlash,
	playMuzzleFlash = playMuzzleFlash,
}
