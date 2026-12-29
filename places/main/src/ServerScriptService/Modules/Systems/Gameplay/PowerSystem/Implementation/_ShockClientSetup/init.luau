--!strict

const Debris = game:GetService("Debris")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const SoundService = game:GetService("SoundService")

const GraphicsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/GraphicsSystem/SystemPackage/GraphicsClientService"
)
const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const PowerCatalog = require("./PowerCatalog")
const PowerClientService = require("../SystemPackage/PowerClientService")
const PowerTypes = require("../SystemPackage/PowerTypes")
const playBoltAsync = require("@self/_Bolt")

local Module = {}

local function getHandPosition(caster: Player): Vector3?
	if caster == Players.LocalPlayer then
		return GunClientService:GetLeftHandPosition()
	end
	const hand = caster.Character and caster.Character:FindFirstChild("LeftHand")
	return if hand and hand:IsA("BasePart") then hand.Position else nil
end

local function playSound(position: Vector3)
	const point = Instance.new("Attachment")
	point.Parent = workspace.Terrain
	point.WorldPosition = position
	const sound = Instance.new("Sound")
	sound.SoundId = "rbxasset://sounds/impact_explosion_03.mp3"
	sound.Volume = 0.35
	-- Fast enough to sound like a crack.
	sound.PlaybackSpeed = 2.6
	sound.SoundGroup = SoundService.Effects
	sound.RollOffMaxDistance = 100
	sound.Parent = point
	sound:Play()
	Debris:AddItem(point, 3)
end

local function show(caster: Player, shown: PowerTypes.Shown)
	const from = getHandPosition(caster)
	if not from then
		return
	end
	const options = {
		Strands = if GraphicsClientService:GetPreset() == "Full" then 2 else 1,
		IsLively = not GuiService.ReducedMotionEnabled,
	}
	playSound(from)
	task.spawn(playBoltAsync, from, shown.To, options)
	for _, position in shown.Spread do
		-- One light for the whole cast, however many it reaches.
		task.spawn(playBoltAsync, shown.To, position, { Strands = 1, IsLively = false })
	end
end

function Module:Init()
	PowerClientService:RegisterPower("Shock", PowerCatalog.Shock, show)
	PowerClientService:AddBlocker(function(): boolean
		return GunClientService:IsReloading()
	end)
	GunClientService:SetLeftHandRaise(function(): number
		return PowerClientService:GetRaise()
	end)
end

return Module
