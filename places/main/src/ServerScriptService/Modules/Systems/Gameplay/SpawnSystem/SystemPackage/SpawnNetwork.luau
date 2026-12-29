--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The project file creates these, so neither side has to wait for them.
const remotes = ReplicatedStorage.Remotes

return {
	Play = remotes.Play :: RemoteEvent,
}
