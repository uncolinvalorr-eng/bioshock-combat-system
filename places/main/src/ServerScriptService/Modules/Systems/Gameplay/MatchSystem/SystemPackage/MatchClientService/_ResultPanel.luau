--!strict
-- Who won, and how everyone did. Shown between rounds.

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Style = require("./_Style")

const create = Vide.create

const TEAM_SIZE = 6
const ROW = 24
-- The title, the next round line, the team names, and the space around them.
const REST = 140
const PHONE_REST = 104

export type PlayerScore = { Name: string, Kills: number, Deaths: number, IsSelf: boolean }
export type TeamResult = { Name: string, Color: Color3, Kills: number, Players: { PlayerScore } }
type Props = {
	IsShown: () -> boolean,
	Title: () -> string,
	TimeLeft: () -> number,
	-- The player's own team comes first.
	Teams: () -> { TeamResult },
}

local function cell(props: { [unknown]: unknown }): TextLabel
	return create("TextLabel")({
		BackgroundTransparency = 1,
		FontFace = Style.Plain,
		TextColor3 = Style.Cream,
		TextSize = 18,
		props,
	}) :: TextLabel
end

local function playerRow(getPlayer: () -> PlayerScore?, order: number): Frame
	local function read(key: "Name" | "Kills" | "Deaths"): string
		const player = getPlayer()
		return if player then tostring((player :: any)[key]) else ""
	end
	return create("Frame")({
		Name = "Player",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, ROW),
		BackgroundColor3 = Style.Brass,
		-- The player's own row stands out.
		BackgroundTransparency = function()
			const player = getPlayer()
			return if player and player.IsSelf then 0.65 else 1
		end,

		cell({
			Name = "PlayerName",
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.new(1, -120, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = function()
				return read("Name")
			end,
		}),
		cell({
			Name = "Kills",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -56, 0, 0),
			Size = UDim2.new(0, 56, 1, 0),
			Text = function()
				return read("Kills")
			end,
		}),
		cell({
			Name = "Deaths",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, 56, 1, 0),
			Text = function()
				return read("Deaths")
			end,
		}),
	}) :: Frame
end

local function teamColumn(props: Props, index: number): Frame
	local function team(): TeamResult?
		return props.Teams()[index]
	end
	const rows = {}
	for order = 1, TEAM_SIZE do
		table.insert(
			rows,
			playerRow(function()
				const shown = team()
				return shown and shown.Players[order]
			end, order)
		)
	end
	return create("Frame")({
		Name = if index == 1 then "OwnTeam" else "OtherTeam",
		AnchorPoint = Vector2.new(index - 1, 0),
		Position = UDim2.fromScale(index - 1, 0),
		Size = UDim2.new(0.5, -8, 1, 0),
		BackgroundTransparency = 1,

		create("UIListLayout")({}),
		create("Frame")({
			Name = "Heading",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = function()
				const shown = team()
				return if shown then shown.Color else Style.Panel
			end,
			cell({
				Name = "TeamName",
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -120, 1, 0),
				FontFace = Style.Bold,
				TextColor3 = Style.Panel,
				TextSize = 22,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = function()
					const shown = team()
					return if shown then `{string.upper(shown.Name)} {shown.Kills}` else ""
				end,
			}),
			cell({
				Name = "KillsHeading",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -56, 0, 0),
				Size = UDim2.new(0, 56, 1, 0),
				FontFace = Style.Bold,
				TextColor3 = Style.Panel,
				Text = "Kills",
			}),
			cell({
				Name = "DeathsHeading",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0, 56, 1, 0),
				FontFace = Style.Bold,
				TextColor3 = Style.Panel,
				Text = "Died",
			}),
		}),
		rows,
	}) :: Frame
end

local function resultPanel(props: Props): ScreenGui
	return create("ScreenGui")({
		Name = "Result",
		Enabled = props.IsShown,
		DisplayOrder = 5,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = Screen.uiScale }),
		create("Frame")({
			Name = "Panel",
			-- Keeps a thumb on the panel from pressing a button behind it.
			Active = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = function()
				const rest = if Screen.isPhone() then PHONE_REST else REST
				return UDim2.new(1, -32, 0, TEAM_SIZE * ROW + rest)
			end,
			BackgroundColor3 = Style.Panel,

			create("UISizeConstraint")({ MaxSize = Vector2.new(680, math.huge) }),
			create("UIStroke")({ Color = Style.Brass, Thickness = 3 }),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
			}),
			cell({
				Name = "Title",
				Position = function()
					return UDim2.fromOffset(0, if Screen.isPhone() then 4 else 12)
				end,
				Size = UDim2.new(1, 0, 0, 40),
				FontFace = Style.Bold,
				TextSize = function()
					return if Screen.isPhone() then 32 else 40
				end,
				Text = props.Title,
			}),
			create("Frame")({
				Name = "Teams",
				BackgroundTransparency = 1,
				Position = function()
					return UDim2.fromOffset(0, if Screen.isPhone() then 44 else 60)
				end,
				Size = UDim2.new(1, 0, 0, TEAM_SIZE * ROW + 28),
				teamColumn(props, 1),
				teamColumn(props, 2),
			}),
			cell({
				Name = "NextRound",
				AnchorPoint = Vector2.new(0, 1),
				Position = function()
					return UDim2.new(0, 0, 1, if Screen.isPhone() then -4 else -12)
				end,
				Size = UDim2.new(1, 0, 0, 24),
				Text = function()
					return `Next round in {math.max(0, math.ceil(props.TimeLeft()))}`
				end,
			}),
		}),
	}) :: ScreenGui
end

return resultPanel
