--!strict

const Players = game:GetService("Players")

const AreaBuilder = require("@self/_AreaBuilder")
const generateLayout = require("@self/_AreaLayout")

const AREA_SIZE = 260
-- Far enough apart that no area is ever in view of another, or of the base.
const AREA_SPACING = 700
const FIRST_AREA_X = 2000
const PORTAL_POSITION = Vector3.new(0, 0, -45)
const BASE_POSITION = Vector3.new(0, 0, 0)
const PAD_REACH = 6
const CHECK_TIME = 0.2
const PORTAL_COLOR = Color3.fromRGB(255, 140, 40)
const EXIT_COLOR = Color3.fromRGB(70, 160, 255)

export type Area = {
	Slot: number,
	Origin: Vector3,
	Folder: Folder,
	BossPosition: Vector3,
	Packs: { Vector3 },
	Exits: { Vector3 },
}

type EnteredCallback = (player: Player, area: Area) -> ()
type LeftCallback = (player: Player) -> ()

const areas: { [Player]: Area? } = {}
const enteredCallbacks: { EnteredCallback } = {}
const leftCallbacks: { LeftCallback } = {}
-- Players being moved, so one step onto a pad counts once.
const travelers: { [Player]: boolean? } = {}

local function getFreeSlot(): number
	const taken: { [number]: boolean? } = {}
	for _, area in areas do
		if area then
			taken[area.Slot] = true
		end
	end
	local slot = 1
	while taken[slot] do
		slot += 1
	end
	return slot
end

local function getLivingCharacter(player: Player): (Model?, BasePart?)
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	const root = humanoid and humanoid.RootPart
	if not character or not humanoid or not root or humanoid.Health <= 0 then
		return nil, nil
	end
	return character, root
end

local function moveAsync(player: Player, position: Vector3)
	-- Streaming can time out on a slow phone. The move still happens then, and the
	-- ground arrives a little later.
	pcall(function()
		player:RequestStreamAroundAsync(position, 3)
	end)
	const character = getLivingCharacter(player)
	if character then
		character:PivotTo(CFrame.new(position + Vector3.yAxis * 4))
	end
end

local function isOnPad(root: BasePart, pad: Vector3): boolean
	return ((root.Position - pad) * Vector3.new(1, 0, 1)).Magnitude <= PAD_REACH
end

local function addExit(area: Area, position: Vector3)
	AreaBuilder.buildPad("Return to base", EXIT_COLOR, position, area.Folder)
	table.insert(area.Exits, position)
end

local function closeArea(player: Player)
	const area = areas[player]
	if not area then
		return
	end
	areas[player] = nil
	for _, callback in leftCallbacks do
		callback(player)
	end
	area.Folder:Destroy()
end

local function enterAsync(player: Player)
	const random = Random.new()
	const slot = getFreeSlot()
	const origin = Vector3.new(FIRST_AREA_X + (slot - 1) * AREA_SPACING, 0, 0)
	const layout = generateLayout(random, AREA_SIZE)
	const folder = AreaBuilder.buildGround(origin, AREA_SIZE, layout, random)
	folder.Parent = workspace

	const packs: { Vector3 } = {}
	for _, pack in layout.Packs do
		table.insert(packs, origin + pack)
	end
	const area: Area = {
		Slot = slot,
		Origin = origin,
		Folder = folder,
		BossPosition = origin + layout.BossPosition,
		Packs = packs,
		Exits = {},
	}
	areas[player] = area
	addExit(area, origin + layout.Entry + Vector3.new(16, 0, 6))
	for _, callback in enteredCallbacks do
		callback(player, area)
	end
	moveAsync(player, origin + layout.Entry)
end

local function checkPads(player: Player)
	const _, root = getLivingCharacter(player)
	if not root or travelers[player] then
		return
	end
	const area = areas[player]
	local travelAsync: (() -> ())? = nil
	if area then
		for _, exit in area.Exits do
			if isOnPad(root, exit) then
				travelAsync = function()
					moveAsync(player, BASE_POSITION)
					closeArea(player)
				end
			end
		end
	elseif isOnPad(root, PORTAL_POSITION) then
		travelAsync = function()
			enterAsync(player)
		end
	end
	if travelAsync then
		travelers[player] = true
		task.spawn(function()
			travelAsync()
			travelers[player] = nil
			-- They may have left the game while the ground was loading.
			if player.Parent ~= Players then
				closeArea(player)
			end
		end)
	end
end

local function onPlayerAdded(player: Player)
	-- A new character starts at the base, so the area they died in is done.
	player.CharacterAdded:Connect(function()
		closeArea(player)
	end)
end

local Module = {}

function Module:Start()
	AreaBuilder.buildPad("Enter the Wilds", PORTAL_COLOR, PORTAL_POSITION, workspace)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(closeArea)
	task.spawn(function()
		while true do
			for _, player in Players:GetPlayers() do
				checkPads(player)
			end
			task.wait(CHECK_TIME)
		end
	end)
end

--[[
	Calls back once a player's own area is built, just before they arrive. The
	callback must not yield.
]]
function Module:OnEntered(callback: EnteredCallback)
	table.insert(enteredCallbacks, callback)
end

-- The callback runs while the area's folder still exists.
function Module:OnLeft(callback: LeftCallback)
	table.insert(leftCallbacks, callback)
end

--[[
	Adds another way home, such as where the boss stood.
]]
function Module:OpenExit(player: Player, position: Vector3)
	const area = areas[player]
	if area then
		addExit(area, Vector3.new(position.X, area.Origin.Y, position.Z))
	end
end

return Module
