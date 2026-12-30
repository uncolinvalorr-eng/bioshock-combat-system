--!strict
-- The weapons in other players' hands: how their arms hold them, and what a shot
-- looks and sounds like from outside. Nothing here decides a hit.

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Bullets = require("./_Bullets")
const GunNetwork = require("../GunNetwork")
const GunTypes = require("../GunTypes")
const MuzzleEffects = require("./_MuzzleEffects")
const MuzzleFlash = require("./_MuzzleFlash")
const getWeaponPose = require("./_WeaponPose")

type Side = "Left" | "Right"
type Config = {
	Guns: { GunTypes.GunStats },
	Effects: Folder,
	StrikeSound: Sound,
	ShowHole: (wall: RaycastResult) -> (),
	MarkTime: number,
}
type Moving = { Part: BasePart, Weld: Weld, Rest: CFrame }
type HeldGun = {
	Index: number,
	Stats: GunTypes.GunStats,
	Model: Model,
	Weld: Weld,
	Muzzle: Attachment?,
	Flash: MuzzleFlash.MuzzleFlash?,
	Spray: ParticleEmitter?,
	Sound: Sound,
	Strike: Sound?,
	LeftGrip: Vector3?,
	RightGrip: Vector3,
	Moving: { [string]: Moving },
	-- In the space of the right hand, for the reload poses.
	Points: getWeaponPose.Points,
	IsReloading: boolean,
}
type Holder = {
	Gun: HeldGun?,
	Pitch: number,
	ShotPitch: number,
	ShotAt: number,
	SprayUntil: number,
	LeftFreeUntil: number,
	LeftWeight: number,
}
type Joint = { Motor: any, C0: CFrame, C1: CFrame }

const FLASH_SCALE = 3
-- How far each kind of attack carries.
const HEARD = { Bullet = 220, Grenade = 220, Spray = 80, Swing = 50 }
const STRIKE_HEARD = 80
-- How far a weapon is lifted out of the hand, as a share of the hand's thickness.
-- Blocky hands are a stud thick and would hide it.
const LIFT = 0.4
-- Where the right hand is from the middle of the shoulders, for an arm 1.5 long.
const ONE_HANDED = Vector3.new(0.4, -0.3, -1.15)
const ARM_LENGTH = 1.5
-- A weapon for both hands is in front of the chest, as far out as the left hand
-- can still reach it.
const TWO_HANDED_DROP = -0.1
const NEAREST = 0.6
-- The left hand never holds a long barrel further out than this.
const LONGEST_HOLD = 0.9
const ELBOWS = { Left = Vector3.new(-0.6, -1, 0.3), Right = Vector3.new(0.6, -1, 0.3) }
const STRETCH = 0.98
-- A hand's fingers point down, so a held thing is turned to point along them.
const GRIP_TURN = CFrame.Angles(-math.pi / 2, 0, 0)
-- Clients aren't told where others look, so a shot's aim is held this long.
const AIM_HOLD = 1.5
const PITCH_SPEED = 14
const KICK = 0.15
const KICK_TURN = math.rad(6)
-- The wrench comes down from behind the shoulder, then settles.
const SWING_DOWN = 0.09
const SWING_BACK = 0.45
const SWING_FROM = math.rad(75)
const SWING_TO = math.rad(-40)
const LEFT_RETURN = 0.15

const holders: { [Player]: Holder? } = {}
local config: Config

local function isAlive(character: Model?): boolean
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function newSound(id: string, volume: number, heard: number, parent: Instance): Sound
	const sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = volume
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 12
	sound.RollOffMaxDistance = heard
	sound.SoundGroup = config.StrikeSound.SoundGroup
	sound.Parent = parent
	return sound
end

local function newHeldGun(index: number): HeldGun
	const stats = config.Guns[index]
	const model = stats.Model:Clone()
	model.Name = "HeldGun"
	const body = model:FindFirstChild("Body") :: BasePart
	const origin = body:GetPivot()
	const moving: { [string]: Moving } = {}
	for _, part in model:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end
		part.Anchored = false
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Massless = true
		if part ~= body then
			const weld = Instance.new("Weld")
			weld.Part0 = body
			weld.Part1 = part
			const rest = body.PivotOffset * origin:ToObjectSpace(part:GetPivot())
			weld.C0 = rest
			weld.C1 = part.PivotOffset
			weld.Parent = part
			moving[part.Name] = { Part = part, Weld = weld, Rest = rest }
		end
	end

	local function getGrip(name: string): Vector3?
		const point = body:FindFirstChild(name)
		return if point and point:IsA("Attachment")
			then origin:PointToObjectSpace(body.CFrame * point.Position)
			else nil
	end
	const rightGrip = getGrip("RightHand") or Vector3.zero

	const grip = Instance.new("Weld")
	grip.Name = "Grip"
	grip.Part1 = body
	grip.C1 = body.PivotOffset * CFrame.new(rightGrip)
	grip.Parent = body

	const found = body:FindFirstChild("Muzzle")
	const muzzle = if found and found:IsA("Attachment") then found else nil
	local flash: MuzzleFlash.MuzzleFlash? = nil
	local spray: ParticleEmitter? = nil
	if muzzle and stats.Attack == "Spray" then
		spray = MuzzleEffects.newSpray(muzzle, stats.Range)
	elseif muzzle then
		MuzzleEffects.newFlash(muzzle, FLASH_SCALE)
		-- A room full of guns would strobe, and the lights are costly on a phone.
		const light = muzzle:FindFirstChildWhichIsA("PointLight")
		if light then
			light:Destroy()
		end
		flash = MuzzleFlash.newMuzzleFlash(muzzle, stats.Interval)
	end

	local leftGrip = getGrip("LeftHand")
	if leftGrip then
		const forward = math.max(leftGrip.Z, rightGrip.Z - LONGEST_HOLD)
		leftGrip = Vector3.new(leftGrip.X, leftGrip.Y, forward)
	end
	const pivots: { [string]: Vector3 } = {}
	for name, item in moving do
		pivots[name] = (body.PivotOffset:Inverse() * item.Rest).Position - rightGrip
	end
	const sound = newSound(stats.SoundId, stats.Volume, HEARD[stats.Attack], body)
	sound.Looped = stats.Attack == "Spray"
	const strike = config.StrikeSound
	return {
		Index = index,
		Stats = stats,
		Model = model,
		Weld = grip,
		Muzzle = muzzle,
		Flash = flash,
		Spray = spray,
		Sound = sound,
		Strike = if stats.Attack == "Swing"
			then newSound(strike.SoundId, strike.Volume, STRIKE_HEARD, body)
			else nil,
		LeftGrip = leftGrip,
		RightGrip = rightGrip,
		Moving = moving,
		Points = {
			RightHand = Vector3.zero,
			LeftHand = if leftGrip then leftGrip - rightGrip else nil,
			Pivots = pivots,
		},
		IsReloading = false,
	}
end

local function dropGun(holder: Holder)
	if holder.Gun then
		holder.Gun.Model:Destroy()
		holder.Gun = nil
	end
end

local function getPart(character: Model, name: string): BasePart?
	const part = character:FindFirstChild(name)
	return if part and part:IsA("BasePart") then part else nil
end

-- Avatars come with either kind of joint. Luau rejects writing a property on a
-- union of classes, so the joint itself is untyped.
local function getJoint(part: BasePart, name: string): Joint?
	const joint = part:FindFirstChild(name)
	if joint and joint:IsA("Motor6D") then
		return { Motor = joint, C0 = joint.C0, C1 = joint.C1 }
	elseif joint and joint:IsA("AnimationConstraint") then
		const first, second = joint.Attachment0, joint.Attachment1
		if first and second then
			return { Motor = joint, C0 = first.CFrame, C1 = second.CFrame }
		end
	end
	return nil
end

-- Turns a limb so its length runs from `top` to `bottom` and its back faces
-- `back`, the way the elbow points.
local function turnLimb(top: Vector3, bottom: Vector3, back: Vector3): CFrame
	const up = (top - bottom).Unit
	const behind = (back - up * back:Dot(up)).Unit
	return CFrame.fromMatrix(Vector3.zero, up:Cross(behind), up, behind)
end

-- How a limb is turned before anything moves it. The shoulder is on the inner side
-- of the arm, so the line between its joints isn't the limb's own middle.
local function getRest(top: Joint, bottom: Joint): CFrame
	return turnLimb(top.C1.Position, bottom.C0.Position, Vector3.zAxis):Inverse()
end

-- Turns the joint so its part faces `wanted`, and returns where the part ends up.
local function turnJoint(joint: Joint, parent: CFrame, wanted: CFrame, weight: number): CFrame
	const turn = ((parent * joint.C0):Inverse() * wanted * joint.C1).Rotation
	joint.Motor.Transform = joint.Motor.Transform:Lerp(turn, weight)
	return parent * joint.C0 * turn * joint.C1:Inverse()
end

--[[
	Bends an arm so the point `grip` in its hand reaches `wanted`, which also sets
	the way the hand faces.
]]
local function poseArm(
	character: Model,
	side: Side,
	chest: BasePart,
	wanted: CFrame,
	grip: CFrame,
	weight: number
)
	const upper = getPart(character, side .. "UpperArm")
	const lower = getPart(character, side .. "LowerArm")
	const hand = getPart(character, side .. "Hand")
	const shoulder = upper and getJoint(upper, side .. "Shoulder")
	const elbow = lower and getJoint(lower, side .. "Elbow")
	const wrist = hand and getJoint(hand, side .. "Wrist")
	if not shoulder or not elbow or not wrist then
		return
	end
	const handTurn = wanted * grip:Inverse()
	const wristAt = handTurn * wrist.C1.Position
	const from = (chest.CFrame * shoulder.C0).Position
	const upperLength = (shoulder.C1.Position - elbow.C0.Position).Magnitude
	const lowerLength = (elbow.C1.Position - wrist.C0.Position).Magnitude
	const away = wristAt - from
	const direction = away.Unit
	const distance = math.clamp(
		away.Magnitude,
		math.abs(upperLength - lowerLength) + 0.05,
		(upperLength + lowerLength) * STRETCH
	)
	const along = (distance ^ 2 + upperLength ^ 2 - lowerLength ^ 2) / (2 * distance)
	const out = math.sqrt(math.max(0, upperLength ^ 2 - along ^ 2))
	const pole = chest.CFrame:VectorToWorldSpace(ELBOWS[side])
	const back = (pole - direction * pole:Dot(direction)).Unit
	const bend = from + direction * along + back * out

	const upperTurn = turnLimb(from, bend, back) * getRest(shoulder, elbow)
	const upperAt = turnJoint(shoulder, chest.CFrame, upperTurn, weight)
	const lowerTurn = turnLimb(bend, from + direction * distance, back) * getRest(elbow, wrist)
	const lowerAt = turnJoint(elbow, upperAt, lowerTurn, weight)
	turnJoint(wrist, lowerAt, handTurn.Rotation, weight)
end

-- How far the weapon is swung up from level, some seconds after it landed.
local function getSwingTurn(elapsed: number): number
	if elapsed < SWING_DOWN then
		return SWING_FROM + (SWING_TO - SWING_FROM) * elapsed / SWING_DOWN
	end
	return SWING_TO * (1 - math.clamp((elapsed - SWING_DOWN) / SWING_BACK, 0, 1))
end

-- Returns how far a player's reload is, from 0 to 1, or nil when there is none.
local function getReload(player: Player, gun: HeldGun): number?
	const endsAt = player:GetAttribute(GunNetwork.ReloadAttribute)
	const length = gun.Stats.ReloadLength
	if typeof(endsAt) ~= "number" or length <= 0 then
		return nil
	end
	const alpha = 1 - (endsAt - workspace:GetServerTimeNow()) / length
	return if alpha >= 0 and alpha < 1 then alpha else nil
end

-- Moves the magazine and the like, or puts it all back when the reload is over.
local function poseParts(gun: HeldGun, pose: getWeaponPose.WeaponPose?)
	if not pose and not gun.IsReloading then
		return
	end
	gun.IsReloading = pose ~= nil
	for name, item in gun.Moving do
		const move = if pose then pose.Parts[name] else nil
		item.Weld.C0 = item.Rest * (move or CFrame.identity)
		const isHidden = pose ~= nil and pose.Hidden == name
		item.Part.LocalTransparencyModifier = if isHidden then 1 else 0
	end
end

local function poseHolder(
	player: Player,
	character: Model,
	holder: Holder,
	gun: HeldGun,
	deltaTime: number
)
	const root = getPart(character, "HumanoidRootPart")
	const chest = getPart(character, "UpperTorso")
	const hand = getPart(character, "RightHand")
	const rightUpper = getPart(character, "RightUpperArm")
	const shoulder = rightUpper and getJoint(rightUpper, "RightShoulder")
	-- Loading an avatar replaces its parts.
	if gun.Weld.Part0 ~= hand then
		gun.Weld.Part0 = hand
	end
	gun.Model.Parent = if hand then character else nil
	if not root or not chest or not hand or not rightUpper or not shoulder then
		return
	end

	const now = os.clock()
	const sinceShot = now - holder.ShotAt
	const pitch = if sinceShot < AIM_HOLD then holder.ShotPitch else 0
	holder.Pitch += (pitch - holder.Pitch) * (1 - math.exp(-PITCH_SPEED * deltaTime))
	local turn, push = holder.Pitch, 0
	if gun.Stats.Attack == "Swing" then
		turn += getSwingTurn(sinceShot)
	elseif gun.Stats.Attack ~= "Spray" then
		const kick = math.exp(-12 * sinceShot)
		turn += KICK_TURN * kick
		push = KICK * kick
	end

	const shoulderAt = shoulder.C0.Position
	const middle = chest.CFrame * Vector3.new(0, shoulderAt.Y, shoulderAt.Z)
	-- Fits the pose to long and short arms.
	const elbowPart = getPart(character, "RightLowerArm")
	const elbow = elbowPart and getJoint(elbowPart, "RightElbow")
	const wrist = getJoint(hand, "RightWrist")
	const reach = if elbow and wrist
		then (shoulder.C1.Position - elbow.C0.Position).Magnitude + (
			elbow.C1.Position - wrist.C0.Position
		).Magnitude
		else ARM_LENGTH
	local at = ONE_HANDED * (reach / ARM_LENGTH)
	if gun.LeftGrip then
		const across = shoulder.C0.Position.X
		const out = math.sqrt(
			math.max(
				0,
				(reach * STRETCH) ^ 2 - across ^ 2 - (TWO_HANDED_DROP - hand.Size.Z * LIFT) ^ 2
			)
		)
		const hold = gun.RightGrip.Z - gun.LeftGrip.Z
		at = Vector3.new(0, TWO_HANDED_DROP, -math.max(NEAREST, out - hold))
	end
	const reload = getReload(player, gun)
	const pose = if reload
		then getWeaponPose(gun.Stats.Handling, gun.Points, {
			Reload = reload,
			SinceShot = math.huge,
			Shots = 0,
			Swing = 0,
			Gap = 0,
			Ammo = 0,
			IsFiring = false,
			Time = now,
		})
		else nil
	poseParts(gun, pose)
	const held = CFrame.new(middle)
		* root.CFrame.Rotation
		* CFrame.Angles(turn, 0, 0)
		* CFrame.new(at + Vector3.zAxis * push)
		* (if pose then pose.Gun else CFrame.identity)

	const grip = CFrame.new(0, -hand.Size.Y / 4, 0)
		* GRIP_TURN
		* CFrame.new(0, hand.Size.Z * LIFT, 0)
	gun.Weld.C0 = grip
	poseArm(character, "Right", chest, held, grip, 1)

	const leftHand = if pose then pose.Hand else gun.Points.LeftHand
	const isLeftFree = now < holder.LeftFreeUntil or not leftHand
	holder.LeftWeight = if isLeftFree
		then 0
		else math.min(1, holder.LeftWeight + deltaTime / LEFT_RETURN)
	if leftHand and holder.LeftWeight > 0 then
		const wanted = held * CFrame.new(leftHand)
		poseArm(character, "Left", chest, wanted, grip, holder.LeftWeight)
	end
end

local function step(deltaTime: number)
	const now = os.clock()
	for player, holder in holders do
		const character = player.Character
		const index = player:GetAttribute(GunNetwork.EquippedAttribute)
		if not holder then
			continue
		end
		if
			not character
			or not isAlive(character)
			or typeof(index) ~= "number"
			or not config.Guns[index]
		then
			dropGun(holder)
			continue
		end
		local gun = holder.Gun
		if not gun or gun.Index ~= index or not gun.Model:IsDescendantOf(character) then
			dropGun(holder)
			gun = newHeldGun(index)
			holder.Gun = gun
			holder.ShotAt = -math.huge
			holder.SprayUntil = 0
		end
		assert(gun, "The gun was just made")
		poseHolder(player, character, holder, gun, deltaTime)

		const spray = gun.Spray
		if spray then
			const isSpraying = now < holder.SprayUntil
			if spray.Enabled ~= isSpraying then
				spray.Enabled = isSpraying
				gun.Sound.Playing = isSpraying
			end
		end
	end
end

local function showBullets(character: Model, gun: HeldGun, aim: Vector3)
	const head = getPart(character, "Head")
	const muzzle = gun.Muzzle
	if not head or not muzzle then
		return
	end
	const rayParams = RaycastParams.new()
	rayParams.ExcludeInstances = { character, config.Effects }
	rayParams.IgnoreWater = true
	const origin = head.Position
	const facing = CFrame.lookAlong(origin, aim)
	const dart = gun.Model:FindFirstChild("Dart")
	for _ = 1, gun.Stats.Pellets do
		-- Not the shooter's own spread, only as wide.
		const stray = math.rad(gun.Stats.Spread) * math.sqrt(math.random())
		const turn = math.random() * 2 * math.pi
		const way = (facing * CFrame.Angles(math.sin(turn) * stray, math.cos(turn) * stray, 0)).LookVector
		const result = workspace:Raycast(origin, way * gun.Stats.Range, rayParams)
		const to = if result then result.Position else origin + way * gun.Stats.Range
		const hit = if result then result.Instance:FindFirstAncestorOfClass("Model") else nil
		const isBody = hit ~= nil and hit:FindFirstChildOfClass("Humanoid") ~= nil
		const wall = if isBody then nil else result
		if dart and dart:IsA("BasePart") then
			const stuckTime = if wall then config.MarkTime else 0
			Bullets.fireBolt(dart, muzzle.WorldPosition, to, way, config.Effects, stuckTime)
		else
			Bullets.fireBullet(muzzle.WorldPosition, to, way, config.Effects, function()
				if wall then
					config.ShowHole(wall)
				end
			end)
		end
	end
end

local function onShown(shooter: Player, index: number, aim: Vector3, hasHit: boolean)
	const holder = holders[shooter]
	const gun = holder and holder.Gun
	const character = shooter.Character
	-- A swap may not have arrived yet. The next shot will show.
	if not holder or not gun or gun.Index ~= index or not character then
		return
	end
	holder.ShotAt = os.clock()
	holder.ShotPitch = math.asin(math.clamp(aim.Y, -1, 1))
	if gun.Stats.Attack == "Spray" then
		holder.SprayUntil = os.clock() + gun.Stats.Interval * 2.5
		return
	end
	gun.Sound.PlaybackSpeed = 0.97 + math.random() * 0.06
	gun.Sound:Play()
	if gun.Strike and hasHit then
		gun.Strike:Play()
	end
	if gun.Flash then
		MuzzleFlash.playMuzzleFlash(gun.Flash)
	end
	if gun.Stats.Attack == "Bullet" then
		showBullets(character, gun, aim)
	end
end

local Module = {}

-- Lets something else move this character's left arm for some seconds.
function Module.releaseLeftArm(character: Model, seconds: number)
	const player = Players:GetPlayerFromCharacter(character)
	const holder = if player then holders[player] else nil
	if holder then
		holder.LeftFreeUntil = os.clock() + seconds
	end
end

function Module.start(newConfig: Config)
	config = newConfig
	local function onPlayerAdded(player: Player)
		if player == Players.LocalPlayer then
			return
		end
		holders[player] = {
			Gun = nil,
			Pitch = 0,
			ShotPitch = 0,
			ShotAt = -math.huge,
			SprayUntil = 0,
			LeftFreeUntil = 0,
			LeftWeight = 0,
		}
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		const holder = holders[player]
		if holder then
			dropGun(holder)
			holders[player] = nil
		end
	end)
	GunNetwork.Shown.OnClientEvent:Connect(onShown)
	-- After the body's own animations have set the joints for this frame.
	RunService.PreSimulation:Connect(step)
end

return Module
