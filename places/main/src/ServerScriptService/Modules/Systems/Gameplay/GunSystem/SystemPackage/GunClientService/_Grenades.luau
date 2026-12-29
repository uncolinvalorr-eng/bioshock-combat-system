--!strict
-- Draws the grenades and explosions the server reports.

const Debris = game:GetService("Debris")
const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")

const GrenadeArc = require("../GrenadeArc")
const GunNetwork = require("../GunNetwork")

type Grenade = { Part: Part, From: Vector3, Velocity: Vector3, StartedAt: number }

const SPIN = 9

const grenades: { [number]: Grenade } = {}

local function newPart(): Part
	const part = Instance.new("Part")
	part.Name = "Grenade"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.75, 0.42, 0.42)
	part.Material = Enum.Material.Metal
	part.Color = Color3.fromRGB(158, 118, 62)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	return part
end

local function explode(position: Vector3, effects: Folder, sound: Sound)
	const explosion = Instance.new("Explosion")
	-- Only for looks. The server deals the damage.
	explosion.BlastPressure = 0
	explosion.DestroyJointRadiusPercent = 0
	explosion.ExplosionType = Enum.ExplosionType.NoCraters
	explosion.BlastRadius = 8
	explosion.Position = position
	explosion.Parent = effects

	const point = Instance.new("Attachment")
	point.Parent = workspace.Terrain
	point.WorldPosition = position
	const copy = sound:Clone()
	copy.RollOffMaxDistance = 200
	copy.Parent = point
	copy:Play()
	if not GuiService.ReducedMotionEnabled then
		const light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 180, 90)
		light.Brightness = 4
		light.Range = 30
		light.Parent = point
		Debris:AddItem(light, 0.12)
	end
	Debris:AddItem(point, 4)
end

return function(effects: Folder, sound: Sound)
	GunNetwork.Grenade.OnClientEvent:Connect(
		function(event: string, id: number, position: Vector3, velocity: Vector3?)
			const grenade = grenades[id]
			if event == "Launched" and velocity then
				const part = newPart()
				part.Parent = effects
				grenades[id] = {
					Part = part,
					From = position,
					Velocity = velocity,
					StartedAt = os.clock(),
				}
			elseif event == "Exploded" then
				if grenade then
					grenade.Part:Destroy()
					grenades[id] = nil
				end
				explode(position, effects, sound)
			end
		end
	)
	RunService.PreRender:Connect(function()
		for id, grenade in grenades do
			const elapsed = os.clock() - grenade.StartedAt
			-- In case the server's report never comes.
			if elapsed > GrenadeArc.Fuse + 1 then
				grenade.Part:Destroy()
				grenades[id] = nil
				continue
			end
			const position = GrenadeArc.getPosition(grenade.From, grenade.Velocity, elapsed)
			-- It starts at the eye, so it's hidden until it has cleared the view.
			grenade.Part.Transparency = if elapsed < 0.05 then 1 else 0
			grenade.Part.CFrame = CFrame.lookAlong(position, grenade.Velocity)
				* CFrame.Angles(-elapsed * SPIN, math.pi / 2, 0)
		end
	end)
end
