--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The project file creates these, so neither side has to wait for them.
const remotes = ReplicatedStorage.Remotes

return {
	-- The attribute on a Player that holds their energy.
	EnergyAttribute = "Energy",
	MaxEnergy = 100,
	Cast = remotes.PowerCast :: RemoteEvent,
	Shown = remotes.PowerShown :: RemoteEvent,
}
