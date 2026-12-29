--!strict
--[[
	Keeps the room readable while Roblox prepares its lamps. At low graphics
	quality, lamps light things only through a stored copy of the lighting, which
	took 13 to 26 seconds to appear after joining. Until then only Ambient lights
	the room, so it starts high and eases down to the place's own setting.
]]

const Lighting = game:GetService("Lighting")
const RunService = game:GetService("RunService")
const TweenService = game:GetService("TweenService")

const START = Color3.fromRGB(205, 210, 215)
const HOLD = 22
-- A slow frame counts as no more than this. The lamps come later on a device that
-- stutters, so the wait has to stretch with it.
const LONGEST_FRAME = 1 / 30
const FADE = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local Module = {}

function Module:Start()
	const goal = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient }
	Lighting.Ambient = START
	Lighting.OutdoorAmbient = START
	local held = 0
	local connection: RBXScriptConnection
	connection = RunService.PreRender:Connect(function(deltaTime: number)
		held += math.min(deltaTime, LONGEST_FRAME)
		if held >= HOLD then
			connection:Disconnect()
			TweenService:Create(Lighting, FADE, goal):Play()
		end
	end)
end

return Module
