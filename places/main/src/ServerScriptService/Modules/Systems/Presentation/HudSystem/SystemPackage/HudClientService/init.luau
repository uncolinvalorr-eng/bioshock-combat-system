--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const actionButton = require("@self/_ActionButton")
const HudNetwork = require("./HudNetwork")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const create = Vide.create
const source = Vide.source

-- A plain look for the test. The game's own UI style isn't chosen yet.
const PANEL = Color3.fromRGB(24, 26, 32)
const TEXT = Color3.fromRGB(245, 245, 240)
const HEALTH = Color3.fromRGB(206, 58, 52)
const XP = Color3.fromRGB(88, 150, 240)
const GOLD = Color3.fromRGB(255, 200, 70)
const NOTICE_TIME = 6

export type Action = {
	Name: string,
	Text: string,
	Key: string,
	Size: number,
	-- From the bottom right corner on touch screens, to the button's middle.
	TouchCenter: Vector2,
	-- From the bottom middle on PC, to the button's middle. Without it the button
	-- is only on touch screens.
	DesktopCenter: Vector2?,
	UnlockLevel: number,
	Cooldown: number,
	LastUsedAt: () -> number,
	Pressed: () -> (),
	Released: (() -> ())?,
}

const player = Players.LocalPlayer
const actions: { Action } = {}
-- What each finger on a button does when it lifts.
const releases: { [InputObject]: () -> () } = {}
const notice = source("")
const health = source(1)

Vide.strict = RunService:IsStudio()

local function watchNumber(name: string): () -> number
	const value = source((player:GetAttribute(name) :: number?) or 0)
	Vide.cleanup(player:GetAttributeChangedSignal(name):Connect(function()
		value((player:GetAttribute(name) :: number?) or 0)
	end))
	return value
end

local function watchText(name: string): () -> string
	const value = source((player:GetAttribute(name) :: string?) or "")
	Vide.cleanup(player:GetAttributeChangedSignal(name):Connect(function()
		value((player:GetAttribute(name) :: string?) or "")
	end))
	return value
end

local function watchBoolean(name: string): () -> boolean
	const value = source(player:GetAttribute(name) == true)
	Vide.cleanup(player:GetAttributeChangedSignal(name):Connect(function()
		value(player:GetAttribute(name) == true)
	end))
	return value
end

type BarProps = {
	Name: string,
	Size: UDim2 | () -> UDim2,
	Color: Color3 | () -> Color3,
	-- From 0 to 1.
	Fill: () -> number,
	Text: () -> string,
	LayoutOrder: number?,
}

local function bar(props: BarProps): Frame
	return create("Frame")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder or 0,
		Size = props.Size,
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.25,
		create("UICorner")({ CornerRadius = UDim.new(0, 5) }),
		create("Frame")({
			Name = "Fill",
			BackgroundColor3 = props.Color,
			Size = function()
				return UDim2.fromScale(math.clamp(props.Fill(), 0, 1), 1)
			end,
			create("UICorner")({ CornerRadius = UDim.new(0, 5) }),
		}),
		create("TextLabel")({
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = TEXT,
			TextStrokeTransparency = 0.5,
			Text = props.Text,
		}),
	}) :: Frame
end

local function stats(): Frame
	const level = watchNumber("Level")
	const xp = watchNumber("Xp")
	const xpNeeded = watchNumber("XpNeeded")
	const money = watchNumber("Money")
	const income = watchNumber("Income")

	return create("Frame")({
		Name = "Stats",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(220, 90),
		create("UIListLayout")({ Padding = UDim.new(0, 6) }),
		bar({
			Name = "Health",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 24),
			Color = HEALTH,
			Fill = health,
			Text = function()
				return `Health {math.ceil(health() * 100)}%`
			end,
		}),
		bar({
			Name = "Xp",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 18),
			Color = XP,
			Fill = function()
				return if xpNeeded() > 0 then xp() / xpNeeded() else 1
			end,
			Text = function()
				return if xpNeeded() > 0
					then `Level {level()}   {xp()} / {xpNeeded()} XP`
					else `Level {level()}   Max for this test`
			end,
		}),
		create("TextLabel")({
			Name = "Money",
			LayoutOrder = 3,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 24),
			Font = Enum.Font.GothamBold,
			TextSize = 20,
			TextColor3 = GOLD,
			TextStrokeTransparency = 0.5,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = function()
				return `${money()}   +${income()}/s`
			end,
		}),
	}) :: Frame
end

local function bossBar(): Frame
	const name = watchText("BossName")
	const bossHealth = watchNumber("BossHealth")
	const isVariant = watchBoolean("BossIsVariant")

	return create("Frame")({
		Name = "Boss",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		-- Under the stats on a phone, where the two would overlap side by side.
		Position = function()
			return UDim2.new(0.5, 0, 0, if Screen.isPhone() then 8 else 16)
		end,
		Size = function()
			return UDim2.fromOffset(if Screen.isPhone() then 240 else 460, 26)
		end,
		Visible = function()
			return name() ~= ""
		end,
		bar({
			Name = "Health",
			Size = UDim2.fromScale(1, 1),
			Color = function()
				return if isVariant() then GOLD else HEALTH
			end,
			Fill = bossHealth,
			Text = name,
		}),
	}) :: Frame
end

local function noticeLabel(): TextLabel
	return create("TextLabel")({
		Name = "Notice",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.2),
		Size = UDim2.fromOffset(380, 44),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.2,
		Visible = function()
			return notice() ~= ""
		end,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextWrapped = true,
		TextColor3 = TEXT,
		Text = notice,
		create("UICorner")({ CornerRadius = UDim.new(0, 8) }),
	}) :: TextLabel
end

local function actionButtons(): { Frame }
	const level = watchNumber("Level")
	const buttons: { Frame } = {}
	for _, action in actions do
		const desktopCenter = action.DesktopCenter
		table.insert(
			buttons,
			actionButton({
				Name = action.Name,
				Text = action.Text,
				Key = action.Key,
				Size = action.Size,
				AnchorPoint = function()
					return Vector2.new(0.5, 0.5)
				end,
				Position = function()
					if Screen.isTouch() or not desktopCenter then
						return UDim2.new(1, -action.TouchCenter.X, 1, -action.TouchCenter.Y)
					end
					return UDim2.new(0.5, desktopCenter.X, 1, -desktopCenter.Y)
				end,
				IsShown = function()
					return Screen.isTouch() or desktopCenter ~= nil
				end,
				UnlockLevel = action.UnlockLevel,
				Level = level,
				Cooldown = action.Cooldown,
				LastUsedAt = action.LastUsedAt,
				IsTouch = Screen.isTouch,
				Pressed = function(input: InputObject)
					action.Pressed()
					if action.Released then
						releases[input] = action.Released
					end
				end,
			})
		)
	end
	return buttons
end

local function hud(): ScreenGui
	return create("ScreenGui")({
		Name = "Hud",
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		create("UIScale")({ Scale = Screen.uiScale }),
		stats(),
		bossBar(),
		noticeLabel(),
		actionButtons(),
	}) :: ScreenGui
end

local function release(input: InputObject)
	const onRelease = releases[input]
	if onRelease then
		releases[input] = nil
		onRelease()
	end
end

local function releaseAll()
	for input in table.clone(releases) do
		release(input)
	end
end

local function watchHealthAsync(character: Model)
	const humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	local function refresh()
		health(humanoid.Health / math.max(humanoid.MaxHealth, 1))
	end
	humanoid.HealthChanged:Connect(refresh)
	humanoid.Died:Connect(releaseAll)
	refresh()
end

local Module = {}

--[[
	Adds a button. Call it from Init, because the HUD is built in Start.
]]
function Module:AddAction(action: Action)
	table.insert(actions, action)
end

function Module:Start()
	local noticeCount = 0
	HudNetwork.Notice.OnClientEvent:Connect(function(text: string)
		noticeCount += 1
		const shown = noticeCount
		notice(text)
		task.delay(NOTICE_TIME, function()
			if shown == noticeCount then
				notice("")
			end
		end)
	end)
	UserInputService.InputEnded:Connect(release)
	player.CharacterAdded:Connect(watchHealthAsync)
	if player.Character then
		task.spawn(watchHealthAsync, player.Character)
	end
	task.spawn(function()
		const playerGui = player:WaitForChild("PlayerGui")
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
		Vide.mount(hud, playerGui)
	end)
end

return Module
