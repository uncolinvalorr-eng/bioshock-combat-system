--!strict

const TeamClientService = require("../SystemPackage/TeamClientService")

local Module = {}

function Module:Init()
	TeamClientService:Configure({ OutlineTransparency = 0.3 })
end

return Module
