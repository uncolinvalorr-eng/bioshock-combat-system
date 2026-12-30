--!strict

const Players = game:GetService("Players")

local Module = {}

local config: { OutlineTransparency: number }? = nil

function Module:Configure(newConfig: { OutlineTransparency: number })
	config = newConfig
end

-- Draws a line in the team's color around a teammate, and nothing around others.
local function update(player: Player)
	const character = player.Character
	if not config or not character then
		return
	end
	const team = Players.LocalPlayer.Team
	const old = character:FindFirstChild("TeammateOutline")
	if not team or player.Team ~= team then
		if old then
			old:Destroy()
		end
		return
	end
	const outline = if old and old:IsA("Highlight") then old else Instance.new("Highlight")
	outline.Name = "TeammateOutline"
	outline.FillTransparency = 1
	outline.OutlineTransparency = config.OutlineTransparency
	outline.OutlineColor = team.TeamColor.Color
	-- Walls hide it, so it never shows where a fight is.
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Parent = character
end

local function onPlayerAdded(player: Player)
	if player == Players.LocalPlayer then
		return
	end
	player.CharacterAdded:Connect(function()
		update(player)
	end)
	player:GetPropertyChangedSignal("Team"):Connect(function()
		update(player)
	end)
	update(player)
end

function Module:Start()
	Players.LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
		for _, player in Players:GetPlayers() do
			if player ~= Players.LocalPlayer then
				update(player)
			end
		end
	end)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
end

return Module
