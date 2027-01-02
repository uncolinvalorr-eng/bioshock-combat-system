--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const source = Vide.source

-- Sizes are written for a screen this tall, and grow on taller ones.
const REFERENCE_SHORT_SIDE = 1080
const MAX_SCALE = 3
const LARGE_DISPLAY_BOOST = 1.25
const PHONE_SHORT_SIDE = 600

const viewport = source(Vector2.new(1920, 1080))
const prefersTouch = source(false)
const isLargeDisplay = source(false)

local viewportConnection: RBXScriptConnection? = nil

local Module = {}

local function refresh()
	const camera = workspace.CurrentCamera
	Vide.batch(function()
		-- The size reads (1, 1) before the first frame.
		if camera and camera.ViewportSize.X > 1 and camera.ViewportSize.Y > 1 then
			viewport(camera.ViewportSize)
		end
		prefersTouch(UserInputService.PreferredInput == Enum.PreferredInput.Touch)
		isLargeDisplay(GuiService.ViewportDisplaySize == Enum.DisplaySize.Large)
	end)
end

local function watchCamera()
	if viewportConnection then
		viewportConnection:Disconnect()
	end
	const camera = workspace.CurrentCamera
	if camera then
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
	end
	refresh()
end

--[[
	The shorter side of the screen, in real pixels.
]]
function Module.shortSide(): number
	return math.min(viewport().X, viewport().Y)
end

--[[
	How much the whole UI grows on this screen, for a UIScale under a ScreenGui.
	Never under 1: small screens change layout instead.
]]
function Module.uiScale(): number
	const boost = if isLargeDisplay() then LARGE_DISPLAY_BOOST else 1
	return math.clamp(Module.shortSide() / REFERENCE_SHORT_SIDE * boost, 1, MAX_SCALE)
end

--[[
	Whether Roblox is showing its thumbstick and jump button.
]]
function Module.isTouch(): boolean
	return prefersTouch()
end

--[[
	Whether the screen is too short for the desktop layout.
]]
function Module.isPhone(): boolean
	return Module.shortSide() < PHONE_SHORT_SIDE
end

if RunService:IsRunning() then
	watchCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(refresh)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
end

return Module
