--!strict
-- What every power's look needs: where the casting hand is, how brightly it
-- glows, and a sound at a place.

const Debris = game:GetService("Debris")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const SoundService = game:GetService("SoundService")

const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)
const PowerClientService = require("../SystemPackage/PowerClientService")

-- The glow comes and goes slowly, less than once a second.
const PULSE_SECONDS = 1.4

local function getHandPosition(caster: Player): Vector3?
	if caster == Players.LocalPlayer then
		return GunClientService:GetLeftHandPosition()
	end
	const hand = caster.Character and caster.Character:FindFirstChild("LeftHand")
	return if hand and hand:IsA("BasePart") then hand.Position else nil
end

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

-- Keeps one copy in the place, so the first cast isn't late.
local function loadSound(soundId: string)
	const sound = Instance.new("Sound")
	sound.Name = "LoadedCast"
	sound.SoundId = soundId
	sound.Parent = SoundService
end

local function playSound(soundId: string, position: Vector3, volume: number)
	const point = Instance.new("Attachment")
	point.Parent = workspace.Terrain
	point.WorldPosition = position
	const sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = 0.95 + math.random() * 0.1
	sound.SoundGroup = SoundService.Effects
	sound.RollOffMaxDistance = 100
	sound.Parent = point
	sound:Play()
	Debris:AddItem(point, 3)
end

return {
	getHandPosition = getHandPosition,
	getPulse = getPulse,
	loadSound = loadSound,
	playSound = playSound,
}
