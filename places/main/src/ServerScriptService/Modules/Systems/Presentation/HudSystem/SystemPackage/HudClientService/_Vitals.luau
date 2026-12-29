--!strict
const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const create = Vide.create
const spring = Vide.spring

const LOW_HEALTH = 0.3
const MARGIN = 24

export type Source<T> = Vide.Source<T>
export type HudProps = {
	Health: () -> number,
	MaxHealth: () -> number,
	Power: () -> number,
	MaxPower: () -> number,
	PowerName: () -> string,
	Stamina: () -> number,
	MaxStamina: () -> number,
	Ammo: () -> number,
	Reserve: () -> number,
	WeaponName: () -> string,
	UsesAmmo: () -> boolean,
	IsTouch: () -> boolean,
	Scale: () -> number,
}

-- Stays between 0 and 1 even when the maximum is still 0 or a value overshoots.
local function getFill(current: number, maximum: number): number
	return if maximum > 0 then math.clamp(current / maximum, 0, 1) else 0
end

local function label(props: { [unknown]: unknown }): TextLabel
	return create("TextLabel")({
		BackgroundTransparency = 1,
		Font = Enum.Font.JosefinSans,
		TextColor3 = Color3.fromRGB(240, 232, 214),
		TextStrokeTransparency = 0.3,
		props,
	})
end

export type BarProps = {
	Name: string,
	Current: () -> number,
	Maximum: () -> number,
	Color: Color3,
	Height: number,
	HasNumber: boolean,
	-- Written at the right end of the bar.
	Caption: (() -> string)?,
	LayoutOrder: number,
}

local function vitalBar(props: BarProps): Frame
	local function fill(): number
		return getFill(props.Current(), props.Maximum())
	end
	-- The pale strip behind the fill catches up slowly, which shows how much a
	-- hit took.
	const trail = spring(fill, 0.6, 1)

	return create("Frame")({
		Name = props.Name,
		Size = UDim2.fromOffset(280, props.Height),
		BackgroundColor3 = Color3.fromRGB(16, 18, 18),
		BackgroundTransparency = 0.25,
		LayoutOrder = props.LayoutOrder,

		create("Frame")({
			Name = "Trail",
			Size = function()
				return UDim2.fromScale(math.clamp(trail(), 0, 1), 1)
			end,
			BackgroundColor3 = Color3.fromRGB(230, 214, 180),
		}),
		create("Frame")({
			Name = "Fill",
			Size = function()
				return UDim2.fromScale(fill(), 1)
			end,
			BackgroundColor3 = props.Color,
			ZIndex = 2,
		}),
		props.HasNumber and label({
			Name = "Value",
			Size = UDim2.new(1, -16, 1, 0),
			Position = UDim2.fromOffset(8, 0),
			-- Rounding up means a living player never reads 0.
			Text = function()
				const isLow = fill() > 0 and fill() < LOW_HEALTH
				return `{if isLow then "LOW " else ""}{math.ceil(props.Current())}`
			end,
			TextSize = 21,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
		}),
		props.Caption and label({
			Name = "Caption",
			Size = UDim2.new(1, -16, 1, 0),
			Position = UDim2.fromOffset(8, 0),
			Text = props.Caption,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
		}),
	})
end

local function hud(props: HudProps): ScreenGui
	-- The thumbstick and jump button own a touch screen's bottom corners.
	local function getEdge(): number
		return if props.IsTouch() then 0 else 1
	end
	local function getOffset(): number
		return if props.IsTouch() then MARGIN else -MARGIN
	end

	return create("ScreenGui")({
		Name = "Hud",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = props.Scale }),
		create("Frame")({
			Name = "Vitals",
			AnchorPoint = function()
				return Vector2.new(0, getEdge())
			end,
			Position = function()
				return UDim2.new(0, MARGIN, getEdge(), getOffset())
			end,
			Size = UDim2.fromOffset(280, 72),
			BackgroundTransparency = 1,
			-- The maximum is 0 until the first character loads.
			Visible = function()
				return props.MaxHealth() > 0
			end,

			create("UIListLayout")({ Padding = UDim.new(0, 6) }),
			vitalBar({
				Name = "Health",
				Current = props.Health,
				Maximum = props.MaxHealth,
				Color = Color3.fromRGB(176, 42, 34),
				Height = 28,
				HasNumber = true,
				LayoutOrder = 1,
			}),
			vitalBar({
				Name = "Power",
				Current = props.Power,
				Maximum = props.MaxPower,
				Color = Color3.fromRGB(38, 104, 150),
				Height = 24,
				HasNumber = true,
				Caption = props.PowerName,
				LayoutOrder = 2,
			}),
			vitalBar({
				Name = "Stamina",
				Current = props.Stamina,
				Maximum = props.MaxStamina,
				Color = Color3.fromRGB(190, 146, 78),
				Height = 8,
				HasNumber = false,
				LayoutOrder = 3,
			}),
		}),
		create("Frame")({
			Name = "Weapon",
			AnchorPoint = function()
				return Vector2.new(1, getEdge())
			end,
			Position = function()
				return UDim2.new(1, -MARGIN, getEdge(), getOffset())
			end,
			Size = UDim2.fromOffset(220, 66),
			BackgroundTransparency = 1,

			label({
				Name = "Ammo",
				Size = UDim2.new(1, 0, 0, 40),
				Text = function()
					return `{props.Ammo()} / {props.Reserve()}`
				end,
				Visible = props.UsesAmmo,
				TextSize = 36,
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
			label({
				Name = "WeaponName",
				Position = UDim2.fromOffset(0, 42),
				Size = UDim2.new(1, 0, 0, 24),
				Text = props.WeaponName,
				-- The touch buttons need this space.
				Visible = function()
					return not props.IsTouch()
				end,
				TextSize = 21,
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
		}),
	})
end

-- Keeps both sources on the current character through every respawn. Returns a
-- function that stops it.
local function trackHealth(
	player: Player,
	health: Source<number>,
	maxHealth: Source<number>
): () -> ()
	local connections: { RBXScriptConnection } = {}

	local function onCharacterAdded(character: Model)
		const humanoid = character:WaitForChild("Humanoid") :: Humanoid
		-- The player may have respawned or stopped tracking during the wait.
		if player.Character ~= character or not connections[1].Connected then
			return
		end
		for index = #connections, 2, -1 do
			connections[index]:Disconnect()
			connections[index] = nil
		end

		local function update()
			-- The maximum goes last because it makes the bars visible.
			health(humanoid.Health)
			maxHealth(humanoid.MaxHealth)
		end
		table.insert(connections, humanoid:GetPropertyChangedSignal("Health"):Connect(update))
		table.insert(connections, humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(update))
		update()
	end

	table.insert(connections, player.CharacterAdded:Connect(onCharacterAdded))
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
	return function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

return {
	hud = hud,
	trackHealth = trackHealth,
}
