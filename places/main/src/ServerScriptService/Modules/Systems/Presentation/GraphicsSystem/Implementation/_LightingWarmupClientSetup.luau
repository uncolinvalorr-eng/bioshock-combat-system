--!strict
--[[
	Keeps the room readable while Roblox prepares its lamps. At low graphics
	quality, lamps light things only through a stored copy of the lighting, which
	took about 13 seconds to appear after joining. Until then only Ambient lights
	the room, so it starts high and eases down to the place's own setting.
]]

const Lighting = game:GetService("Lighting")
const TweenService = game:GetService("TweenService")

const START = Color3.fromRGB(205, 210, 215)
const HOLD = 16
const FADE = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local Module = {}

function Module:Start()
	const goal = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient }
	Lighting.Ambient = START
	Lighting.OutdoorAmbient = START
	task.delay(HOLD, function()
		TweenService:Create(Lighting, FADE, goal):Play()
	end)
end

return Module
