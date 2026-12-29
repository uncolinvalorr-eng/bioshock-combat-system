--!strict

const WaterServerService = require("../SystemPackage/WaterServerService")

local Module = {}

function Module:Init()
	WaterServerService:RegisterWaterTag("WaterVolume")
end

return Module
