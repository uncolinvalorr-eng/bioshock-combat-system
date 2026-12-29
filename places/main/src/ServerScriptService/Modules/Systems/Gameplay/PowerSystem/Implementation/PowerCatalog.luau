--!strict

const PowerTypes = require("../SystemPackage/PowerTypes")

const Shock: PowerTypes.PowerStats = {
	Title = "SHOCK",
	ShortTitle = "SHOCK",
	Slot = 1,
	Energy = 20,
	Cooldown = 1,
	Windup = 0.15,
	Range = 60,
}

const Incinerate: PowerTypes.PowerStats = {
	Title = "INCINERATE",
	ShortTitle = "BURN",
	Slot = 2,
	Energy = 25,
	Cooldown = 1.5,
	-- The flame grows in the palm for this long before the snap.
	Windup = 0.3,
	Range = 40,
}

return { Shock = Shock, Incinerate = Incinerate }
