# Touch buttons

Part of `ui-design.md`. Read that first for what applies to every part.

Roblox gives a phone a thumbstick and a jump button, and nothing else. Without our own buttons a phone player can't shoot, aim, reload,
or sprint. From our playtest (Studio's device simulator, one player, 2026-12-29). A real phone and two players are untested.

## Layout

Sizes and centers are in pixels, measured left and up from the bottom right corner of a `ScreenGui` with
`ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets`.

| Button | Width | Center, left and up | Press |
|---|---|---|---|
| Fire | 84 | 152, 66 | Held |
| Aim | 60 | 60, 130 | Turns on and off |
| Reload | 70 | 134, 154 | Once |
| Run | 60 | 234, 54 | Turns on and off |
| Roblox's jump button (measured) | 70 | 60, 55 | Leave it clear |

- At 780 x 360 and 667 x 375, none of them overlap each other or the jump button (tested).
- **On a short side over 500 px**, Roblox draws a bigger jump button. We scale the whole group by 120 / 70 and raise it 56 px.
  This is calculated and **not tested**, so check a tablet before trusting it.
- Show the group only while the character is alive and `UserInputService.PreferredInput` is `Touch`.
- Light a toggle while it's on: ours goes from 0.45 to 0.15 transparency and changes color.

## Rules

1. **Use a round `Frame` with `Active = false`, not a `TextButton`.** The frame doesn't take the touch away from the camera, so the finger
   holding Fire can also turn the view (tested). This is the exception to "Connect buttons with `Activated`" in `ui-design.md`.
2. **Start on the frame's own `InputBegan`**, when `UserInputType` is `Touch` and `UserInputState` is `Begin`. Without the state check, a finger
   that slides onto the button can also press it.
3. **Release from `UserInputService.InputEnded`, matched by the same `InputObject`.** The finger often lifts somewhere else, and
   then the frame's own `InputEnded` can't be trusted to stop the gun.
4. **Release everything when the character dies.** Without it, the Fire button stayed lit. With `releaseAll` in `Humanoid.Died`, the button
   turned off and the gun didn't fire after the respawn (tested, holding Fire while dying). The gun should also stop itself on death.

## Code

`releases` remembers what each finger does when it lifts:

```lua
const UserInputService = game:GetService("UserInputService")

const releases: { [InputObject]: () -> () } = {}

local function connectTouch(button: Frame, pressed: () -> (), released: (() -> ())?)
	button.Active = false
	button.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType ~= Enum.UserInputType.Touch
			or input.UserInputState ~= Enum.UserInputState.Begin
		then
			return
		end
		pressed()
		if released then
			releases[input] = released
		end
	end)
end

local function release(input: InputObject)
	const released = releases[input]
	if released then
		releases[input] = nil
		released()
	end
end

local function releaseAll()
	for input in table.clone(releases) do
		release(input)
	end
end

UserInputService.InputEnded:Connect(release)
```

Call `releaseAll` from `Humanoid.Died`. The buttons call the same functions as the keyboard, such as `SetFiring(true)`, so there is one set of rules.

## Check it worked

- In the device simulator at 780 x 360 and 667 x 375, compare each button's `AbsolutePosition` and `AbsoluteSize` with the others. No two
  rectangles may cross.
- Hold Fire and drag: the gun keeps firing and the view turns.
- Hold Fire, slide off the button, and lift. Firing stops at once.
- Move with the thumbstick while firing and jumping.
