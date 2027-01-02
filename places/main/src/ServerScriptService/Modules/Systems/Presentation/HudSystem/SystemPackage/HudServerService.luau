--!strict

const HudNetwork = require("./HudNetwork")

local Module = {}

--[[
	Shows one line of text to a player for a few seconds.
]]
function Module:Notify(player: Player, text: string)
	HudNetwork.Notice:FireClient(player, text)
end

return Module
