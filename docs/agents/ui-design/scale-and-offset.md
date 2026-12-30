# Scale, offset, and screen sizes

Part of `ui-design.md`. When to size UI as a share of the screen, and when in pixels.

From Driple Studios' "How to Scale UI Across All Devices" (October 2025), Roblox's reference pages, and the screen rules in the
`roblox-dev:vide` skill (`references/screens.md`).

## The two numbers

`UDim2.new(scaleX, offsetX, scaleY, offsetY)`. Scale is a share of the parent, 0 to 1. Offset is pixels.

## The video's way

1. Set the panel's `Size` to scale only. Its side panel is 0.23 wide and 0.648 tall.
2. Set `AnchorPoint` to 0.5, 0.5, then place it with scale (0.143, 0.5).
3. Add a `UIAspectRatioConstraint` so it keeps its shape. The ratio is width divided by height: 0.66 for this panel.
4. Size everything inside in scale too. Those pieces need no ratio of their own, because the panel already holds its shape. In the video, extra
   ones left a thin gap at the edge.
5. Text uses `TextScaled` with a `UITextSizeConstraint`, 52 at most and 8 at least.

To resize something that has a ratio constraint, remove the constraint, resize, then add it back.

## What goes wrong on a phone

It keeps the shape but shrinks everything, thumb targets included. Worked out from the video's numbers:

| Screen | Panel | Close button |
|---|---|---|
| Its Studio window, 1204 x 648 | 277 x 420 | 51 |
| Small phone, 568 x 320 | 131 x 198 | 24 |
| Monitor, 1920 x 1080 | 442 x 669 | 81 |

A thumb needs at least 44. The minimum text size of 8 is also too small: Roblox says not to go under 9, because most people can't read it.

## What this game does

| Thing | Use |
|---|---|
| Where it sits | `AnchorPoint` and scale for the edge or center, then offset for the margin |
| Buttons, text, bars, panels | Offset |
| Bigger screens | One `UIScale` in the `ScreenGui`, bound to `Screen.uiScale()`. It never goes under 1 |
| Phones | A different layout when `Screen.isPhone()`, with fewer or smaller pieces, never a shrunken desktop one |
| A bar's fill | Scale inside its own bar |
| Something that covers the screen, such as the hurt mark | Scale |
| A picture that has to keep its shape | Scale with a `UIAspectRatioConstraint` |

Don't mix the two ways in one panel. A label in offset inside a panel in scale runs over the edge on a small phone.

## Check it worked

In the device simulator, on a 568 x 320 phone, a 960 x 600 tablet, and 1920 x 1080:

1. Every button's `AbsoluteSize` is at least 44 on both sides on the phone and tablet.
2. No text is cut off: `TextFits` is true on every label.
3. Nothing is outside the screen, and nothing overlaps.
