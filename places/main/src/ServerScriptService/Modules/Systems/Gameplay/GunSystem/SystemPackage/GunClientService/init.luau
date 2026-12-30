--!strict

const ContentProvider = game:GetService("ContentProvider")
const Debris = game:GetService("Debris")
const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const SoundService = game:GetService("SoundService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/Vide")

const GunNetwork = require("./GunNetwork")
const GunTypes = require("./GunTypes")
const Bullets = require("@self/_Bullets")
const MuzzleFlash = require("@self/_MuzzleFlash")
const Recoil = require("@self/_Recoil")
const getWeaponPose = require("@self/_WeaponPose")
const newGunModel = require("@self/_GunModel")
const startGrenades = require("@self/_Grenades")
const OtherGuns = require("@self/_OtherGuns")

const SCALE = 0.2
const SWAY_AMOUNT = 0.15
const SWAY_LIMIT = math.rad(5)
const SWAY_CATCH_UP = 12
const OFFSET = CFrame.new(0, -1.2, -1.5)
const REST = CFrame.new(0.62, 0.62, -0.35)
-- How far below the eye the view's middle is.
const EYE = 1.2
const AIM_AWAY = -0.3
-- A swing lands this long after the press.
const SWING_HIT = 0.2
const SWING_WIDTH = 1.2
-- Attacking again this soon swings back the other way.
const COMBO_TIME = 0.85
-- How long the wrench stops when it lands.
const BODY_STOP = 0.06
const WALL_STOP = 0.04
const SPRAY_WIDTH = 1
const DROP_TIME = 0.16
const DRAW_TIME = 0.26
-- The left arm while its hand is on the gun.
const LEFT_SHOULDER = Vector3.new(-0.6, -1.6, 0.6)
const LEFT_ELBOW = Vector3.new(-1, -0.6, 0.2)
const APPEARANCE_WAIT = 2
const MAX_HOLES = 30
-- How long bullet marks and stuck bolts stay.
const MARK_TIME = 10
-- What a full lunge does to the view.
const LUNGE_WIDEN = 6
const LUNGE_ROLL = math.rad(2)
const LUNGE_DROP = 0.2

type Sounds = { Blast: Sound, Click: Sound, Strike: Sound }
type Config = { Guns: { GunTypes.GunStats }, First: number, Sounds: Sounds }
type Count = { Ammo: number, Reserve: number }

const ammo = Vide.source(0)
const reserve = Vide.source(0)
const spread = Vide.source(0)
const isAimingShown = Vide.source(false)
const weaponName = Vide.source("")
const usesAmmo = Vide.source(true)

local Module = {
	-- Sources for the HUD.
	Ammo = ammo,
	Reserve = reserve,
	Spread = spread,
	IsAiming = isAimingShown,
	WeaponName = weaponName,
	UsesAmmo = usesAmmo,
}

local config: Config? = nil
local getBob: ((deltaTime: number) -> Vector3)? = nil
local getLunge: (() -> (number, number))? = nil
local getHandPose: (() -> (number, GunTypes.ArmPose?))? = nil
local leftHand: BasePart? = nil
const blockers: { () -> boolean } = {}
const shotSounds: { [GunTypes.GunStats]: Sound } = {}
local spraySound: Sound? = nil
local clickSound: Sound
local strikeSound: Sound
local effects: Folder

local isFiring = false
local isAiming = false
local jolt = 0
local lastShotAt = -math.huge
local reloadStart: number? = nil
local readyAt = 0
local reloadCurrent: (() -> ())? = nil
local equipCurrent: ((index: number) -> ())? = nil
local current = 1
const counts: { [number]: Count } = {}
local holes: { BasePart } = {}
local holeCount = 0

function Module:Configure(newConfig: Config)
	config = newConfig
	current = newConfig.First
	const first = newConfig.Guns[current]
	weaponName(first.Name)
	usesAmmo(first.Attack ~= "Swing")
	clickSound = newConfig.Sounds.Click
	strikeSound = newConfig.Sounds.Strike
	-- Kept in the place so each one is loaded before it is first played.
	clickSound.Parent = SoundService
	strikeSound.Parent = SoundService
	newConfig.Sounds.Blast.Parent = SoundService
	for _, gun in newConfig.Guns do
		const sound = Instance.new("Sound")
		sound.Name = gun.Name
		sound.SoundId = gun.SoundId
		sound.Volume = gun.Volume
		sound.Looped = gun.Attack == "Spray"
		sound.SoundGroup = clickSound.SoundGroup
		sound.Parent = SoundService
		shotSounds[gun] = sound
	end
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

-- Attacking is refused while any registered function returns true.
function Module:AddBlocker(isBlocked: () -> boolean)
	table.insert(blockers, isBlocked)
end

--[[
	Lets go of another player's left arm for some seconds, so something else can
	move it.
]]
function Module:ReleaseLeftArm(character: Model, seconds: number)
	OtherGuns.releaseLeftArm(character, seconds)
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

-- Takes out the weapon with this number, counted from 1.
function Module:Equip(index: number)
	if equipCurrent then
		equipCurrent(index)
	end
end

-- Takes out the next weapon, or the one before with -1.
function Module:Cycle(step: number)
	if config then
		self:Equip((current - 1 + step) % #config.Guns + 1)
	end
end

function Module:GetLastShotTime(): number
	return lastShotAt
end

local function isBlocked(): boolean
	for _, check in blockers do
		if check() then
			return true
		end
	end
	return false
end

local function stopSpraySound()
	if spraySound then
		spraySound:Stop()
		spraySound = nil
	end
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
	Debris:AddItem(hole, MARK_TIME)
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

local function start(character: Model, guns: { GunTypes.GunStats }, first: number)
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
	current = first
	local gun = guns[first]
	local weapon = view.SetWeapon(gun)
	local flash = if weapon.Muzzle
		then MuzzleFlash.newMuzzleFlash(weapon.Muzzle, gun.Interval)
		else nil
	weaponName(gun.Name)
	usesAmmo(gun.Attack ~= "Swing")
	-- The weapon on its way out, and when the swap began.
	local nextIndex: number? = nil
	local swapStart = -math.huge
	local shots = 0
	local shotAt = -math.huge
	local swingNumber, swingGap = 0, 0
	local stopUntil = 0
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
		if reloadStart or nextIndex or ammo() >= gun.Magazine or reserve() <= 0 then
			return
		end
		const startsAt = math.max(os.clock(), readyAt)
		reloadStart = startsAt
		readyAt = startsAt + gun.ReloadLength
		lastFrame = 0
		GunNetwork.Reload:FireServer()
	end

	reloadCurrent = reload

	local function equip(index: number)
		if not guns[index] or index == (nextIndex or current) then
			return
		end
		if not nextIndex then
			swapStart = os.clock()
		end
		nextIndex = index
		reloadStart = nil
	end
	equipCurrent = equip

	-- Swaps the model while the arms are out of view.
	local function swap(index: number)
		nextIndex = nil
		current = index
		gun = guns[index]
		weapon = view.SetWeapon(gun)
		flash = if weapon.Muzzle
			then MuzzleFlash.newMuzzleFlash(weapon.Muzzle, gun.Interval)
			else nil
		shots = 0
		shotAt = -math.huge
		swingNumber = 0
		readyAt = os.clock() + DRAW_TIME
		GunNetwork.Equip:FireServer(index)
		weaponName(gun.Name)
		usesAmmo(gun.Attack ~= "Swing")
		-- The touch Aim button is hidden for the wrench, so a player couldn't turn
		-- aiming off and the next gun would come out zoomed in.
		if
			gun.Attack == "Swing"
			and UserInputService.PreferredInput == Enum.PreferredInput.Touch
		then
			isAiming = false
		end
		const count = counts[index]
		if count then
			ammo(count.Ammo)
			reserve(count.Reserve)
		end
	end

	-- Finds who a wide attack reaches. A plain ray is tried first.
	local function castWide(origin: Vector3, aim: Vector3, width: number): RaycastResult?
		return workspace:Raycast(origin, aim * gun.Range, rayParams)
			or workspace:Spherecast(origin, width, aim * gun.Range, rayParams)
	end

	local function getPerson(result: RaycastResult?): Humanoid?
		const model = if result then result.Instance:FindFirstAncestorOfClass("Model") else nil
		const person = if model then model:FindFirstChildOfClass("Humanoid") else nil
		return if person and person.Health > 0 then person else nil
	end

	-- True for the dead too, so no bullet marks hang in the air over them.
	local function isBody(part: Instance): boolean
		const model = part:FindFirstAncestorOfClass("Model")
		return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
	end

	local function swing(swingGun: GunTypes.GunStats)
		if gun ~= swingGun or humanoid.Health <= 0 then
			return
		end
		const look = workspace.CurrentCamera.CFrame
		const result = castWide(look.Position, look.LookVector, SWING_WIDTH)
		const person = getPerson(result)
		const hits = if result and person then { result.Instance } else {}
		if result then
			strikeSound:Play()
			stopUntil = os.clock() + (if person then BODY_STOP else WALL_STOP)
			const strength = if GuiService.ReducedMotionEnabled then 0 else 1
			const side = if swingNumber == 2 then -0.7 else 0.7
			Recoil.addRecoil(recoil, Vector2.new(-0.9, side) * strength)
		end
		GunNetwork.Shoot:FireServer(look.Position, look.LookVector, hits)
	end

	local function fire(now: number)
		if gun.Attack ~= "Swing" and ammo() <= 0 then
			readyAt = now + 0.3
			clickSound:Play()
			reload()
			return
		end
		readyAt = math.max(now, readyAt) + gun.Interval
		shots += 1
		if gun.Attack == "Swing" then
			swingGap = now - shotAt
			swingNumber = if swingNumber == 1 and swingGap < COMBO_TIME then 2 else 1
		end
		shotAt = now
		lastShotAt = now
		if not gun.IsAutomatic then
			isFiring = false
		end
		if gun.Attack ~= "Spray" then
			const sound = shotSounds[gun]
			sound.PlaybackSpeed = 0.97 + math.random() * 0.06
			sound:Play()
		end
		if gun.Attack == "Swing" then
			task.delay(SWING_HIT, swing, gun)
			return
		end
		-- The screen counts down at once. The server's number replaces it.
		ammo(ammo() - 1)

		const camera = workspace.CurrentCamera
		const origin = camera.CFrame.Position
		const aim = camera.CFrame.LookVector
		const hits: { BasePart } = {}
		if gun.Attack == "Spray" then
			const result = castWide(origin, aim, SPRAY_WIDTH)
			if result and getPerson(result) then
				table.insert(hits, result.Instance)
			end
		elseif gun.Attack == "Bullet" then
			-- The small gun sits close to the eye. Starting the bullet at its full-size
			-- distance keeps the same place on screen without filling the view.
			const muzzle = weapon.Muzzle
			const from = if muzzle then origin + (muzzle.WorldPosition - origin) / SCALE else origin
			for _ = 1, gun.Pellets do
				const stray = math.rad(gun.Spread) * math.sqrt(math.random())
				const turn = math.random() * 2 * math.pi
				const pelletAim = (camera.CFrame * CFrame.Angles(
					math.sin(turn) * stray,
					math.cos(turn) * stray,
					0
				)).LookVector
				const result = workspace:Raycast(origin, pelletAim * gun.Range, rayParams)
				if result and getPerson(result) then
					table.insert(hits, result.Instance)
				end
				const to = if result then result.Position else origin + pelletAim * gun.Range
				const wall = if result and not isBody(result.Instance) then result else nil
				const dart = gun.Model:FindFirstChild("Dart")
				if dart and dart:IsA("BasePart") then
					Bullets.fireBolt(
						dart,
						from,
						to,
						pelletAim,
						effects,
						if wall then MARK_TIME else 0
					)
				else
					Bullets.fireBullet(from, to, pelletAim, effects, function()
						if wall then
							showHole(wall)
						end
					end)
				end
			end
		end
		if flash and gun.Attack ~= "Spray" then
			MuzzleFlash.playMuzzleFlash(flash)
		end
		GunNetwork.Shoot:FireServer(origin, aim, hits)

		const strength = (if isAiming then 0.6 else 1)
			* (if GuiService.ReducedMotionEnabled then 0.5 else 1)
		Recoil.addRecoil(
			recoil,
			Vector2.new(gun.RecoilUp, (math.random() * 2 - 1) * gun.RecoilSide) * strength
		)
		kick = if gun.Attack == "Spray" then 0.15 else math.min(1 + gun.RecoilUp * 0.2, 2)
		-- A bow holds one bolt, so the next one goes on right away.
		if gun.Handling == "Bow" then
			reload()
		end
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
			if nextIndex and now >= swapStart + DROP_TIME then
				swap(nextIndex)
			end
			if now < stopUntil then
				-- The swing waits while it is touching something.
				shotAt += deltaTime
			end
			const canFire = not reloadStart
				and not nextIndex
				and humanoid.Health > 0
				and not isBlocked()
			if isFiring and canFire and now >= readyAt then
				fire(now)
			end
			const isSpraying = gun.Attack == "Spray" and isFiring and canFire and ammo() > 0
			const spray = weapon.Spray
			if spray then
				spray.Enabled = isSpraying
			end
			if isSpraying and not spraySound then
				const sound = shotSounds[gun]
				sound:Play()
				spraySound = sound
			elseif not isSpraying then
				stopSpraySound()
			end

			const look = camera.CFrame
			const pitch, yaw = lastLook:ToObjectSpace(look):ToOrientation()
			lastLook = look
			sway -= Vector2.new(pitch, yaw) * SWAY_AMOUNT
			sway *= math.exp(-SWAY_CATCH_UP * deltaTime)
			sway = sway:Max(-Vector2.one * SWAY_LIMIT):Min(Vector2.one * SWAY_LIMIT)

			aimAlpha += ((if isAiming and canFire and gun.Attack ~= "Swing" then 1 else 0) - aimAlpha) * (1 - math.exp(
				-21 * deltaTime
			))
			camera.FieldOfView = 70 - 15 * aimAlpha + LUNGE_WIDEN * lunge
			const calm = 1 - aimAlpha * 2 / 3

			local bob = Vector3.zero
			if getBob then
				bob = getBob(deltaTime) * calm
			end

			local reloadAlpha: number? = nil
			const startedAt = reloadStart
			if startedAt then
				reloadAlpha = math.clamp((now - startedAt) / gun.ReloadLength, 0, 1)
				const alpha = reloadAlpha :: number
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
			const pose = getWeaponPose(gun.Handling, weapon.Points, {
				Reload = reloadAlpha,
				SinceShot = now - shotAt,
				Shots = shots,
				Swing = swingNumber,
				Gap = swingGap,
				Ammo = ammo(),
				IsFiring = isFiring and canFire,
				Time = now,
			})
			-- Down and out of view for a swap, then back up.
			local lowered = 1 - math.clamp((now - swapStart - DROP_TIME) / DRAW_TIME, 0, 1)
			if nextIndex then
				lowered = math.clamp((now - swapStart) / DROP_TIME, 0, 1)
			end
			lowered *= lowered
			const aimed = CFrame.new(
				-gun.Sight.X - weapon.Offset.X,
				EYE - gun.Sight.Y - weapon.Offset.Y,
				AIM_AWAY
			)
			const gunPose = CFrame.new(0, -1.3 * lowered, 0)
				* CFrame.Angles(math.rad(-35) * lowered, 0, 0)
				* REST:Lerp(aimed, aimAlpha)
				* kicked
				* pose.Gun
			local left: GunTypes.ArmPose = {
				Shoulder = LEFT_SHOULDER,
				-- A swing moves the weapon and not the hand that waits.
				Hand = if weapon.Points.LeftHand or reloadAlpha
					then gunPose * pose.Hand
					else REST * pose.Hand,
				Elbow = LEFT_ELBOW,
				Wrist = CFrame.identity,
			}
			if getHandPose then
				const raise, raised = getHandPose()
				if raised then
					left = mixPoses(left, raised, raise)
				end
			end
			if not GuiService.ReducedMotionEnabled then
				camera.CFrame *= CFrame.Angles(0, 0, math.rad(pose.Roll))
			end
			view.Pose(gunPose, pose, left)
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
			elseif input.KeyCode == Enum.KeyCode.ButtonR1 then
				Module:Cycle(1)
			elseif input.UserInputType == Enum.UserInputType.Keyboard then
				equip(input.KeyCode.Value - Enum.KeyCode.One.Value + 1)
			end
		end),
		UserInputService.InputChanged:Connect(function(input: InputObject, isHandled: boolean)
			if input.UserInputType == Enum.UserInputType.MouseWheel and not isHandled then
				Module:Cycle(if input.Position.Z > 0 then -1 else 1)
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
		stopSpraySound()
		for _, connection in connections do
			connection:Disconnect()
		end
		view.Model:Destroy()
		if leftHand == view.LeftHand then
			leftHand = nil
		end
		if reloadCurrent == reload then
			reloadCurrent = nil
			equipCurrent = nil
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
		function(index: number, newAmmo: number, newReserve: number, isRefused: boolean)
			counts[index] = { Ammo = newAmmo, Reserve = newReserve }
			if index ~= current then
				return
			end
			ammo(newAmmo)
			reserve(newReserve)
			if isRefused then
				reloadStart = nil
				readyAt = os.clock()
			end
		end
	)
	if config then
		startGrenades(effects, config.Sounds.Blast)
		OtherGuns.start({
			Guns = config.Guns,
			Effects = effects,
			StrikeSound = strikeSound,
			ShowHole = showHole,
			MarkTime = MARK_TIME,
		})
		-- Otherwise a weapon is gray for a moment the first time it comes out.
		const models: { Instance } = {}
		for _, gun in config.Guns do
			table.insert(models, gun.Model)
		end
		task.spawn(function()
			ContentProvider:PreloadAsync(models)
		end)
	end
	GunNetwork.HitConfirmed.OnClientEvent:Connect(function()
		clickSound:Play()
	end)

	local function onCharacterAdded(character: Model)
		if config then
			start(character, config.Guns, config.First)
		end
	end
	const player = Players.LocalPlayer
	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
end

return Module
