--!strict

const FootstepClientService = require("../SystemPackage/FootstepClientService")

local Module = {}

function Module:Init()
	-- The recordings and their sources are in art/sounds.
	FootstepClientService:SetStepSounds({
		Stone = {
			"rbxassetid://82225533771082",
			"rbxassetid://96299375304593",
			"rbxassetid://118331914754953",
		},
		Metal = {
			"rbxassetid://80684770751303",
			"rbxassetid://112037323791316",
			"rbxassetid://87770166181240",
			"rbxassetid://75654441244041",
		},
		Wood = {
			"rbxassetid://103793585232978",
			"rbxassetid://140136411936854",
			"rbxassetid://128212699286609",
			"rbxassetid://95818340662092",
		},
		Soft = {
			"rbxassetid://111416329961574",
			"rbxassetid://114148236433786",
			"rbxassetid://70641755895340",
			"rbxassetid://82143095032290",
		},
		Water = {
			"rbxassetid://137941799777913",
			"rbxassetid://119121844736649",
			"rbxassetid://82476110244986",
			"rbxassetid://130957811237922",
		},
	})
	FootstepClientService:SetCharacterSounds({
		Died = "rbxassetid://113131211147543",
		GettingUp = "rbxassetid://77486930132943",
		Jumping = "rbxassetid://77486930132943",
		Landing = "rbxassetid://104178530274531",
		Splash = "rbxassetid://131406510554744",
		Swimming = "rbxassetid://128606467219659",
	})
end

return Module
