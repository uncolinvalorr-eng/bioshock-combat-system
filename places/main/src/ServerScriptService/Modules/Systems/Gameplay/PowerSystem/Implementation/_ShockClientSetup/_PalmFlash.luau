--!strict
-- A ball of light at the palm as the bolt leaves it.

const Debris = game:GetService("Debris")
const TweenService = game:GetService("TweenService")

const LIFE = 0.17
const RISE = 0.03
const SIZE = 0.3
const REACH = 0.35

return function(hand: BasePart, scale: number, isLively: boolean)
	const ball = Instance.new("Part")
	ball.Name = "PalmFlash"
	ball.Shape = Enum.PartType.Ball
	ball.Material = Enum.Material.Neon
	ball.Color = Color3.fromRGB(205, 230, 255)
	ball.Size = Vector3.one * SIZE * scale
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CastShadow = false
	ball.Massless = true
	const weld = Instance.new("Weld")
	weld.Part0 = hand
	weld.Part1 = ball
	-- Off the end of the hand, which is its bottom on an R15 rig.
	weld.C0 = CFrame.new(0, -REACH * scale, 0)
	weld.Parent = ball
	ball.Parent = hand
	Debris:AddItem(ball, LIFE)

	const fade =
		TweenInfo.new(LIFE - RISE, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, RISE)
	TweenService:Create(ball, fade, { Transparency = 1 }):Play()
	if isLively then
		const light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(120, 190, 255)
		light.Range = 8
		light.Brightness = 1.5
		light.Parent = ball
		TweenService:Create(light, fade, { Brightness = 0 }):Play()
	end
end
