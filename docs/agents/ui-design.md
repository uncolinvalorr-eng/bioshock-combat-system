# UI design

How to design this game's UI so it looks like this game and not like a default AI layout. Read it
before designing any player-facing screen or component. The `roblox-dev:game-ui-design` skill
decides placement, sizes, and accessibility, and wins when it conflicts with this file.
`roblox-dev:vide` covers the code.

## Style

Not chosen yet. The first UI task starts by choosing it with the person (steps 1 to 3 below).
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

## Building blocks

- **Vide** (`ReplicatedStorage.Packages.Vide`) is the UI library. It provides the reactive code,
  not ready-made buttons or panels, so this game's components are built here and reused.
- Ask the person before adding a component or icon package. Ready-made packs bring their own look,
  so prefer ones that only supply behavior or icons.
