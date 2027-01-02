--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const AbilityCatalog = require("./AbilityCatalog")
const CombatNetwork = require("./CombatNetwork")
const Effects = require("@self/_Effects")
const dash = require("@self/_Dash")

const ENEMY_TAG = "Enemy"
const AIM_ASSIST_RANGE = 22
const DASH_COOLDOWN = 1.1
-- How long the body keeps facing an attack before walking turns it again.
const FACE_TIME = 0.3
-- Roblox's own sword slash for R15 characters.
const SWING_ANIMATION = "rbxassetid://522635514"
const FLAT = Vector3.new(1, 0, 1)

const player = Players.LocalPlayer

const lastUsedAt: { [string]: Vide.Source<number> } = {
	Basic = Vide.source(-math.huge),
	Slam = Vide.source(-math.huge),
	Dash = Vide.source(-math.huge),
}

local isAttacking = false
local faceUntil = 0
local swing: AnimationTrack? = nil

local function getBody(): (Humanoid?, BasePart?)
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	const root = humanoid and humanoid.RootPart
	if not humanoid or not root or humanoid.Health <= 0 then
		return nil, nil
	end
	return humanoid, root
end

local function getMouseDirection(root: BasePart): Vector3?
	const camera = workspace.CurrentCamera
	const mouse = UserInputService:GetMouseLocation()
	const ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	if ray.Direction.Y > -0.01 then
		return nil
	end
	const distance = (root.Position.Y - ray.Origin.Y) / ray.Direction.Y
	const offset = (ray.Origin + ray.Direction * distance - root.Position) * FLAT
	return if offset.Magnitude > 0.1 then offset.Unit else nil
end

local function getNearestEnemyDirection(root: BasePart): Vector3?
	local best: Vector3? = nil
	local bestDistance = AIM_ASSIST_RANGE
	for _, enemy in CollectionService:GetTagged(ENEMY_TAG) do
		if not enemy:IsA("Model") then
			continue
		end
		const offset = (enemy:GetPivot().Position - root.Position) * FLAT
		if offset.Magnitude > 0.1 and offset.Magnitude < bestDistance then
			best, bestDistance = offset.Unit, offset.Magnitude
		end
	end
	return best
end

-- A mouse points at its target. Touch and gamepad have no pointer, so they aim at
-- the nearest enemy.
local function getAim(root: BasePart): Vector3
	const isMouse = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	const aim = if isMouse then getMouseDirection(root) else getNearestEnemyDirection(root)
	return aim or (root.CFrame.LookVector * FLAT).Unit
end

local function isReady(name: string, cooldown: number): boolean
	return os.clock() >= lastUsedAt[name]() + cooldown
end

local function use(abilityName: AbilityCatalog.AbilityName)
	const ability = AbilityCatalog.get(abilityName)
	const humanoid, root = getBody()
	if not humanoid or not root or not isReady(abilityName, ability.Cooldown) then
		return
	end
	if ((player:GetAttribute("Level") :: number?) or 1) < ability.UnlockLevel then
		return
	end
	lastUsedAt[abilityName](os.clock())

	const direction = getAim(root)
	CombatNetwork.Attack:FireServer(abilityName, direction)
	humanoid.AutoRotate = false
	faceUntil = os.clock() + FACE_TIME
	root.CFrame = CFrame.lookAlong(root.Position, direction)
	if swing then
		swing:Play(0.05, 1, 1.6)
	end
	if ability.MinDot <= -1 then
		Effects.showRing(root.Position - Vector3.yAxis * 3, ability.Range)
	end
end

local function onHits(hits: { { Position: Vector3, Amount: number } })
	for _, hit in hits do
		Effects.showNumber(hit.Position, hit.Amount)
	end
end

local function loadSwingAsync(character: Model)
	swing = nil
	const humanoid = character:WaitForChild("Humanoid", 10)
	const animator = humanoid and humanoid:WaitForChild("Animator", 10)
	if
		not humanoid
		or not humanoid:IsA("Humanoid")
		or not animator
		or not animator:IsA("Animator")
		or humanoid.RigType ~= Enum.HumanoidRigType.R15
	then
		return
	end
	const animation = Instance.new("Animation")
	animation.AnimationId = SWING_ANIMATION
	const track = animator:LoadAnimation(animation)
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = false
	swing = track
end

local function update()
	if isAttacking then
		use("Basic")
	end
	if faceUntil > 0 and os.clock() >= faceUntil then
		faceUntil = 0
		const humanoid = getBody()
		if humanoid then
			humanoid.AutoRotate = true
		end
	end
end

local Module = {}

Module.DashCooldown = DASH_COOLDOWN

function Module:SetAttacking(shouldAttack: boolean)
	isAttacking = shouldAttack
end

function Module:UseSlam()
	use("Slam")
end

function Module:Dash()
	const humanoid = getBody()
	if humanoid and isReady("Dash", DASH_COOLDOWN) and dash(humanoid) then
		lastUsedAt.Dash(os.clock())
	end
end

--[[
	The os.clock time of the last use, as a Vide source.
]]
function Module:GetLastUsedAt(name: "Basic" | "Slam" | "Dash"): () -> number
	return lastUsedAt[name]
end

local function onInputBegan(input: InputObject, isHandled: boolean)
	if isHandled then
		return
	end
	const key = input.KeyCode
	if input.UserInputType == Enum.UserInputType.MouseButton1 or key == Enum.KeyCode.ButtonR2 then
		Module:SetAttacking(true)
	elseif key == Enum.KeyCode.E or key == Enum.KeyCode.ButtonX then
		Module:UseSlam()
	elseif key == Enum.KeyCode.Space or key == Enum.KeyCode.ButtonB then
		Module:Dash()
	end
end

local function onInputEnded(input: InputObject)
	if
		input.UserInputType == Enum.UserInputType.MouseButton1
		or input.KeyCode == Enum.KeyCode.ButtonR2
	then
		Module:SetAttacking(false)
	end
end

function Module:Start()
	UserInputService.InputBegan:Connect(onInputBegan)
	UserInputService.InputEnded:Connect(onInputEnded)
	-- The release never arrives when the window loses focus mid-press.
	UserInputService.WindowFocusReleased:Connect(function()
		Module:SetAttacking(false)
	end)
	CombatNetwork.Hits.OnClientEvent:Connect(onHits)
	RunService.Heartbeat:Connect(update)
	player.CharacterAdded:Connect(loadSwingAsync)
	if player.Character then
		task.spawn(loadSwingAsync, player.Character)
	end
end

return Module
