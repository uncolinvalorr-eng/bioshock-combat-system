--!strict
const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")
const TweenService = game:GetService("TweenService")

const MOVE_TIME = 0.8
const BIND_NAME = "MenuCamera"

local from = CFrame.identity
local goal = CFrame.identity
local corner = Vector3.zero
local elapsed = MOVE_TIME

local function stepMenuCamera(deltaTime: number)
	const camera = workspace.CurrentCamera
	elapsed = math.min(elapsed + deltaTime, MOVE_TIME)
	const alpha = TweenService:GetValue(
		elapsed / MOVE_TIME,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut
	)
	const straight = from:Lerp(goal, alpha)
	-- Bends the path toward the corner, so the camera goes through a doorway
	-- instead of the wall beside it.
	const firstLeg = from.Position:Lerp(corner, alpha)
	const secondLeg = corner:Lerp(goal.Position, alpha)
	camera.CFrame = straight.Rotation + firstLeg:Lerp(secondLeg, alpha)
	-- Lights far from the focus may not render, and a Scriptable camera never
	-- moves its focus by itself.
	camera.Focus = camera.CFrame * CFrame.new(0, 0, -10)
end

local function openMenu(view: CFrame)
	from, goal, elapsed = view, view, MOVE_TIME
	corner = view.Position
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value, stepMenuCamera)
end

local function moveMenuTo(view: CFrame, doorway: Vector3?)
	-- Starting from where the camera is now lets a new press interrupt a move.
	from = workspace.CurrentCamera.CFrame
	goal = view
	corner = doorway or (from.Position + view.Position) / 2
	elapsed = if GuiService.ReducedMotionEnabled then MOVE_TIME else 0
end

local function closeMenu()
	RunService:UnbindFromRenderStep(BIND_NAME)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
end

return {
	openMenu = openMenu,
	moveMenuTo = moveMenuTo,
	closeMenu = closeMenu,
}
