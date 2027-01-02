--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The project file creates these, so neither side has to wait for them.
const remotes = ReplicatedStorage.Remotes

return {
	-- Client to server: ability name, direction.
	Attack = remotes.Attack :: RemoteEvent,
	-- Server to client: a list of { Position, Amount }.
	Hits = remotes.Hits :: RemoteEvent,
}
