--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const SpawnNetwork = require("./SpawnNetwork")

local Module = {}

-- The camera keeps the direction it had in the menu or at death, which can be a
-- wall. This turns it the way the spawn faces.
local function faceSpawnAsync(character: Model)
	const root = character:WaitForChild("HumanoidRootPart", 10)
	-- By the next frame the menu has let go of the camera.
	RunService.PreRender:Wait()
	if not root or not root:IsA("BasePart") or not character.Parent then
		return
	end
	const camera = workspace.CurrentCamera
	const position = camera.CFrame.Position
	camera.CFrame = CFrame.lookAt(position, position + root.CFrame.LookVector)
end

function Module:Start()
	-- Signals run in their own thread, so waiting here holds nothing up.
	Players.LocalPlayer.CharacterAdded:Connect(faceSpawnAsync)
end

-- The server spawns the player once and respawns them after every death.
function Module:RequestPlay()
	SpawnNetwork.Play:FireServer()
end

return Module
