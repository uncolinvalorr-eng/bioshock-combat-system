--!strict

const SpawnServerService = require("../SystemPackage/SpawnServerService")

local Module = {}

function Module:Init()
	SpawnServerService:SetMenuFocusTag("MenuFocus")
end

return Module
