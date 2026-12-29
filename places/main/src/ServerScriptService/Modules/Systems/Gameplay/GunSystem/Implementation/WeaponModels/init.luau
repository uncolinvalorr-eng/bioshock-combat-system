--!strict
-- The models made by art/weapons. Every part's pivot is the point it turns on,
-- and the body's pivot is the point the others are measured from.

const models = script.Models

return {
	Wrench = models.Wrench :: Model,
	Revolver = models.Revolver :: Model,
	MachineGun = models.MachineGun :: Model,
	Shotgun = models.Shotgun :: Model,
	GrenadeLauncher = models.GrenadeLauncher :: Model,
	ChemicalSprayer = models.ChemicalSprayer :: Model,
	Crossbow = models.Crossbow :: Model,
}
