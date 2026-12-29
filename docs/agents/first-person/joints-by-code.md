# Turning a joint by code

Part of `first-person.md`. Read that first for what applies to every part.

For a pose added on top of an animation: an arm raised before a hit, a stunned enemy shaking, or a head that follows the aim. It applies to any R15 character, enemies included.

## The trap

An animation writes `Transform` again every frame. **A joint that no animation is playing on keeps last frame's value.** So `joint.Transform *= turn` adds up frame after frame. In our playtest (Studio, one player,
December 2026), a stunned enemy ended with its head at its hip.

The fix is to remember two things for each joint: `Base`, the value before our turn, and `Result`, the value after it. Next frame, if `Transform` still matches `Result`, no animation has touched it, so start from
`Base`. Otherwise an animation has written a new value, so start from that.

## Code

It runs on each client, once per joint and frame, in `RunService.PreSimulation`. This is the version that ran in the playtest.

```lua
type Turn = { Base: CFrame, Result: CFrame }

-- Each character's last turn for each part.
const turns: { [Instance]: { [string]: Turn? }? } = {}

local function turnJoint(character: Instance, partName: string, turn: CFrame)
	const part = character:FindFirstChild(partName)
	const joint = part and part:FindFirstChildWhichIsA("AnimationConstraint")
	if not joint then
		return
	end
	const characterTurns = turns[character] or {}
	turns[character] = characterTurns
	const last = characterTurns[partName]
	const current = joint.Transform
	const base = if last and current:FuzzyEq(last.Result, 1e-4) then last.Base else current
	joint.Transform = base * turn
	characterTurns[partName] = { Base = base, Result = joint.Transform }
end
```

- **Set `turns[character] = nil` when the character is removed.** Enemies do it in `CollectionService:GetInstanceRemovedSignal`. Don't use a weak-key table (`__mode = "k"`) instead: it can't track Roblox instances, so an entry can vanish while its joint still exists, and the turns add up again.
- **Call it once per joint and frame.** Combine turns first, such as a raised arm and a shake. A second call in the same frame starts from `Base` again and throws the first turn away.
- **To stop, keep calling it with `CFrame.identity`.** If you just stop calling it, a joint without an animation stays turned.
- Read `Result` back from `joint.Transform`, as above, not from `base * turn`.

## Check it worked

- Stun an enemy for 20 seconds with no animation playing, and print the largest angle between `Transform` and its rest value. After the fix, no joint turned more than 13 degrees in about 20 seconds of shaking
  (measured, with a shake of up to 14 degrees on each of two axes).
- When the shaking ends, the enemy stands exactly as before.
