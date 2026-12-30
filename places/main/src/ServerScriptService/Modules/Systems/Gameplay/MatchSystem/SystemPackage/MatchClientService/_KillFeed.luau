--!strict
-- A short list of who killed whom. Lines leave by themselves.

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Style = require("./_Style")

const create = Vide.create

-- More would reach the middle of a phone's screen, where the player aims.
const PHONE_LINES = 2

-- A phone has no room for the weapon between the names.
export type Line = { Text: string, PhoneText: string }
type Props = {
	IsShown: () -> boolean,
	Lines: () -> { Line },
}

local function killFeed(props: Props): ScreenGui
	return create("ScreenGui")({
		Name = "KillFeed",
		Enabled = props.IsShown,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = Screen.uiScale }),
		create("Frame")({
			Name = "Lines",
			AnchorPoint = function()
				return Vector2.new(if Screen.isTouch() then 0 else 0.5, 0)
			end,
			-- On touch it goes beside the RUN button, clear of both thumbs' buttons.
			Position = function()
				if not Screen.isTouch() then
					return UDim2.new(0.5, 0, 0, 24)
				end
				return UDim2.fromOffset(92, if Screen.isPhone() then 68 else 104)
			end,
			Size = function()
				return UDim2.fromOffset(if Screen.isPhone() then 230 else 340, 88)
			end,
			BackgroundTransparency = 1,

			create("UIListLayout")({}),
			Vide.values(props.Lines, function(line, index)
				return create("TextLabel")({
					Name = "Line",
					LayoutOrder = index,
					Size = UDim2.new(1, 0, 0, 22),
					BackgroundTransparency = 1,
					FontFace = Style.Plain,
					RichText = true,
					TextColor3 = Style.Cream,
					TextStrokeTransparency = 0.3,
					TextSize = function()
						return if Screen.isPhone() then 16 else 18
					end,
					Visible = function()
						return not Screen.isPhone() or index() > #props.Lines() - PHONE_LINES
					end,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = function()
						return if Screen.isTouch()
							then Enum.TextXAlignment.Left
							else Enum.TextXAlignment.Center
					end,
					Text = function()
						return if Screen.isPhone() then line.PhoneText else line.Text
					end,
				})
			end),
		}),
	}) :: ScreenGui
end

return killFeed
