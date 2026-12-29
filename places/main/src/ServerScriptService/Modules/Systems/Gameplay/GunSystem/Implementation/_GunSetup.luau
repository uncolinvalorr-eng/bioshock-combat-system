--!strict

const GunCatalog = require("./GunCatalog")
const GunServerService = require("../SystemPackage/GunServerService")

local Module = {}

function Module:Init()
	GunServerService:Configure({
		Gun = GunCatalog.MachineGun,
		Walls = { workspace.Map, workspace.Terrain },
	})
end

return Module
