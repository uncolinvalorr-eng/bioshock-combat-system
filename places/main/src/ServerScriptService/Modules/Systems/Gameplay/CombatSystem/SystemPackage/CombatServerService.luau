--!strict

const Players = game:GetService("Players")

const AbilityCatalog = require("./AbilityCatalog")
const CombatNetwork = require("./CombatNetwork")

-- Two presses can arrive closer together than they were made.
const LAG_MARGIN = 0.06
const SWORD_LENGTH = 4.4

export type Strike = {
	Origin: Vector3,
	Direction: Vector3,
	Range: number,
	MinDot: number,
	Damage: number,
	PushSpeed: number,
}
export type Hit = {
	Position: Vector3,
	Amount: number,
}
type StrikeHandler = (player: Player, strike: Strike) -> { Hit }
type LevelGetter = (player: Player) -> number

const readyTimes: { [Player]: { [string]: number? }? } = {}

local strikeHandler: StrikeHandler = function(_player, _strike)
	return {}
end
local levelGetter: LevelGetter = function(_player)
	return 1
end

local function readDirection(value: unknown): Vector3?
	if typeof(value) ~= "Vector3" then
		return nil
	end
	const flat = value * Vector3.new(1, 0, 1)
	-- Written as a range so that NaN fails it too.
	if flat.Magnitude > 0.5 and flat.Magnitude < 2 then
		return flat.Unit
	end
	return nil
end

local function onAttack(player: Player, abilityName: unknown, rawDirection: unknown)
	const direction = readDirection(rawDirection)
	if typeof(abilityName) ~= "string" or not direction then
		return
	end
	const ability = AbilityCatalog.find(abilityName)
	if not ability or levelGetter(player) < ability.UnlockLevel then
		return
	end
	const character = player.Character
	const humanoid = character and character:FindFirstChildOfClass("Humanoid")
	const root = humanoid and humanoid.RootPart
	if not humanoid or not root or humanoid.Health <= 0 then
		return
	end

	const now = os.clock()
	const times = readyTimes[player] or {}
	readyTimes[player] = times
	const readyAt = times[abilityName] or 0
	if now < readyAt - LAG_MARGIN then
		return
	end
	-- Counting from readyAt stops the lag margin from adding up over many swings.
	times[abilityName] = math.max(now, readyAt) + ability.Cooldown

	const hits = strikeHandler(player, {
		Origin = root.Position,
		Direction = direction,
		Range = ability.Range,
		MinDot = ability.MinDot,
		Damage = ability.Damage,
		PushSpeed = ability.PushSpeed,
	})
	if #hits > 0 then
		CombatNetwork.Hits:FireClient(player, hits)
	end
end

local function addSwordAsync(character: Model)
	const humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	const handName = if humanoid.RigType == Enum.HumanoidRigType.R15
		then "RightHand"
		else "Right Arm"
	const hand = character:WaitForChild(handName, 10)
	if not hand or not hand:IsA("BasePart") then
		return
	end

	const sword = Instance.new("Part")
	sword.Name = "Sword"
	sword.Size = Vector3.new(0.25, 0.5, SWORD_LENGTH)
	sword.Color = Color3.fromRGB(214, 220, 228)
	sword.Material = Enum.Material.Metal
	sword.CanCollide = false
	sword.CanQuery = false
	sword.CanTouch = false
	sword.Massless = true

	const weld = Instance.new("Weld")
	weld.Part0 = hand
	weld.Part1 = sword
	weld.C0 = CFrame.new(0, -hand.Size.Y / 3, -SWORD_LENGTH / 2 + 0.4)
	weld.Parent = sword

	const near = Instance.new("Attachment")
	near.Name = "Near"
	near.Position = Vector3.new(0, 0, SWORD_LENGTH / 2 - 1)
	near.Parent = sword
	const far = Instance.new("Attachment")
	far.Name = "Far"
	far.Position = Vector3.new(0, 0, -SWORD_LENGTH / 2)
	far.Parent = sword

	const trail = Instance.new("Trail")
	trail.Attachment0 = near
	trail.Attachment1 = far
	trail.Lifetime = 0.15
	trail.LightEmission = 0.6
	trail.Transparency = NumberSequence.new(0.3, 1)
	trail.Parent = sword

	sword.Parent = character
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(addSwordAsync)
	if player.Character then
		task.spawn(addSwordAsync, player.Character)
	end
end

local Module = {}

function Module:Start()
	CombatNetwork.Attack.OnServerEvent:Connect(onAttack)
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		readyTimes[player] = nil
	end)
end

--[[
	Sets what an attack does to whatever it reaches.
]]
function Module:SetStrikeHandler(handler: StrikeHandler)
	strikeHandler = handler
end

--[[
	Sets how to read a player's level, which decides what they can use.
]]
function Module:SetLevelGetter(getter: LevelGetter)
	levelGetter = getter
end

return Module
