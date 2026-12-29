--!strict

const GunCatalog = require("./GunCatalog")
const GunServerService = require("../SystemPackage/GunServerService")

local Module = {}

function Module:Init()
	GunServerService:Configure({
		Guns = GunCatalog.Guns,
		First = GunCatalog.First,
		Walls = { workspace.Map, workspace.Terrain },
	})
end

return Module
