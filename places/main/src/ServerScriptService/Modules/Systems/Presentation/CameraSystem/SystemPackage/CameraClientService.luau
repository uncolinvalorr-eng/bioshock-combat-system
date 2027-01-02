--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

-- High and behind, always from the same side, so up on the screen is always -Z.
const OFFSET = Vector3.new(0, 46, 30)
const FIELD_OF_VIEW = 52

const player = Players.LocalPlayer

local function update()
	const camera = workspace.CurrentCamera
	const character = player.Character
	const root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	-- Roblox sets these back whenever a character spawns.
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = FIELD_OF_VIEW
	camera.CFrame = CFrame.lookAt(root.Position + OFFSET, root.Position)
	camera.Focus = root.CFrame
end

local Module = {}

function Module:Start()
	RunService:BindToRenderStep("OverheadCamera", Enum.RenderPriority.Camera.Value + 1, update)
end

return Module
