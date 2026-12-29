--!strict

const Debris = game:GetService("Debris")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const SoundService = game:GetService("SoundService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const GunNetwork = require("./GunNetwork")
const GunTypes = require("./GunTypes")
const MuzzleFlash = require("@self/_MuzzleFlash")
const Recoil = require("@self/_Recoil")
const newGunModel = require("@self/_GunModel")
const reloadPose = require("@self/_ReloadPose")

const SCALE = 0.2
const SWAY_AMOUNT = 0.15
const SWAY_LIMIT = math.rad(5)
const SWAY_CATCH_UP = 12
const OFFSET = CFrame.new(0, -1.2, -1.5)
const REST = CFrame.new(0.62, 0.62, -0.35)
-- Puts the notch between the rear sights on the middle of the screen.
const AIM = CFrame.new(0, 0.965, -0.3)
-- The left arm while its hand is on the gun.
const LEFT_SHOULDER = Vector3.new(-0.6, -1.6, 0.6)
const LEFT_ELBOW = Vector3.new(-1, -0.6, 0.2)
const APPEARANCE_WAIT = 2
const MAX_HOLES = 30
-- What a full lunge does to the view.
const LUNGE_WIDEN = 6
const LUNGE_ROLL = math.rad(2)
const LUNGE_DROP = 0.2

type Sounds = { Shot: Sound, Click: Sound }
type Config = { Gun: GunTypes.GunStats, Sounds: Sounds }

const ammo = Vide.source(0)
const reserve = Vide.source(0)
const spread = Vide.source(0)
const isAimingShown = Vide.source(false)

local Module = {
	-- Sources for the HUD.
	Ammo = ammo,
	Reserve = reserve,
	Spread = spread,
	IsAiming = isAimingShown,
}

local config: Config? = nil
local getBob: ((deltaTime: number) -> Vector3)? = nil
local getLunge: (() -> (number, number))? = nil
local getHandPose: (() -> (number, GunTypes.ArmPose?))? = nil
local leftHand: BasePart? = nil
local shotSound: Sound
local clickSound: Sound
local effects: Folder

local isFiring = false
local isAiming = false
local jolt = 0
local lastShotAt = -math.huge
local reloadStart: number? = nil
local readyAt = 0
local reloadCurrent: (() -> ())? = nil
local holes: { BasePart } = {}
local holeCount = 0

function Module:Configure(newConfig: Config)
	config = newConfig
	shotSound = newConfig.Sounds.Shot
	clickSound = newConfig.Sounds.Click
	shotSound.Parent = SoundService
	clickSound.Parent = SoundService
end

--[[
	Gives the arms their walking movement. The function runs once a frame.
]]
function Module:SetBob(newGetBob: (deltaTime: number) -> Vector3)
	getBob = newGetBob
end

--[[
	Lets a burst of movement widen and roll the view. The function runs once a
	frame and returns the strength, 0 to 1, and the way to the right, -1 to 1.
]]
function Module:SetLunge(newGetLunge: () -> (number, number))
	getLunge = newGetLunge
end

--[[
	Lets something else take the left hand off the gun. The function runs once a
	frame. It returns how far the hand has left the gun, from 0 to 1, and how the
	arm is posed.
]]
function Module:SetLeftHandPose(newGetHandPose: () -> (number, GunTypes.ArmPose?))
	getHandPose = newGetHandPose
end

-- The arms and hands are built this much smaller than they look.
Module.ArmScale = SCALE

function Module:GetLeftHand(): BasePart?
	return leftHand
end

--[[
	Returns where the left hand seems to be. The arms are small and close to the
	eye, so this is the same place on screen at full size.
]]
function Module:GetLeftHandPosition(): Vector3?
	if not leftHand then
		return nil
	end
	const eye = workspace.CurrentCamera.CFrame.Position
	return eye + (leftHand.Position - eye) / SCALE
end

function Module:IsReloading(): boolean
	return reloadStart ~= nil
end

-- Tilts the view for a moment, as when the player is hurt.
function Module:Jolt()
	jolt = 1
end

function Module:SetFiring(newIsFiring: boolean)
	isFiring = newIsFiring
end

--[[
	Turns aiming on or off, for a button that is tapped instead of held.
]]
function Module:ToggleAim()
	isAiming = not isAiming
end

function Module:Reload()
	if reloadCurrent then
		reloadCurrent()
	end
end

function Module:GetLastShotTime(): number
	return lastShotAt
end

local function showTrail(from: Vector3, to: Vector3)
	const length = (to - from).Magnitude
	const trail = Instance.new("Part")
	trail.Size = Vector3.new(0.05, 0.05, length)
	trail.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -length / 2)
	trail.Anchored = true
	trail.Material = Enum.Material.Neon
	trail.Color = Color3.fromRGB(255, 214, 150)
	trail.Transparency = 0.5
	trail.CanCollide = false
	trail.CanQuery = false
	trail.CanTouch = false
	trail.CastShadow = false
	trail.Parent = effects
	Debris:AddItem(trail, 0.05)
end

local function showHole(result: RaycastResult)
	holeCount += 1
	const lift = 0.05 + (holeCount % 8) * 0.005
	const hole = Instance.new("Part")
	hole.Shape = Enum.PartType.Cylinder
	hole.Size = Vector3.new(0.01, 0.18, 0.18)
	hole.CFrame = CFrame.lookAlong(result.Position + result.Normal * lift, result.Normal)
		* CFrame.Angles(0, math.pi / 2, 0)
	hole.Anchored = true
	hole.Material = Enum.Material.Slate
	hole.Color = Color3.fromRGB(12, 12, 12)
	hole.CanCollide = false
	hole.CanQuery = false
	hole.CanTouch = false
	hole.CastShadow = false
	hole.Parent = effects
	table.insert(holes, hole)
	Debris:AddItem(hole, 10)
	if #holes > MAX_HOLES then
		const oldest = table.remove(holes, 1)
		if oldest then
			oldest:Destroy()
		end
	end
end

-- The arms copy the player's look, so give it a moment to load.
local function waitForAppearanceAsync(player: Player)
	const giveUpAt = os.clock() + APPEARANCE_WAIT
	while not player:HasAppearanceLoaded() and os.clock() < giveUpAt do
		task.wait()
	end
end

local function mixPoses(
	from: GunTypes.ArmPose,
	to: GunTypes.ArmPose,
	alpha: number
): GunTypes.ArmPose
	return {
		Shoulder = from.Shoulder:Lerp(to.Shoulder, alpha),
		Hand = from.Hand:Lerp(to.Hand, alpha),
		Elbow = from.Elbow:Lerp(to.Elbow, alpha),
		Wrist = from.Wrist:Lerp(to.Wrist, alpha),
	}
end

local function start(character: Model, gun: GunTypes.GunStats)
	const humanoid = character:WaitForChild("Humanoid") :: Humanoid
	const colors = character:WaitForChild("Body Colors", 5)
	const skin = if colors and colors:IsA("BodyColors")
		then colors.RightArmColor3
		else Color3.fromRGB(204, 160, 130)
	waitForAppearanceAsync(Players.LocalPlayer)
	if humanoid.Health <= 0 or not character.Parent then
		return
	end
	const view = newGunModel(character, skin, SCALE)
	view.Model.Parent = workspace.CurrentCamera
	leftHand = view.LeftHand
	const flash = MuzzleFlash.newMuzzleFlash(view.Muzzle, gun.Interval)
	const recoil: Recoil.Recoil = { Position = Vector2.zero, Velocity = Vector2.zero }

	local lastLook = workspace.CurrentCamera.CFrame
	local sway = Vector2.zero
	local kick = 0
	local aimAlpha = 0
	local lastFrame = 0

	const rayParams = RaycastParams.new()
	rayParams.ExcludeInstances = { character, effects, view.Model }
	rayParams.IgnoreWater = true

	local function reload()
		if reloadStart or ammo() >= gun.Magazine or reserve() <= 0 then
			return
		end
		const startsAt = math.max(os.clock(), readyAt)
		reloadStart = startsAt
		readyAt = startsAt + gun.ReloadLength
		lastFrame = 0
		GunNetwork.Reload:FireServer()
	end

	reloadCurrent = reload

	local function fire(now: number)
		if ammo() <= 0 then
			readyAt = now + 0.3
			clickSound:Play()
			reload()
			return
		end
		readyAt = math.max(now, readyAt) + gun.Interval
		-- The screen counts down at once. The server's number replaces it.
		ammo(ammo() - 1)

		const camera = workspace.CurrentCamera
		const origin = camera.CFrame.Position
		const aim = camera.CFrame.LookVector
		const result = workspace:Raycast(origin, aim * gun.Range, rayParams)
		const target = if result then result.Position else origin + aim * gun.Range
		const hitModel = if result then result.Instance:FindFirstAncestorOfClass("Model") else nil
		const hitHumanoid = if hitModel then hitModel:FindFirstChildOfClass("Humanoid") else nil
		const isPerson = hitHumanoid ~= nil and hitHumanoid.Health > 0
		if result and not hitHumanoid then
			showHole(result)
		end
		-- The small gun sits close to the eye. Starting the trail at its full-size
		-- distance keeps the same place on screen without filling the view.
		showTrail(origin + (view.Muzzle.WorldPosition - origin) / SCALE, target)
		MuzzleFlash.playMuzzleFlash(flash)
		lastShotAt = now
		shotSound:Play()
		GunNetwork.Shoot:FireServer(
			origin,
			aim,
			if result and isPerson then result.Instance else nil
		)

		const strength = (if isAiming then 0.6 else 1)
			* (if GuiService.ReducedMotionEnabled then 0.5 else 1)
		Recoil.addRecoil(
			recoil,
			Vector2.new(gun.RecoilUp, (math.random() * 2 - 1) * gun.RecoilSide) * strength
		)
		kick = 1
	end

	RunService:BindToRenderStep(
		"ViewModel",
		Enum.RenderPriority.Camera.Value + 1,
		function(deltaTime: number)
			const camera = workspace.CurrentCamera
			const now = os.clock()
			Recoil.applyRecoil(recoil, camera, deltaTime)
			jolt *= math.exp(-10 * deltaTime)
			local lunge, lungeSide = 0, 0
			if not GuiService.ReducedMotionEnabled then
				if getLunge then
					lunge, lungeSide = getLunge()
				end
				const roll = math.rad(3) * jolt - LUNGE_ROLL * lunge * lungeSide
				camera.CFrame *= CFrame.Angles(0, 0, roll)
			end
			if isFiring and not reloadStart and now >= readyAt and humanoid.Health > 0 then
				fire(now)
			end

			const look = camera.CFrame
			const pitch, yaw = lastLook:ToObjectSpace(look):ToOrientation()
			lastLook = look
			sway -= Vector2.new(pitch, yaw) * SWAY_AMOUNT
			sway *= math.exp(-SWAY_CATCH_UP * deltaTime)
			sway = sway:Max(-Vector2.one * SWAY_LIMIT):Min(Vector2.one * SWAY_LIMIT)

			aimAlpha += ((if isAiming and not reloadStart then 1 else 0) - aimAlpha) * (1 - math.exp(
				-21 * deltaTime
			))
			camera.FieldOfView = 70 - 15 * aimAlpha + LUNGE_WIDEN * lunge
			const calm = 1 - aimAlpha * 2 / 3

			local bob = Vector3.zero
			if getBob then
				bob = getBob(deltaTime) * calm
			end

			local gunMove, magazine, hand = reloadPose(0)
			const startedAt = reloadStart
			if startedAt then
				const alpha = math.clamp((now - startedAt) / gun.ReloadLength, 0, 1)
				gunMove, magazine, hand = reloadPose(alpha)
				const frame = alpha * 94
				if not GuiService.ReducedMotionEnabled then
					if lastFrame < 13 and frame >= 13 then
						Recoil.addRecoil(recoil, Vector2.new(-0.4, 0))
					elseif lastFrame < 60 and frame >= 60 then
						Recoil.addRecoil(recoil, Vector2.new(0.6, 0))
					end
				end
				lastFrame = frame
				if alpha >= 1 then
					reloadStart = nil
				end
			end

			kick *= math.exp(-20 * deltaTime)
			const kicked = CFrame.new(0, 0, 0.15 * kick)
				* CFrame.Angles(math.rad(4) * kick * calm, 0, 0)
			const gunPose = REST:Lerp(AIM, aimAlpha) * kicked * gunMove
			local left: GunTypes.ArmPose = {
				Shoulder = LEFT_SHOULDER,
				Hand = gunPose * hand,
				Elbow = LEFT_ELBOW,
				Wrist = CFrame.identity,
			}
			if getHandPose then
				const raise, raised = getHandPose()
				if raised then
					left = mixPoses(left, raised, raise)
				end
			end
			view.Pose(gunPose, magazine, left)
			const base = OFFSET * CFrame.new(bob - Vector3.yAxis * LUNGE_DROP * lunge)
			view.Model:PivotTo(
				look
					* CFrame.Angles(sway.X * calm, sway.Y * calm, 0)
					* (base.Rotation + base.Position * SCALE)
			)
			spread(math.round(kick * 6))
			isAimingShown(aimAlpha > 0.5)
		end
	)

	const connections = {
		UserInputService.InputBegan:Connect(function(input: InputObject, isHandled: boolean)
			if isHandled then
				return
			end
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.KeyCode == Enum.KeyCode.ButtonR2
			then
				isFiring = true
			elseif
				input.UserInputType == Enum.UserInputType.MouseButton2
				or input.KeyCode == Enum.KeyCode.ButtonL2
			then
				isAiming = true
			elseif input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonX then
				reload()
			end
		end),
		UserInputService.InputEnded:Connect(function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.KeyCode == Enum.KeyCode.ButtonR2
			then
				isFiring = false
			elseif
				input.UserInputType == Enum.UserInputType.MouseButton2
				or input.KeyCode == Enum.KeyCode.ButtonL2
			then
				isAiming = false
			end
		end),
	}
	humanoid.Died:Once(function()
		RunService:UnbindFromRenderStep("ViewModel")
		for _, connection in connections do
			connection:Disconnect()
		end
		view.Model:Destroy()
		if leftHand == view.LeftHand then
			leftHand = nil
		end
		if reloadCurrent == reload then
			reloadCurrent = nil
		end
		isFiring = false
		isAiming = false
		reloadStart = nil
	end)
end

function Module:Start()
	effects = Instance.new("Folder")
	effects.Name = "GunEffects"
	effects.Parent = workspace

	GunNetwork.Ammo.OnClientEvent:Connect(
		function(newAmmo: number, newReserve: number, isRefused: boolean)
			ammo(newAmmo)
			reserve(newReserve)
			if isRefused then
				reloadStart = nil
				readyAt = os.clock()
			end
		end
	)
	GunNetwork.HitConfirmed.OnClientEvent:Connect(function()
		clickSound:Play()
	end)

	local function onCharacterAdded(character: Model)
		if config then
			start(character, config.Gun)
		end
	end
	const player = Players.LocalPlayer
	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
end

return Module
