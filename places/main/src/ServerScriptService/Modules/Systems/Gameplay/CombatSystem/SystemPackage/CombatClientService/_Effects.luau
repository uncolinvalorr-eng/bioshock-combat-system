--!strict

const Debris = game:GetService("Debris")
const TweenService = game:GetService("TweenService")

const NUMBER_TIME = 0.6
const RING_TIME = 0.35
const NUMBER_COLOR = Color3.fromRGB(255, 226, 92)
const BLOCKED_COLOR = Color3.fromRGB(200, 200, 200)

local Module = {}

function Module.showNumber(position: Vector3, amount: number)
	const anchor = Instance.new("Attachment")
	-- A random shift keeps the numbers of one swing from covering each other.
	anchor.Position = position + Vector3.new(math.random() * 2 - 1, 1, math.random() * 2 - 1)

	const billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(90, 34)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0

	const label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 24
	label.TextStrokeTransparency = 0.3
	label.Text = if amount > 0 then tostring(math.round(amount)) else "Immune"
	label.TextColor3 = if amount > 0 then NUMBER_COLOR else BLOCKED_COLOR
	label.Parent = billboard
	billboard.Parent = anchor
	anchor.Parent = workspace.Terrain

	const info = TweenInfo.new(NUMBER_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(anchor, info, { Position = anchor.Position + Vector3.yAxis * 3 }):Play()
	TweenService:Create(
		label,
		TweenInfo.new(NUMBER_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ TextTransparency = 1, TextStrokeTransparency = 1 }
	):Play()
	Debris:AddItem(anchor, NUMBER_TIME)
end

--[[
	A ring that grows along the floor to the edge of an all-around attack.
]]
function Module.showRing(feet: Vector3, radius: number)
	const ring = Instance.new("Part")
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring.Material = Enum.Material.Neon
	ring.Color = Color3.fromRGB(120, 200, 255)
	ring.Transparency = 0.35
	-- Above the height of a boss's danger area, so the two never flicker.
	ring.Size = Vector3.new(0.2, 2, 2)
	ring.CFrame = CFrame.new(feet + Vector3.yAxis * 0.5) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Parent = workspace
	TweenService:Create(
		ring,
		TweenInfo.new(RING_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(0.2, radius * 2, radius * 2), Transparency = 1 }
	):Play()
	Debris:AddItem(ring, RING_TIME)
end

return Module
