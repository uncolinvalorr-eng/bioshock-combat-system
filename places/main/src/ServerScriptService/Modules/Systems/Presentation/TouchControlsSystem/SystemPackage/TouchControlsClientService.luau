--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const TweenService = game:GetService("TweenService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const create = Vide.create
const source = Vide.source

const CREAM = Color3.fromRGB(240, 228, 200)
const BRASS = Color3.fromRGB(190, 146, 78)
const PANEL = Color3.fromRGB(16, 20, 22)
const DECO = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.Bold)

-- Roblox draws its jump button 70 wide on screens up to this short side, and
-- 120 wide and further from the corner on larger ones.
const SMALL_SHORT_SIDE = 500
-- Growing the buttons as much as the jump button covered half of a small tablet.
-- Under 1.34, Aim touches the jump button.
const LARGE_SCALE = 1.4
-- Keeps the group centered on the larger jump button.
const LARGE_SHIFT = Vector2.new(26, 73)
-- A held button grows, so it shows around the thumb. Any more and Aim touches the
-- jump button on a tablet.
const HELD_SCALE = 1.1
const HELD_PERIOD = 0.12

-- Thumb is the bottom right corner, around Roblox's jump button. The top corners
-- hold what a player taps less often, so the thumb has room to aim.
type Corner = "Thumb" | "TopLeft" | "TopRight"

type ButtonProps = {
	Name: string,
	Text: string | () -> string,
	Corner: Corner,
	Size: Vector2,
	-- From the corner toward the middle of the screen.
	Center: Vector2,
	-- Replaces Center where the health bars and ammo use their larger layout.
	TabletCenter: Vector2?,
	-- Lights the button while a toggle is on.
	IsOn: (() -> boolean)?,
	-- Hides the button while it can't do anything.
	IsShown: (() -> boolean)?,
	-- Seconds until the button works again after LastUsedAt, an os.clock time.
	Cooldown: number?,
	LastUsedAt: (() -> number)?,
	Pressed: () -> (),
	Released: (() -> ())?,
}

const buttons: { ButtonProps } = {}
const isPlaying = source(false)
-- What each finger on a button does when it lifts.
const releases: { [InputObject]: () -> () } = {}

local Module = {}

function Module:AddButton(props: ButtonProps)
	table.insert(buttons, props)
end

type ShadeProps = {
	Size: Vector2,
	Cooldown: number,
	LastUsedAt: () -> number,
}

-- A dark cover that drains downward until the button works again.
local function cooldownShade(props: ShadeProps): Frame
	const clip = create("Frame")({
		Name = "Cooldown",
		Active = false,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,

		create("Frame")({
			Active = false,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			-- In pixels, so it stays round while the frame around it shrinks.
			Size = UDim2.fromOffset(props.Size.X, props.Size.Y),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.35,
			create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
		}),
	}) :: Frame

	Vide.effect(function()
		const left = props.LastUsedAt() + props.Cooldown - os.clock()
		if left <= 0 then
			return
		end
		clip.Size = UDim2.fromScale(1, left / props.Cooldown)
		const drain = TweenService:Create(
			clip,
			TweenInfo.new(left, Enum.EasingStyle.Linear),
			{ Size = UDim2.fromScale(1, 0) }
		)
		drain:Play()
		Vide.cleanup(function()
			drain:Cancel()
		end)
	end)

	return clip
end

local function touchButton(props: ButtonProps): Frame
	const isHeld = source(false)
	local function isLit(): boolean
		return isHeld() or (props.IsOn ~= nil and props.IsOn())
	end

	const scale = Vide.spring(function()
		return if isHeld() and not GuiService.ReducedMotionEnabled then HELD_SCALE else 1
	end, HELD_PERIOD)

	-- A frame that isn't Active lets the same finger keep turning the camera, so
	-- a player can fire and aim with one thumb.
	return create("Frame")({
		Name = props.Name,
		Active = false,
		Visible = if props.IsShown then props.IsShown else true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = function()
			const center = if Screen.isPhone()
				then props.Center
				else props.TabletCenter or props.Center
			return UDim2.fromOffset(
				if props.Corner == "TopLeft" then center.X else -center.X,
				if props.Corner == "Thumb" then -center.Y else center.Y
			)
		end,
		Size = UDim2.fromOffset(props.Size.X, props.Size.Y),
		BackgroundColor3 = function()
			return if isLit() then BRASS else PANEL
		end,
		BackgroundTransparency = function()
			return if isLit() then 0.15 else 0.45
		end,
		InputBegan = function(input: InputObject)
			if
				input.UserInputType ~= Enum.UserInputType.Touch
				or input.UserInputState ~= Enum.UserInputState.Begin
			then
				return
			end
			isHeld(true)
			props.Pressed()
			releases[input] = function()
				isHeld(false)
				if props.Released then
					props.Released()
				end
			end
		end,

		create("UIScale")({ Scale = scale }),
		create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
		create("UIStroke")({ Color = BRASS, Thickness = 2 }),
		create("TextLabel")({
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = props.Text,
			FontFace = DECO,
			TextSize = if props.Size.Y > 70 then 20 else 13,
			TextColor3 = function()
				return if isLit() then PANEL else CREAM
			end,
		}),
		if props.Cooldown and props.LastUsedAt
			then cooldownShade({
				Size = props.Size,
				Cooldown = props.Cooldown,
				LastUsedAt = props.LastUsedAt,
			})
			else nil,
	}) :: Frame
end

type GroupProps = {
	Corner: Corner,
	Position: UDim2 | () -> UDim2,
	Scale: () -> number,
}

-- An empty frame in a corner, so its buttons scale away from that corner.
local function buttonGroup(props: GroupProps): Frame
	const children = {}
	for _, button in buttons do
		if button.Corner == props.Corner then
			table.insert(children, touchButton(button))
		end
	end
	return create("Frame")({
		Name = props.Corner,
		BackgroundTransparency = 1,
		Position = props.Position,
		Size = UDim2.new(),
		create("UIScale")({ Scale = props.Scale }),
		children,
	}) :: Frame
end

local function touchControls()
	local function isLarge(): boolean
		return Screen.shortSide() > SMALL_SHORT_SIDE
	end

	return create("ScreenGui")({
		Name = "TouchControls",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		Enabled = function()
			return isPlaying() and Screen.isTouch()
		end,

		buttonGroup({
			Corner = "Thumb",
			Position = function()
				return if isLarge()
					then UDim2.new(1, -LARGE_SHIFT.X, 1, -LARGE_SHIFT.Y)
					else UDim2.fromScale(1, 1)
			end,
			Scale = function()
				return if isLarge() then LARGE_SCALE else 1
			end,
		}),
		-- These sit beside the health bars and ammo, so they grow with them.
		buttonGroup({
			Corner = "TopLeft",
			Position = UDim2.new(),
			Scale = Screen.uiScale,
		}),
		buttonGroup({
			Corner = "TopRight",
			Position = UDim2.fromScale(1, 0),
			Scale = Screen.uiScale,
		}),
	})
end

local function release(input: InputObject)
	const onRelease = releases[input]
	if onRelease then
		releases[input] = nil
		onRelease()
	end
end

local function onCharacterAdded(character: Model)
	isPlaying(true)
	const humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.Died:Once(function()
		isPlaying(false)
		-- The buttons hide now, even if a finger is still down.
		for input in table.clone(releases) do
			release(input)
		end
	end)
end

function Module:Start()
	const player = Players.LocalPlayer
	task.spawn(function()
		Vide.mount(touchControls, player:WaitForChild("PlayerGui"))
	end)

	-- The finger may lift anywhere, not only over the button.
	UserInputService.InputEnded:Connect(release)

	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
end

return Module
