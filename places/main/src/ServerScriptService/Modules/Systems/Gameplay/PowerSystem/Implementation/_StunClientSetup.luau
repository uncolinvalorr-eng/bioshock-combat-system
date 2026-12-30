--!strict
-- What a shocked player feels, and the sparks that show everyone else that now is
-- the time to swing a wrench.

const Lighting = game:GetService("Lighting")
const Players = game:GetService("Players")
const TweenService = game:GetService("TweenService")

const DashClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/DashSystem/SystemPackage/DashClientService"
)
const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const PowerClientService = require("../SystemPackage/PowerClientService")
const SprintClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SprintSystem/SystemPackage/SprintClientService"
)
const Stun = require("@game/ServerScriptService/Modules/Utilities/Stun")

const TINT = Color3.fromRGB(150, 200, 255)
const SPARK_COLOR = Color3.fromRGB(120, 190, 255)

local Module = {}

local function isLocalStunned(): boolean
	const character = Players.LocalPlayer.Character
	return character ~= nil and Stun.isStunned(character)
end

-- One tint that fades, with no flicker, so it's safe for people with epilepsy.
local function showOwnStun(tint: ColorCorrectionEffect, character: Model, seconds: number)
	tint.TintColor = TINT
	tint.Enabled = true
	const fade =
		TweenService:Create(tint, TweenInfo.new(seconds), { TintColor = Color3.new(1, 1, 1) })
	fade.Completed:Once(function(state: Enum.PlaybackState)
		if state == Enum.PlaybackState.Completed then
			tint.Enabled = false
		end
	end)
	fade:Play()

	const humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
		task.delay(seconds, function()
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		end)
	end
end

local function showSparks(character: Model, seconds: number)
	const chest = character:FindFirstChild("UpperTorso")
	if not chest or not chest:IsA("BasePart") then
		return
	end
	const sparks = Instance.new("ParticleEmitter")
	sparks.Name = "StunSparks"
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(SPARK_COLOR)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Brightness = 3
	sparks.Lifetime = NumberRange.new(0.15, 0.35)
	sparks.Rate = 40
	sparks.Speed = NumberRange.new(4, 9)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Size = NumberSequence.new(0.35, 0)
	sparks.ZOffset = 1
	sparks.Parent = chest
	task.delay(seconds, function()
		sparks.Enabled = false
		task.wait(sparks.Lifetime.Max)
		sparks:Destroy()
	end)
end

function Module:Init()
	GunClientService:AddBlocker(isLocalStunned)
	PowerClientService:AddBlocker(isLocalStunned)
	DashClientService:AddBlocker(isLocalStunned)
	SprintClientService:AddHold(isLocalStunned)
end

function Module:Start()
	const tint = Instance.new("ColorCorrectionEffect")
	tint.Name = "StunTint"
	tint.Enabled = false
	tint.Parent = Lighting

	local function onCharacterAdded(player: Player, character: Model)
		character:GetAttributeChangedSignal(Stun.Attribute):Connect(function()
			const seconds = Stun.getTimeLeft(character)
			if seconds <= 0 then
				return
			end
			if player == Players.LocalPlayer then
				showOwnStun(tint, character, seconds)
			else
				showSparks(character, seconds)
			end
		end)
	end
	local function onPlayerAdded(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			onCharacterAdded(player, character)
		end)
		if player.Character then
			onCharacterAdded(player, player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
end

return Module
