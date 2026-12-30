--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Vitals = require("@self/_Vitals")

const create = Vide.create
const source = Vide.source

const CREAM = Color3.fromRGB(236, 222, 190)
const RED = Color3.fromRGB(214, 84, 62)
const HURT_TIME = 0.7

type HudConfig = {
	Power: () -> number,
	MaxPower: number,
	PowerName: () -> string,
	Stamina: () -> number,
	MaxStamina: number,
	Ammo: () -> number,
	Reserve: () -> number,
	WeaponName: () -> string,
	-- False for a weapon that never runs out, which shows no numbers.
	UsesAmmo: () -> boolean,
	-- Extra pixels between the crosshair's lines.
	Spread: () -> number,
	-- Hides the crosshair, since the gun's own sights show the middle.
	IsAiming: () -> boolean,
}

local Module = {}

local config: HudConfig? = nil
const hitMarker = source("None" :: "None" | "Body" | "Head")
const isPlaying = source(false)

local function crosshairLine(props: HudConfig, turn: number): Frame
	return create("Frame")({
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = CREAM,
		BorderSizePixel = 0,
		Size = if turn % 2 == 0 then UDim2.fromOffset(2, 9) else UDim2.fromOffset(9, 2),
		Position = function()
			const gap = 10 + props.Spread()
			const angle = turn * math.pi / 2
			return UDim2.new(
				0.5,
				math.round(math.sin(angle) * gap),
				0.5,
				math.round(-math.cos(angle) * gap)
			)
		end,
		Visible = function()
			return not props.IsAiming()
		end,
		create("UIStroke")({ Color = Color3.new(), Transparency = 0.4, Thickness = 1 }),
	}) :: Frame
end

local function hitLine(turn: number): Frame
	const angle = math.rad(45 + turn * 90)
	return create("Frame")({
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(3, 14),
		Rotation = 45 + turn * 90,
		Position = UDim2.new(0.5, math.sin(angle) * 16, 0.5, -math.cos(angle) * 16),
		BackgroundColor3 = function()
			return if hitMarker() == "Head" then RED else CREAM
		end,
		Visible = function()
			return hitMarker() ~= "None"
		end,
	}) :: Frame
end

-- Shots go to the middle of the whole screen, so this layer ignores the top bar.
local function crosshair(props: HudConfig)
	return create("ScreenGui")({
		Name = "Crosshair",
		Enabled = isPlaying,
		ScreenInsets = Enum.ScreenInsets.None,

		crosshairLine(props, 0),
		crosshairLine(props, 1),
		crosshairLine(props, 2),
		crosshairLine(props, 3),
		hitLine(0),
		hitLine(1),
		hitLine(2),
		hitLine(3),
	})
end

-- Points from the middle of the screen toward whoever hurt the player.
const hurtAngle = source(0)
const hurtAlpha = source(1)

local function hurtMark()
	return create("ScreenGui")({
		Name = "HurtMark",
		ScreenInsets = Enum.ScreenInsets.None,
		create("Frame")({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			-- A share of the height, or the mark is off the screen on a phone.
			Size = UDim2.fromScale(0.6, 0.6),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
			Rotation = hurtAngle,
			create("UISizeConstraint")({ MaxSize = Vector2.new(420, 420) }),
			create("Frame")({
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(0.36, 0, 0, 12),
				BackgroundColor3 = RED,
				BackgroundTransparency = hurtAlpha,
				create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
			}),
		}),
	})
end

local markerId = 0
local hurtId = 0
local hurtFrom: Vector3? = nil

function Module:Configure(newConfig: HudConfig)
	config = newConfig
end

function Module:ShowHit(isHead: boolean)
	markerId += 1
	const id = markerId
	hitMarker(if isHead then "Head" else "Body")
	task.delay(0.12, function()
		if markerId == id then
			hitMarker("None")
		end
	end)
end

-- Marks the direction of whoever hurt the player, and keeps it right as they turn.
function Module:ShowHurt(from: Vector3)
	hurtId += 1
	const id = hurtId
	hurtFrom = from
	hurtAlpha(0.15)
	task.delay(HURT_TIME, function()
		if hurtId == id then
			hurtFrom = nil
			hurtAlpha(1)
		end
	end)
end

local function updateHurtAngle()
	if hurtFrom then
		const offset = workspace.CurrentCamera.CFrame:PointToObjectSpace(hurtFrom)
		hurtAngle(math.deg(math.atan2(offset.X, -offset.Z)))
	end
end

local function mountAsync(props: HudConfig)
	const player = Players.LocalPlayer
	const playerGui = player:WaitForChild("PlayerGui")
	const health, maxHealth = source(0), source(0)
	Vitals.trackHealth(player, health, maxHealth)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)

	Vide.mount(function()
		return crosshair(props)
	end, playerGui)
	Vide.mount(hurtMark, playerGui)
	Vide.mount(function()
		const gui = Vitals.hud({
			Health = health,
			MaxHealth = maxHealth,
			Power = props.Power,
			MaxPower = function()
				return props.MaxPower
			end,
			PowerName = props.PowerName,
			Stamina = props.Stamina,
			MaxStamina = function()
				return props.MaxStamina
			end,
			Ammo = props.Ammo,
			Reserve = props.Reserve,
			WeaponName = props.WeaponName,
			UsesAmmo = props.UsesAmmo,
			IsTouch = Screen.isTouch,
			IsPhone = Screen.isPhone,
			Scale = Screen.uiScale,
		})
		Vide.effect(function()
			gui.Enabled = isPlaying()
		end)
		return gui
	end, playerGui)
end

function Module:Start()
	if config then
		task.spawn(mountAsync, config)
	end
	RunService.PreRender:Connect(updateHurtAngle)

	const player = Players.LocalPlayer
	player.CharacterAdded:Connect(function()
		isPlaying(true)
	end)
	isPlaying(player.Character ~= nil)
end

return Module
