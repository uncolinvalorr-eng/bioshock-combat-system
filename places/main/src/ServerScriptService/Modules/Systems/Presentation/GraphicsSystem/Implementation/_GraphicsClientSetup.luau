--!strict

const GraphicsClientService = require("../SystemPackage/GraphicsClientService")

local Module = {}

function Module:Init()
	GraphicsClientService:RegisterFullOnlyTag("FullGraphicsOnly")
	GraphicsClientService:RegisterFullShadowsTag("FullGraphicsShadows")
end

return Module
