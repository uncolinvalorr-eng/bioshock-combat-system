--!strict

const SpawnNetwork = require("./SpawnNetwork")

local Module = {}

-- The server spawns the player once and respawns them after every death.
function Module:RequestPlay()
	SpawnNetwork.Play:FireServer()
end

return Module
