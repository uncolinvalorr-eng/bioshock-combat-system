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
			Main = CFrame.lookAt(Vector3.new(5, 6.5, 1), Vector3.new(-3, 6.5, -30)),
			Settings = CFrame.lookAt(Vector3.new(0.5, 7, -13), Vector3.new(13, 8.5, -17)),
			-- Leads the move past the crates.
			Corner = Vector3.new(2, 7.5, -8),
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
