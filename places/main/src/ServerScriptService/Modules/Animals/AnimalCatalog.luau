--!strict

export type Look = {
	DisplayName: string,
	-- Money a second while it lives at the base.
	Income: number,
}

export type Animal = {
	MaxHealth: number,
	Normal: Look,
	Variant: Look,
	-- From 0 to 1. High while the game is a test, so the second phase is seen.
	VariantChance: number,
}

const animals: { [string]: Animal? } = {
	Bear = {
		MaxHealth = 900,
		VariantChance = 0.35,
		Normal = {
			DisplayName = "Bear",
			Income = 2,
		},
		Variant = {
			DisplayName = "Golden Bear",
			Income = 10,
		},
	},
}

local Module = {}

function Module.get(animalName: string): Animal
	const animal = animals[animalName]
	if not animal then
		error(`There is no animal named {animalName}`)
	end
	return animal
end

function Module.getLook(animalName: string, isVariant: boolean): Look
	const animal = Module.get(animalName)
	return if isVariant then animal.Variant else animal.Normal
end

return Module
