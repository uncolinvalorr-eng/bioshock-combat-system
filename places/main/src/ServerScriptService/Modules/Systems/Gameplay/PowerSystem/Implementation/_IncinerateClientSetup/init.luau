--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")

const GraphicsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/GraphicsSystem/SystemPackage/GraphicsClientService"
)
const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const PowerCatalog = require("./PowerCatalog")
const PowerClientService = require("../SystemPackage/PowerClientService")
const PowerTypes = require("../SystemPackage/PowerTypes")
const CastEffects = require("./_CastEffects")
const IncinerateHand = require("@self/_IncinerateHand")
const newHandFire = require("@self/_HandFire")
const playBodyCast = require("./_BodyCast")
const playBurst = require("@self/_Burst")

const CAST_SOUND = "rbxassetid://127858513423552"
const BURST_SOUND = "rbxassetid://109307065103854"

const WINDUP = PowerCatalog.Incinerate.Windup
-- The flame sinks as the hand draws in, then flares as it snaps.
const DIM_TIME = 0.18
const DIM = 0.35
const FLARE = 1.5
-- After the snap the hand is bare until it is back in sight.
const RELIGHT_AT = 1
const RELIGHT_TIME = 0.3
-- When the flame takes in the equip movement.
const EQUIP_LIGHT_AT = 0.6

local Module = {}

local function getFlame(): number
	const gesture, elapsed = PowerClientService:GetGesture()
	if gesture == "Equip" then
		return math.clamp((elapsed - EQUIP_LIGHT_AT) / RELIGHT_TIME, 0, 1)
	elseif elapsed < DIM_TIME then
		return 1 + (DIM - 1) * elapsed / DIM_TIME
	elseif elapsed < WINDUP then
		return DIM + (FLARE - DIM) * (elapsed - DIM_TIME) / (WINDUP - DIM_TIME)
	end
	return math.clamp((elapsed - RELIGHT_AT) / RELIGHT_TIME, 0, 1)
end

local function show(caster: Player, shown: PowerTypes.Shown)
	const from = CastEffects.getHandPosition(caster)
	if from then
		CastEffects.playSound(CAST_SOUND, from, 0.25)
	end
	if caster.Character then
		playBodyCast(caster.Character)
	end
	CastEffects.playSound(BURST_SOUND, shown.To, 0.5)
	playBurst(
		shown.To,
		GraphicsClientService:GetPreset() == "Full",
		not GuiService.ReducedMotionEnabled
	)
end

function Module:Init()
	CastEffects.loadSound(CAST_SOUND)
	CastEffects.loadSound(BURST_SOUND)
	PowerClientService:RegisterPower("Incinerate", PowerCatalog.Incinerate, show, IncinerateHand)
end

function Module:Start()
	local fire: newHandFire.HandFire? = nil
	RunService.PreRender:Connect(function()
		const hand = GunClientService:GetLeftHand()
		if not hand then
			fire = nil
			return
		end
		local handFire = fire
		if handFire == nil or handFire.Hand ~= hand then
			const isFull = GraphicsClientService:GetPreset() == "Full"
			const new = newHandFire(hand, GunClientService.ArmScale, isFull)
			handFire = new
			fire = new
		end
		assert(handFire, "The fire was just made")
		const isShown = PowerClientService:GetSelected() == "Incinerate"
		const raise = if isShown then PowerClientService:GetHandPose() else 0
		-- A weak flame tells the player there isn't enough energy.
		const canCast = PowerClientService.Energy() >= PowerCatalog.Incinerate.Energy
			or PowerClientService:IsCasting()
		const strength = if canCast then 1 else 0.3
		handFire.Update(
			-- Out before the hand is back on the gun.
			math.clamp(raise * 2 - 1, 0, 1) * getFlame() * strength,
			raise * (0.55 + 0.45 * CastEffects.getPulse()) * strength,
			not GuiService.ReducedMotionEnabled
		)
	end)
end

return Module
