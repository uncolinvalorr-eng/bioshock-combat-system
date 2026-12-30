--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Stun = require("@game/ServerScriptService/Modules/Utilities/Stun")

-- A character whose stun ended this many seconds ago.
local function newStunned(endedAgo: number): Model
	const character = Instance.new("Model")
	character:SetAttribute(Stun.Attribute, workspace:GetServerTimeNow() - endedAgo)
	return character
end

describe("Stun", function()
	it("stuns someone who was never stunned", function()
		const character = Instance.new("Model")
		expect(Stun.isStunned(character)).toBe(false)
		expect(Stun.apply(character, 5)).toBe(true)
		expect(Stun.isStunned(character)).toBe(true)
	end)

	it("ends by itself", function()
		expect(Stun.isStunned(newStunned(0.1))).toBe(false)
	end)

	it("counts a stun that just ended for a late hit", function()
		expect(Stun.isStunned(newStunned(0.1), 0.25)).toBe(true)
		expect(Stun.isStunned(newStunned(0.5), 0.25)).toBe(false)
	end)

	it("refuses a second stun until the gap has passed", function()
		const character = newStunned(Stun.Gap - 1)
		expect(Stun.apply(character, 5)).toBe(false)
		expect(Stun.isStunned(character)).toBe(false)
		expect(Stun.apply(newStunned(Stun.Gap + 1), 5)).toBe(true)
	end)
end)
