--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MatchRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MatchSystem/SystemPackage/MatchRules"
)

describe("MatchRules", function()
	it("gives the win to the team with more kills", function()
		expect(MatchRules.getWinner({ Brass = 12, Tide = 31 })).toBe("Tide")
	end)

	it("calls level scores a draw", function()
		expect(MatchRules.getWinner({ Brass = 7, Tide = 7 })).toBeNil()
	end)

	it("ends the round when a team reaches the goal", function()
		expect(MatchRules.isOver({ Brass = 50, Tide = 3 }, 50, 200)).toBe(true)
	end)

	it("ends the round when time runs out", function()
		expect(MatchRules.isOver({ Brass = 1, Tide = 3 }, 50, 0)).toBe(true)
	end)

	it("keeps going below the goal with time left", function()
		expect(MatchRules.isOver({ Brass = 49, Tide = 49 }, 50, 0.1)).toBe(false)
	end)

	it("writes the time as minutes and seconds", function()
		expect(MatchRules.formatTime(600)).toBe("10:00")
		expect(MatchRules.formatTime(64.2)).toBe("1:05")
		expect(MatchRules.formatTime(-3)).toBe("0:00")
	end)
end)
