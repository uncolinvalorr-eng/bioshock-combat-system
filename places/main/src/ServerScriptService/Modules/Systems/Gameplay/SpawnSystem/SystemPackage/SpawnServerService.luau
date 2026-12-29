--!strict

const CollectionService = game:GetService("CollectionService")
const Debris = game:GetService("Debris")
const Players = game:GetService("Players")

const SpawnNetwork = require("./SpawnNetwork")

-- Seconds a player can't be hurt after spawning.
const SHIELD_TIME = 3

local Module = {}

local focusTag: string? = nil
local hasPlayed: { [Player]: true } = {}

--[[
	Names the tag of a part to load the map around while a player is still in the
	menu and has no character.
]]
function Module:SetMenuFocusTag(tag: string)
	focusTag = tag
end

local function spawnAsync(player: Player)
	player:LoadCharacterAsync()
	player.ReplicationFocus = nil
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid then
		return
	end
	const shield = Instance.new("ForceField")
	-- Its sparkles fill a first-person view.
	shield.Visible = false
	shield.Parent = character
	Debris:AddItem(shield, SHIELD_TIME)
	humanoid.Died:Once(function()
		task.wait(Players.RespawnTime)
		if player.Parent then
			spawnAsync(player)
		end
	end)
end

local function onPlayerAdded(player: Player)
	const focus = focusTag and CollectionService:GetTagged(focusTag)[1]
	if focus and focus:IsA("BasePart") then
		player.ReplicationFocus = focus
	end
end

function Module:Start()
	SpawnNetwork.Play.OnServerEvent:Connect(function(player: Player)
		-- Later spawns belong to the death timer, so one request is enough.
		if hasPlayed[player] then
			return
		end
		hasPlayed[player] = true
		spawnAsync(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		hasPlayed[player] = nil
	end)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
end

return Module
