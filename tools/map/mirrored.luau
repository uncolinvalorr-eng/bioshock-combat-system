--!strict

-- Collects scenery for both ends of the map: whatever is added also gets a copy
-- turned half a circle around the middle, like the pieces in arena.luau.
local roblox = require("@lune/roblox")

local Arena = require("./arena")

local CFrame = roblox.CFrame

export type Extra = {
	Transparency: number?,
	Shape: ("Cylinder" | "Ball" | "Puddle")?,
	Text: string?,
	TextColor: { number }?,
	-- Players and bullets hit it.
	IsSolid: boolean?,
}

local Module = {}

function Module.turn(cframe: CFrame): CFrame
	return CFrame.Angles(0, math.pi, 0) * cframe
end

function Module.newAdder(pieces: { Arena.Piece })
	return function(
		name: string,
		size: Vector3,
		cframe: CFrame,
		material: string,
		color: { number },
		extra: Extra?
	)
		local options: Extra = extra or {}
		for _, place in { cframe, Module.turn(cframe) } do
			table.insert(pieces, {
				Name = name,
				Size = size,
				CFrame = place,
				Material = material,
				Color = color,
				Transparency = options.Transparency,
				Shape = options.Shape,
				Text = options.Text,
				TextColor = options.TextColor,
				IsScenery = not options.IsSolid,
			})
		end
	end
end

-- The same numbers every run, so a rebuild only changes what was edited.
function Module.newRandom(seed: number): (low: number, high: number) -> number
	local state = seed
	return function(low: number, high: number): number
		state = (state * 16807) % 2147483647
		return low + (high - low) * state / 2147483647
	end
end

return Module
