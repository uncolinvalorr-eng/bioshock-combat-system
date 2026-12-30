--!strict
-- What comes out of a weapon: the flash and smoke of a shot, or a stream.

-- `scale` makes it larger for a weapon seen from outside. The player's own is
-- tiny and right in front of their eye.
local function newFlash(muzzle: Attachment, scale: number)
	const flash = Instance.new("ParticleEmitter")
	flash.Name = "Flash"
	flash.Texture = "rbxasset://textures/particles/explosion01_implosion_main.dds"
	flash.Lifetime = NumberRange.new(0.04, 0.06)
	flash.Speed = NumberRange.new(0)
	flash.Rotation = NumberRange.new(-180, 180)
	flash.Color = ColorSequence.new(Color3.fromRGB(255, 200, 120))
	flash.Brightness = 5
	flash.LightEmission = 1
	flash.LightInfluence = 0
	flash.Size = NumberSequence.new(0.6 * scale, 0.8 * scale)
	flash.Transparency = NumberSequence.new(0, 0.3)
	flash.LockedToPart = true
	flash.EmissionDirection = Enum.NormalId.Front
	flash.Enabled = false
	flash:SetAttribute("EmitCount", 1)
	flash.Parent = muzzle

	const smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Lifetime = NumberRange.new(0.4, 0.7)
	smoke.Speed = NumberRange.new(2, 4)
	smoke.SpreadAngle = Vector2.new(15, 15)
	smoke.Rotation = NumberRange.new(-180, 180)
	smoke.RotSpeed = NumberRange.new(-45, 45)
	smoke.Color = ColorSequence.new(Color3.fromRGB(120, 120, 120))
	smoke.LightInfluence = 1
	smoke.Size = NumberSequence.new(0.2 * scale, scale)
	smoke.Transparency = NumberSequence.new(0.7, 1)
	smoke.EmissionDirection = Enum.NormalId.Front
	smoke.Enabled = false
	smoke:SetAttribute("EmitCount", 2)
	smoke.Parent = muzzle

	const light = Instance.new("PointLight")
	light.Enabled = false
	light.Brightness = 2
	light.Range = 12
	light.Color = Color3.fromRGB(255, 200, 120)
	light.Parent = muzzle
end

local function newSpray(muzzle: Attachment, range: number): ParticleEmitter
	const spray = Instance.new("ParticleEmitter")
	spray.Name = "Spray"
	spray.Texture = "rbxasset://textures/particles/fire_main.dds"
	spray.Lifetime = NumberRange.new(0.35, 0.5)
	spray.Speed = NumberRange.new(range * 1.8, range * 2.1)
	spray.Rate = 70
	spray.SpreadAngle = Vector2.new(4, 4)
	spray.Drag = 1
	spray.Rotation = NumberRange.new(-180, 180)
	spray.RotSpeed = NumberRange.new(-120, 120)
	spray.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(190, 60, 20))
	spray.Brightness = 2
	spray.LightEmission = 0.8
	spray.LightInfluence = 0
	spray.Size = NumberSequence.new(0.08, 2.4)
	spray.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(0.6, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	spray.EmissionDirection = Enum.NormalId.Front
	spray.Enabled = false
	spray.Parent = muzzle
	return spray
end

return {
	newFlash = newFlash,
	newSpray = newSpray,
}
