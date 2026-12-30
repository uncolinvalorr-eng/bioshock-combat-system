--!strict
-- Who killed the player, with what, and how long until they are back.

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Style = require("./_Style")

const create = Vide.create

const WIDTH = 320

export type Death = {
	-- Nil when nobody else caused it.
	Killer: { Name: string, Color: Color3 }?,
	Cause: string,
}
type Props = {
	IsShown: () -> boolean,
	Death: () -> Death,
	TimeLeft: () -> number,
}

local function line(props: { [unknown]: unknown }): TextLabel
	return create("TextLabel")({
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 24),
		FontFace = Style.Plain,
		TextColor3 = Style.Cream,
		TextSize = 18,
		props,
	}) :: TextLabel
end

local function deathScreen(props: Props): ScreenGui
	local function hasKiller(): boolean
		return props.Death().Killer ~= nil
	end
	return create("ScreenGui")({
		Name = "Death",
		Enabled = props.IsShown,
		DisplayOrder = 4,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = Screen.uiScale }),
		create("Frame")({
			Name = "Panel",
			-- On a phone it sits low, clear of the kill feed.
			AnchorPoint = function()
				return Vector2.new(0.5, if Screen.isPhone() then 1 else 0.5)
			end,
			Position = function()
				return if Screen.isPhone()
					then UDim2.new(0.5, 0, 1, -8)
					else UDim2.fromScale(0.5, 0.5)
			end,
			Size = UDim2.fromOffset(WIDTH, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Style.Panel,

			create("UIStroke")({ Color = Style.Brass, Thickness = 3 }),
			create("UIPadding")({
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 12),
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
			}),
			create("UIListLayout")({ Padding = UDim.new(0, 4) }),
			line({
				Name = "Heading",
				LayoutOrder = 1,
				FontFace = Style.Bold,
				Text = function()
					return if hasKiller() then "KILLED BY" else "YOU DIED"
				end,
			}),
			-- The same plate as the score, so its color says which team.
			line({
				Name = "Killer",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 40),
				Visible = hasKiller,
				BackgroundTransparency = 0,
				BackgroundColor3 = function()
					const killer = props.Death().Killer
					return if killer then killer.Color else Style.Panel
				end,
				FontFace = Style.Bold,
				TextColor3 = Style.Panel,
				TextSize = 28,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Text = function()
					const killer = props.Death().Killer
					return if killer then killer.Name else ""
				end,
			}),
			line({
				Name = "Cause",
				LayoutOrder = 3,
				Visible = function()
					return hasKiller() and props.Death().Cause ~= ""
				end,
				Text = function()
					return `with {props.Death().Cause}`
				end,
			}),
			line({
				Name = "Respawn",
				LayoutOrder = 4,
				Text = function()
					const seconds = props.TimeLeft()
					return if seconds > 0 then `Back in {seconds}` else "Coming back"
				end,
			}),
		}),
	}) :: ScreenGui
end

return deathScreen
