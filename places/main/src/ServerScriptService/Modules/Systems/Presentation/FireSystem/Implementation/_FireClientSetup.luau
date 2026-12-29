--!strict

const FireClientService = require("../SystemPackage/FireClientService")

local Module = {}

function Module:Init()
	FireClientService:RegisterFireTag("SmallFire", { DetailTag = "FullGraphicsOnly" })
end

return Module
