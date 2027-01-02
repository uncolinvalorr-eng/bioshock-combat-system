--!strict

const Players = game:GetService("Players")

const AnimalCatalog = require("@game/ServerScriptService/Modules/Animals/AnimalCatalog")
const Plot = require("@self/_Plot")

const COLUMNS = 4
const COLUMN_SPACING = 64
const ROW_SPACING = 54
const FIRST_ROW_Z = 50

type Zoo = {
	Slot: number,
	Plot: Plot.Plot,
	Animals: { Plot.OwnedAnimal },
}

const zoos: { [Player]: Zoo? } = {}

local function getFreeSlot(): number
	const taken: { [number]: boolean? } = {}
	for _, zoo in zoos do
		if zoo then
			taken[zoo.Slot] = true
		end
	end
	local slot = 1
	while taken[slot] do
		slot += 1
	end
	return slot
end

local function getSlotCenter(slot: number): Vector3
	const column = (slot - 1) % COLUMNS
	const row = math.floor((slot - 1) / COLUMNS)
	return Vector3.new(
		(column - (COLUMNS - 1) / 2) * COLUMN_SPACING,
		0,
		FIRST_ROW_Z + row * ROW_SPACING
	)
end

local function getIncome(zoo: Zoo): number
	local income = 0
	for _, animal in zoo.Animals do
		income += AnimalCatalog.getLook(animal.Name, animal.IsVariant).Income
	end
	return income
end

local function onPlayerAdded(player: Player)
	if zoos[player] then
		return
	end
	const slot = getFreeSlot()
	zoos[player] = {
		Slot = slot,
		Plot = Plot.build(player.DisplayName, getSlotCenter(slot)),
		Animals = {},
	}
	player:SetAttribute("Money", 0)
	player:SetAttribute("Income", 0)
end

local function onPlayerRemoving(player: Player)
	const zoo = zoos[player]
	if zoo then
		zoos[player] = nil
		zoo.Plot.Folder:Destroy()
	end
end

local function payEveryone()
	for player, zoo in zoos do
		const income = if zoo then getIncome(zoo) else 0
		if income > 0 then
			const money = (player:GetAttribute("Money") :: number?) or 0
			player:SetAttribute("Money", money + income)
		end
	end
end

local Module = {}

function Module:Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	task.spawn(function()
		while true do
			task.wait(1)
			payEveryone()
		end
	end)
end

--[[
	Gives the player an animal, which starts earning at once. Variants take the
	first pens.
]]
function Module:AddAnimal(player: Player, animalName: string, isVariant: boolean)
	const zoo = zoos[player]
	if not zoo then
		return
	end
	const animal = { Name = animalName, IsVariant = isVariant }
	if isVariant then
		table.insert(zoo.Animals, 1, animal)
	else
		table.insert(zoo.Animals, animal)
	end
	player:SetAttribute("Income", getIncome(zoo))
	Plot.showAnimals(zoo.Plot, zoo.Animals)
end

return Module
