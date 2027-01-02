--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The project file creates this, so neither side has to wait for it.
const remotes = ReplicatedStorage.Remotes

return {
	-- Server to client: text.
	Notice = remotes.Notice :: RemoteEvent,
}
