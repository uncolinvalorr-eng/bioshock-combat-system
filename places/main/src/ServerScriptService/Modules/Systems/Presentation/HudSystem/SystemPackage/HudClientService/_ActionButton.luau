--!strict

const RunService = game:GetService("RunService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const create = Vide.create
const source = Vide.source

const PANEL = Color3.fromRGB(24, 26, 32)
const LIT = Color3.fromRGB(255, 190, 70)
const TEXT = Color3.fromRGB(245, 245, 240)

export type ActionButtonProps = {
	Name: string,
	Text: string,
	-- The key shown under the name on PC.
	Key: string,
	Size: number,
	Position: () -> UDim2,
	AnchorPoint: () -> Vector2,
	IsShown: () -> boolean,
	-- Above the player's level, the button stays and says which level opens it.
	UnlockLevel: number,
	Level: () -> number,
	Cooldown: number,
	LastUsedAt: () -> number,
	IsTouch: () -> boolean,
	Pressed: (input: InputObject) -> (),
}

local function actionButton(props: ActionButtonProps): Frame
	const secondsLeft = source(0)
	Vide.cleanup(RunService.Heartbeat:Connect(function()
		secondsLeft(math.max(0, props.LastUsedAt() + props.Cooldown - os.clock()))
	end))

	local function isLocked(): boolean
		return props.Level() < props.UnlockLevel
	end

	-- Not Active, so a finger on it never blocks the thumbstick or a swipe.
	return create("Frame")({
		Name = props.Name,
		Active = false,
		Visible = props.IsShown,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = UDim2.fromOffset(props.Size, props.Size),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.3,
		InputBegan = function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.Touch
				and input.UserInputState == Enum.UserInputState.Begin
			then
				props.Pressed(input)
			end
		end,

		create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
		create("UIStroke")({
			Color = function()
				return if isLocked() or secondsLeft() > 0 then TEXT else LIT
			end,
			Transparency = function()
				return if isLocked() then 0.7 else 0.1
			end,
			Thickness = 2,
		}),
		create("TextLabel")({
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = TEXT,
			TextTransparency = function()
				return if isLocked() then 0.4 else 0
			end,
			Text = function()
				if isLocked() then
					return `{props.Text}\nLevel {props.UnlockLevel}`
				elseif secondsLeft() > 0.05 and props.Cooldown > 1 then
					return string.format("%.1f", secondsLeft())
				elseif props.IsTouch() then
					return props.Text
				end
				return `{props.Text}\n{props.Key}`
			end,
		}),
	}) :: Frame
end

return actionButton
