--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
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
const ShockHand = require("@self/_ShockHand")
const flashPalm = require("@self/_PalmFlash")
const newHandSparks = require("@self/_HandSparks")
const playBodyCast = require("./_BodyCast")
const playBoltAsync = require("@self/_Bolt")

const CAST_SOUND = "rbxassetid://76849183206691"

local Module = {}

local function show(caster: Player, shown: PowerTypes.Shown)
	const from = CastEffects.getHandPosition(caster)
	if not from then
		return
	end
	const options = {
		Strands = if GraphicsClientService:GetPreset() == "Full" then 2 else 1,
		IsLively = not GuiService.ReducedMotionEnabled,
	}
	CastEffects.playSound(CAST_SOUND, from, 0.35)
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
	CastEffects.loadSound(CAST_SOUND)
	PowerClientService:RegisterPower("Shock", PowerCatalog.Shock, show, ShockHand)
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
			const arcCount = if GraphicsClientService:GetPreset() == "Full" then 3 else 1
			const new = newHandSparks(hand, GunClientService.ArmScale, arcCount)
			handSparks = new
			sparks = new
		end
		const isShown = PowerClientService:GetSelected() == "Shock"
		const raise = if isShown then PowerClientService:GetHandPose() else 0
		const canCast = PowerClientService.Energy() >= PowerCatalog.Shock.Energy
		-- Weak sparks tell the player there isn't enough energy.
		assert(handSparks, "The sparks were just made")
		handSparks.Update(
			raise * CastEffects.getPulse() * (if canCast then 1 else 0.25),
			not GuiService.ReducedMotionEnabled
		)
	end)
end

return Module
