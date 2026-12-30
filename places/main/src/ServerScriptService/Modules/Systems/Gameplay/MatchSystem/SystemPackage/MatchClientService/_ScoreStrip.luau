--!strict
-- Both teams' kills and the clock, at the top of the screen.

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const MatchNetwork = require("../MatchNetwork")
const MatchRules = require("../MatchRules")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Style = require("./_Style")

const create = Vide.create

export type TeamScore = { Name: string, Color: Color3, Kills: number }
type Props = {
	IsShown: () -> boolean,
	Phase: () -> MatchNetwork.Phase,
	TimeLeft: () -> number,
	-- The player's own team comes first.
	Teams: () -> { TeamScore },
}

local function plate(props: Props, index: number): Frame
	local function team(): TeamScore?
		return props.Teams()[index]
	end
	return create("Frame")({
		Name = if index == 1 then "OwnTeam" else "OtherTeam",
		LayoutOrder = if index == 1 then 1 else 3,
		Size = UDim2.fromOffset(124, 36),
		BackgroundColor3 = function()
			const shown = team()
			return if shown then shown.Color else Style.Panel
		end,

		-- Marks the player's own side without relying on color.
		index == 1 and create("UIStroke")({ Color = Style.Cream, Thickness = 2 }),
		create("UIPadding")({ PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
		create("TextLabel")({
			Name = "TeamName",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			FontFace = Style.Bold,
			TextColor3 = Style.Panel,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = function()
				const shown = team()
				return if shown then string.upper(shown.Name) else ""
			end,
		}),
		create("TextLabel")({
			Name = "Kills",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			FontFace = Style.Bold,
			TextColor3 = Style.Panel,
			TextSize = 28,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = function()
				const shown = team()
				return if shown then tostring(shown.Kills) else ""
			end,
		}),
	}) :: Frame
end

local function scoreStrip(props: Props): ScreenGui
	return create("ScreenGui")({
		Name = "Score",
		Enabled = props.IsShown,
		-- Beside Roblox's own buttons, where nothing else of ours goes.
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,

		create("UIScale")({ Scale = Screen.uiScale }),
		create("Frame")({
			Name = "Strip",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 8),
			Size = UDim2.fromOffset(328, 36),
			BackgroundTransparency = 1,

			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			plate(props, 1),
			create("TextLabel")({
				Name = "Clock",
				LayoutOrder = 2,
				Size = UDim2.fromOffset(80, 36),
				BackgroundColor3 = Style.Panel,
				BackgroundTransparency = 0.25,
				FontFace = Style.Bold,
				TextColor3 = Style.Cream,
				TextSize = 24,
				Text = function()
					return if props.Phase() == "Playing"
						then MatchRules.formatTime(props.TimeLeft())
						else "-:--"
				end,
			}),
			plate(props, 2),
		}),
		create("TextLabel")({
			Name = "Waiting",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 50),
			Size = UDim2.fromOffset(300, 24),
			BackgroundTransparency = 1,
			FontFace = Style.Plain,
			TextColor3 = Style.Cream,
			TextStrokeTransparency = 0.3,
			TextSize = 18,
			Text = "Waiting for the other team",
			Visible = function()
				return props.Phase() == "Waiting"
			end,
		}),
	}) :: ScreenGui
end

return scoreStrip
