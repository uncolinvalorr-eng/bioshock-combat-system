--!strict

const Debris = game:GetService("Debris")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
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
const ShockHand = require("@self/_ShockHand")
const flashPalm = require("@self/_PalmFlash")
const newHandSparks = require("@self/_HandSparks")
const playBodyCast = require("@self/_BodyCast")
const playBoltAsync = require("@self/_Bolt")

-- The glow comes and goes slowly, less than once a second.
const PULSE_SECONDS = 1.4

local Module = {}

-- Up in 0.15 seconds, bright for 0.45, down in 0.2, and dim for the rest.
local function getPulse(): number
	if GuiService.ReducedMotionEnabled then
		return 0.5
	end
	if PowerClientService:IsCasting() then
		return 1
	end
	const now = os.clock() % PULSE_SECONDS
	const up = math.clamp(now / 0.15, 0, 1)
	const down = math.clamp((now - 0.6) / 0.2, 0, 1)
	return 0.15 + 0.85 * up * (1 - down)
end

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
	if caster.Character then
		playBodyCast(caster.Character)
	end
	const hand = GunClientService:GetLeftHand()
	if hand and caster == Players.LocalPlayer then
		flashPalm(hand, GunClientService.ArmScale, options.IsLively)
	end
	task.spawn(playBoltAsync, from, shown.To, options)
	for _, position in shown.Spread do
		-- One light for the whole cast, however many it reaches.
		task.spawn(playBoltAsync, shown.To, position, { Strands = 1, IsLively = false })
	end
end

function Module:Init()
	PowerClientService:RegisterPower("Shock", PowerCatalog.Shock, show, ShockHand)
	PowerClientService:AddBlocker(function(): boolean
		return GunClientService:IsReloading()
	end)
	GunClientService:SetLeftHandPose(function(): (number, PowerTypes.ArmPose?)
		-- The gun needs both hands for these.
		if GunClientService:IsReloading() or GunClientService.IsAiming() then
			PowerClientService:Lower()
		end
		return PowerClientService:GetHandPose()
	end)
end

function Module:Start()
	local sparks: newHandSparks.HandSparks? = nil
	RunService.PreRender:Connect(function()
		const hand = GunClientService:GetLeftHand()
		if not hand then
			sparks = nil
			return
		end
		local handSparks = sparks
		if handSparks == nil or handSparks.Hand ~= hand then
			-- A new hand means the player just spawned.
			const arcCount = if GraphicsClientService:GetPreset() == "Full" then 3 else 1
			const new = newHandSparks(hand, GunClientService.ArmScale, arcCount)
			handSparks = new
			sparks = new
			PowerClientService:Equip()
		end
		const raise = PowerClientService:GetHandPose()
		const canCast = PowerClientService.Energy() >= PowerCatalog.Shock.Energy
		-- Weak sparks tell the player there isn't enough energy.
		assert(handSparks, "The sparks were just made")
		handSparks.Update(
			raise * getPulse() * (if canCast then 1 else 0.25),
			not GuiService.ReducedMotionEnabled
		)
	end)
end

return Module
