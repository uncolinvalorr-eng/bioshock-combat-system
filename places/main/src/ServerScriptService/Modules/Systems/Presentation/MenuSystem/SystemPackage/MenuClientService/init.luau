--!strict
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const MenuCamera = require("@self/_MenuCamera")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const create = Vide.create
const source = Vide.source
const spring = Vide.spring

type Page = "None" | "Main" | "Settings"

const CREAM = Color3.fromRGB(240, 228, 200)
const BRASS = Color3.fromRGB(190, 146, 78)
const PANEL = Color3.fromRGB(16, 20, 22)
const DECO = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.Bold)
const PLAIN = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.SemiBold)

type Preset = "Phone" | "Full"
type Config = {
	Title: string,
	-- Where the camera stands for each page, and a point the move bends toward.
	Views: { Main: CFrame, Settings: CFrame, Corner: Vector3 },
	GetPreset: () -> Preset,
	OnPreset: (Preset) -> (),
	OnVolume: (volume: number) -> (),
	OnPlay: () -> (),
}

const page = source("None" :: Page)
-- One highlight for mouse, touch, and gamepad.
const selected = source("Play")
const preset = source("Full" :: Preset)
const volume = source(8)
const lastRow: { [string]: string } = { Main = "Play", Settings = "Graphics" }
const buttons: { [string]: GuiButton } = {}

local config: Config

const HELP = {
	Graphics = "Full has more lights, shadows and dust. Phone runs faster.",
	Volume = "How loud the game is.",
	Back = "Return to the main menu.",
}

local function selectRow(name: string)
	selected(name)
	lastRow[page()] = name
end

-- A gamepad needs something selected before its buttons do anything.
local function selectForGamepad()
	if page() ~= "None" and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = buttons[lastRow[page()]]
	end
end

local function open(name: Page, view: CFrame)
	page(name)
	selected(lastRow[name])
	MenuCamera.moveMenuTo(view, config.Views.Corner)
	selectForGamepad()
end

type RowProps = {
	Name: string,
	Text: string,
	Value: (() -> string)?,
	Order: number,
	Activated: () -> (),
}

local function row(props: RowProps): GuiButton
	const isSelected = function()
		return selected() == props.Name
	end
	const button = create("TextButton")({
		Name = props.Name,
		LayoutOrder = props.Order,
		Size = function()
			return UDim2.new(1, 0, 0, if Screen.isPhone() then 44 else 60)
		end,
		BackgroundColor3 = BRASS,
		BackgroundTransparency = function()
			return if isSelected() then 0 else 1
		end,
		-- Frees the mouse, which first person keeps locked.
		Modal = true,
		Selectable = true,
		SelectionImageObject = create("Frame")({ BackgroundTransparency = 1 }),
		Activated = function()
			selectRow(props.Name)
			props.Activated()
		end,
		MouseEnter = function()
			selectRow(props.Name)
		end,
		SelectionGained = function()
			selectRow(props.Name)
		end,

		create("UIPadding")({ PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }),
		create("TextLabel")({
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = props.Text,
			FontFace = DECO,
			TextSize = function()
				return if Screen.isPhone() then 26 else 30
			end,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = function()
				return if isSelected() then PANEL else CREAM
			end,
		}),
		props.Value and create("TextLabel")({
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = props.Value,
			FontFace = DECO,
			TextSize = function()
				return if Screen.isPhone() then 22 else 26
			end,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = function()
				return if isSelected() then PANEL else CREAM
			end,
		}),
	}) :: GuiButton
	buttons[props.Name] = button
	return button
end

local function sunburst()
	const rays = {}
	for index = -5, 5 do
		table.insert(
			rays,
			create("Frame")({
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(
					0.5,
					math.sin(math.rad(index * 16)) * 90,
					1,
					-math.cos(math.rad(index * 16)) * 90 + 45
				),
				Size = UDim2.fromOffset(5, 90),
				Rotation = index * 16,
				BackgroundColor3 = BRASS,
			})
		)
	end
	return rays
end

type PanelProps = {
	Page: Page,
	Title: string,
	Side: number,
	Height: number,
	-- A phone leaves the sunburst out and uses shorter rows.
	PhoneHeight: number,
	Children: { any },
}

local function panel(props: PanelProps)
	const isOpen = function()
		return page() == props.Page
	end
	const fade = spring(function()
		return if isOpen() then 0 else 1
	end, 0.2, 1)
	return create("CanvasGroup")({
		Name = props.Page,
		AnchorPoint = function()
			return Vector2.new(if Screen.isPhone() then 0 else 0.5, 0.5)
		end,
		Position = function()
			return if Screen.isPhone()
				then UDim2.new(0, 16, 0.5, 0)
				else UDim2.fromScale(props.Side, 0.5)
		end,
		Size = function()
			return UDim2.new(
				0.3,
				0,
				0,
				if Screen.isPhone() then props.PhoneHeight else props.Height
			)
		end,
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.08,
		GroupTransparency = fade,
		Visible = function()
			return fade() < 0.98
		end,
		Interactable = isOpen,

		create("UISizeConstraint")({
			MinSize = function()
				return Vector2.new(if Screen.isPhone() then 360 else 400, 0)
			end,
		}),
		create("UIStroke")({
			Color = BRASS,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		create("Frame")({
			Name = "Sunburst",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 12),
			Size = UDim2.new(1, 0, 0, 142),
			Visible = function()
				return not Screen.isPhone()
			end,
			ClipsDescendants = true,
			sunburst(),
		}),
		create("TextLabel")({
			Name = "Title",
			BackgroundTransparency = 1,
			Position = function()
				return UDim2.fromOffset(0, if Screen.isPhone() then 2 else 158)
			end,
			Size = UDim2.new(1, 0, 0, 50),
			Text = props.Title,
			FontFace = DECO,
			TextSize = function()
				return if Screen.isPhone() then 32 else 40
			end,
			TextColor3 = CREAM,
		}),
		create("Frame")({
			Name = "Rows",
			BackgroundTransparency = 1,
			Position = function()
				return UDim2.fromOffset(24, if Screen.isPhone() then 50 else 220)
			end,
			Size = function()
				return UDim2.new(1, -48, 1, if Screen.isPhone() then -58 else -240)
			end,
			create("UIListLayout")({ Padding = UDim.new(0, 6) }),
			props.Children,
		}),
	})
end

local function app()
	return create("ScreenGui")({
		Name = "Menu",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,

		create("UIScale")({ Scale = Screen.uiScale }),

		panel({
			Page = "Main",
			Title = config.Title,
			Height = 374,
			PhoneHeight = 160,
			Side = 0.27,
			Children = {
				row({ Name = "Play", Text = "Play", Order = 1, Activated = config.OnPlay }),
				row({
					Name = "Settings",
					Text = "Settings",
					Order = 2,
					Activated = function()
						open("Settings", config.Views.Settings)
					end,
				}),
			},
		}),
		panel({
			Page = "Settings",
			Title = "SETTINGS",
			Height = 500,
			PhoneHeight = 246,
			Side = 0.27,
			Children = {
				row({
					Name = "Graphics",
					Text = "Graphics",
					Value = preset,
					Order = 1,
					Activated = function()
						preset(if preset() == "Full" then "Phone" else "Full")
						config.OnPreset(preset())
					end,
				}),
				row({
					Name = "Volume",
					Text = "Volume",
					Value = function()
						return `{volume() * 10}%`
					end,
					Order = 2,
					Activated = function()
						volume((volume() + 2) % 12)
						config.OnVolume(volume() / 10)
					end,
				}),
				row({
					Name = "Back",
					Text = "Back",
					Order = 3,
					Activated = function()
						lastRow.Settings = "Graphics"
						open("Main", config.Views.Main)
					end,
				}),
				create("TextLabel")({
					Name = "Help",
					LayoutOrder = 4,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 40),
					Text = function()
						return HELP[selected()] or ""
					end,
					FontFace = PLAIN,
					TextSize = function()
						return if Screen.isPhone() then 16 else 18
					end,
					TextWrapped = true,
					TextColor3 = CREAM,
				}),
			},
		}),
	})
end

local Module = {}

function Module:Configure(newConfig: Config)
	config = newConfig
end

local function showAsync()
	const playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	preset(config.GetPreset())
	MenuCamera.openMenu(config.Views.Main)
	Vide.mount(app, playerGui)
	page("Main")
	selectForGamepad()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(selectForGamepad)
	UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.ButtonB and page() == "Settings" then
			open("Main", config.Views.Main)
		end
	end)
end

local function close()
	if page() == "None" then
		return
	end
	page("None")
	GuiService.SelectedObject = nil
	MenuCamera.closeMenu()
end

function Module:Start()
	const player = Players.LocalPlayer
	if player.Character then
		return
	end
	player.CharacterAdded:Connect(close)
	task.spawn(showAsync)
end

return Module
