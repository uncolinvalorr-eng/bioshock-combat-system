--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const TeamServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/TeamSystem/SystemPackage/TeamServerService"
)

describe("TeamServerService", function()
	it("puts a new player on the smaller team", function()
		const first, second = Instance.new("Team"), Instance.new("Team")

		const picked = TeamServerService:PickTeam({ first, second }, { [first] = 3, [second] = 2 })

		expect(picked).toBe(second)
	end)

	it("picks the first team when both are level", function()
		const first, second = Instance.new("Team"), Instance.new("Team")

		const picked = TeamServerService:PickTeam({ first, second }, { [first] = 2, [second] = 2 })

		expect(picked).toBe(first)
	end)

	it("fills two empty teams with six players each", function()
		const first, second = Instance.new("Team"), Instance.new("Team")
		const counts: { [Team]: number? } = {}

		for _ = 1, 12 do
			const picked = TeamServerService:PickTeam({ first, second }, counts) :: Team
			counts[picked] = (counts[picked] or 0) + 1
		end

		expect(counts[first]).toBe(6)
		expect(counts[second]).toBe(6)
	end)
end)
