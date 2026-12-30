--!strict

const SoundService = game:GetService("SoundService")

const GraphicsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/GraphicsSystem/SystemPackage/GraphicsClientService"
)
const MenuClientService = require("../SystemPackage/MenuClientService")
const SpawnClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SpawnSystem/SystemPackage/SpawnClientService"
)

local Module = {}

function Module:Init()
	MenuClientService:Configure({
		Title = "THE MERIDIAN",
		Views = {
			Main = CFrame.lookAt(Vector3.new(4, 8, 36), Vector3.new(-9, 9, 0)),
			Settings = CFrame.lookAt(Vector3.new(6, 8.5, 31), Vector3.new(26, 9.5, 0)),
			Corner = Vector3.new(5, 8.5, 33),
		},
		GetPreset = function()
			return GraphicsClientService:GetPreset()
		end,
		OnPreset = function(preset)
			GraphicsClientService:SetPreset(preset)
		end,
		OnVolume = function(volume)
			SoundService.Effects.Volume = volume
		end,
		OnPlay = function()
			SpawnClientService:RequestPlay()
		end,
	})
end

return Module
