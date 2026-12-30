--!strict
-- Throws out the left arm of a caster's R15 body, which is what other players
-- see. It starts as the power leaves the hand.

const RunService = game:GetService("RunService")

const GunClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/GunSystem/SystemPackage/GunClientService"
)

const IN_TIME = 0.07
const HOLD_UNTIL = 0.45
const OUT_TIME = 0.2
-- How far each joint turns, in degrees around X. The arm hangs down at 0.
const JOINTS = {
	{ Part = "LeftUpperArm", Joint = "LeftShoulder", Turn = 82 },
	{ Part = "LeftLowerArm", Joint = "LeftElbow", Turn = 10 },
	{ Part = "LeftHand", Joint = "LeftWrist", Turn = 20 },
}

const startTimes: { [Model]: number? } = {}

local function turnJoints(character: Model, weight: number)
	for _, info in JOINTS do
		-- Looked up every frame, because loading an avatar replaces its parts.
		const part = character:FindFirstChild(info.Part)
		-- Avatars come with either kind of joint, and Luau rejects writing a property
		-- on a union of classes, so this one is untyped.
		const joint: any = part and part:FindFirstChild(info.Joint)
		const turn = CFrame.Angles(math.rad(info.Turn), 0, 0)
		if joint and (joint:IsA("AnimationConstraint") or joint:IsA("Motor6D")) then
			joint.Transform = joint.Transform:Lerp(turn, weight)
		end
	end
end

return function(character: Model)
	GunClientService:ReleaseLeftArm(character, HOLD_UNTIL + OUT_TIME)
	const isPlaying = startTimes[character] ~= nil
	startTimes[character] = os.clock()
	if isPlaying then
		return
	end
	local connection: RBXScriptConnection
	-- After the body's own animations have set the joints for this frame.
	connection = RunService.PreSimulation:Connect(function()
		const startedAt = startTimes[character]
		const elapsed = if startedAt then os.clock() - startedAt else math.huge
		if elapsed > HOLD_UNTIL + OUT_TIME or not character.Parent then
			startTimes[character] = nil
			connection:Disconnect()
			return
		end
		turnJoints(
			character,
			math.min(elapsed / IN_TIME, 1)
				* (1 - math.clamp((elapsed - HOLD_UNTIL) / OUT_TIME, 0, 1))
		)
	end)
end
