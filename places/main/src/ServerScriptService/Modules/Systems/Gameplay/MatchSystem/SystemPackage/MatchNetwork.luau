--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

export type Phase = "Waiting" | "Playing" | "Ended"

-- The project file creates these, so neither side has to wait for them.
return {
	Kill = ReplicatedStorage.Remotes.MatchKill :: RemoteEvent,
	-- Its attributes are the state of the round, so a player who joins late has it
	-- at once: Phase, EndsAt (server time), Goal, and Winner (a team's name, or
	-- empty for a draw). Each Team has its Kills as an attribute.
	State = ReplicatedStorage.Match :: Configuration,
}
