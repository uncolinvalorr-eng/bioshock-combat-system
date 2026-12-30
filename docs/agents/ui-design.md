# UI design

How to design this game's UI so it looks like this game and not like a default AI layout. Read it
before designing any player-facing screen or component. The `roblox-dev:game-ui-design` skill
decides placement, sizes, and accessibility, and wins when it conflicts with this file.
`roblox-dev:vide` covers the code.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `ui-design/main-menu.md` | Building or changing the menu or its settings pages |
| `ui-design/hud.md` | Building or changing health, ammo, or the hurt mark |
| `ui-design/touch-buttons.md` | Adding or moving a button for phones, such as Fire or Reload |
| `ui-design/touch-feedback.md` | Making a phone button react to a press, show a cooldown, or appear only when it can be used |
| `ui-design/input-actions.md` | Adding a control for keyboard, gamepad, and touch, or showing a button only when it can be used |
| `ui-design/scale-and-offset.md` | Choosing between scale and offset, or fixing UI that is too big or too small on some screen |

## Style

Not chosen yet, except that the game shows classic Roblox avatars in a realistic world, so the UI has to
suit both. The first UI task starts by choosing it with the person (steps 1 to 3 below).
Then replace this section with the decisions: colors and what each one means, fonts, corner and
border treatment, textures, motion, and a short do and don't list. After that, every screen
follows this section.

Take mood from references, never their logos, artwork, or exact screens. The design has to be
this game's own.

## Process

1. **Collect references.** Ask the person for two or three games or images they like, and what
   they like in each. Sort them into two or three named directions.
2. **Design one component first, four ways.** Pick the one the player looks at most, such as the
   ability bar or health display. Use the same sample data in all four. Each needs its own layout,
   shape, type, and way of showing the value; a recolor doesn't count.
3. **The person picks.** Write the choice into Style above before building anything else.
4. **Build the screen from the chosen component.** Reuse its shapes, type, and colors.
5. **Finish with one cleanup pass** against the list below. Do it once, at the end: repeating it
   while the design still changes wastes usage.

Show choices as mockups or stories, not Studio screenshots. The Studio MCP is for the final check.

## Cleanup pass

Remove these unless Style calls for them:

- Purple, indigo, or cyan gradients, and gradients on borders, icons, and buttons alike.
- Glows, blurred blobs, glass panels, and shimmer.
- Sparkle icons and emoji used as icons.
- The same rounded card repeated for everything, or a card inside a card.
- A colored stripe down the left edge of a box.
- Pills, badges, and labels that tell the player nothing.
- Motion on something the player isn't acting on.

Then check:

- One element is clearly the most important, and one action is clearly the main one.
- The accent color has one meaning and appears rarely.
- Words are specific: "Equip", not "Take action".
- Empty, locked, cooldown, and full states are designed, not only the ideal one.
- With the text hidden, the screen still looks like this game.

## Numbers

These come from the `roblox-dev` skills, except those marked "(ours)". Use them until Style sets others.

| Thing | Value |
|---|---|
| Touch button | 44 x 44 at least. Main actions 64 or more (ours) |
| Text | 18 px on PC and 26 px on console, at 1080p |
| Contrast | 4.5:1 for text and key icons, 3:1 for large text |
| Spare width for translation | 30 to 40% |
| Press feedback | Starts within 0.1 seconds |
| Panel opening | 0.2 to 0.3 seconds. Closing is shorter |
| Toast | One at a time, 6 seconds or more |
| Spacing steps (ours) | 4, 8, 12, 16, 24, 32 |
| Text sizes on one screen (ours) | Three at most, such as 18, 24, 36 |

A smooth press or fade in Vide is `spring(target, period, damping)`: the period is in seconds, and a damping of 1
doesn't overshoot.

```lua
local transparency = spring(function()
	return if isOpen() then 0 else 1
end, 0.25, 1)
```

- Every interactive `ScreenGui`: `ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets`.
- The exception is the crosshair and hit marker: give them their own `ScreenGui` with `ScreenInsets = Enum.ScreenInsets.None`.
  With `CoreUISafeInsets` they sat 58 pixels below where shots land, the height of the top bar (tested in Studio, 2026-12-29).
- Connect buttons with `Activated`, which covers mouse, touch, and gamepad.
- Read the device from `UserInputService.PreferredInput`, and the top bar from `GuiService.TopbarInset`.
- Respect `GuiService.ReducedMotionEnabled` and `GuiService.PreferredTransparency`.

## Building blocks

- **Vide** (`ReplicatedStorage.Packages.Vide`) is the UI library. It provides the reactive code,
  not ready-made buttons or panels, so this game's components are built here and reused.
- Ask the person before adding a component or icon package. Ready-made packs bring their own look,
  so prefer ones that only supply behavior or icons.
