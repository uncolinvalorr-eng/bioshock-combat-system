# Touch buttons

Part of `ui-design.md`. Read that first for what applies to every part.

Roblox gives a phone a thumbstick and a jump button, and nothing else. Without our own buttons a phone player can't shoot, aim, reload,
or sprint. From our playtest (Studio's device simulator, one player, 2026-12-29). A real phone and two players are untested.

## Layout

**Keep at most four of our buttons near the aiming thumb.** Eight filled the right side, and the person had no room left to move
the finger and aim. A drag that starts on a button presses it. Put what a player taps less often in the top corners, beside the number it changes.

Sizes and centers are in pixels, measured from the corner inward, in a `ScreenGui` with
`ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets`.

| Button | Corner | Size | Center on a phone | Center on a tablet | Press |
|---|---|---|---|---|---|
| Fire | Bottom right | 84 x 84 | 152, 66 | Same, see below | Held |
| Aim | Bottom right | 54 x 54 | 60, 128 | Same | Turns on and off |
| Power | Bottom right | 60 x 60 | 128, 148 | Same | Once |
| Dash | Bottom right | 54 x 54 | 198, 126 | Same | Once |
| Reload | Top right, beside the ammo | 72 x 44 | 180, 26 | 216, 44 | Once |
| Swap | Top right | 56 x 44 | 252, 26 | 288, 44 | Once |
| Next (power) | Top left, beside the power bar | 56 x 44 | 260, 26 | 340, 60 | Once |
| Run | Top left, under the bars | 56 x 44 | 52, 90 | 52, 126 | Turns on and off |
| Roblox's jump button (measured) | Bottom right | 70 x 70 | 60, 55 | 110, 150, and 120 wide | Leave it clear |

- **On a short side over 500 px**, Roblox draws a bigger jump button. We scale the bottom right group by 1.4 and move it 26 px left and 73 px up (the jump button is centered 110 left and 150 up, measured).
  Scaling by 120 / 70, like the jump button, covered half of a 960 x 600 tablet and put POWER beside the crosshair. Under 1.34, Aim touches the jump button.
- Show the group only while the character is alive and `UserInputService.PreferredInput` is `Touch`.
- Aim and Reload hide while the wrench is out. `touch-feedback.md` has that, the growing press, and the shade on Dash.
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
