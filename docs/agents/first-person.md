# First person

How the player's own arms and weapons are shown. The person chose first person for this game. Read this before
making a weapon, a power, an attack animation, or anything that moves the camera or the arms. Hits and damage are in
`combat.md`.

It comes from a showcase of EasyFirstPerson (a free script), the settings and bug reports in
[its forum thread](https://devforum.roblox.com/t/easyfirstperson-drag-and-drop-first-person-view-models/1198782),
and Roblox's documentation. The design and code are our own, marked "(ours)". On 2026-12-29 one player on one PC
tried `followCamera`, its sway and bob, and the reload's frame table in a Studio playtest, and they worked. The test posed the
joints through `Motor6D.C0`, so `Animator` tracks and markers are still untested. Guns, recoil, aiming
down sights, and the ammo rules for reloading are in `guns.md`.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `first-person/view-model.md` | Building or moving the arms and weapon the player sees |
| `first-person/r15-arms.md` | Building or posing the arms from the player's own avatar, or a wrist or elbow looks wrong |
| `first-person/reload-animation.md` | Animating a reload |
| `first-person/melee-swing.md` | Animating a wrench or other one-handed swing |
| `first-person/joints-by-code.md` | Writing `Transform` on a character or enemy: a raised arm, a shake, a head that follows the aim |
| `first-person/plasmid-hands.md` | Animating a power in the player's hand: idle, equip, cast, and glow |

## What a view model is

Roblox hides your body in first person, so normally you see no arms. A **view model** is a pair of arms and a weapon
that follow the camera and exist only on that player's computer. Everyone else sees the full R15 body.

So every attack needs **two animations with the same timing**: one for the view model and one for the body. The
video's sword shows why one isn't enough. In third person it's a wide swing, but the same animation in first person
is a small slash, and the axe stays out of sight until it's swung.

## New joints in R15: read before copying any tutorial

Roblox replaced the `Motor6D` joints in R15 player characters with `AnimationConstraint`. New places already use them, and
[every R15 game will on February 18, 2027](https://devforum.roblox.com/t/action-required-avatar-joint-upgrade-on-february-18/5011479),
with no way to opt out. This broke most older first-person, gun, and ragdoll scripts.

| Old tutorial | Do this |
|---|---|
| `FindFirstChildOfClass("Motor6D")` on a character | `FindFirstChildWhichIsA("AnimationConstraint")` |
| Write `C0` or `C1` to turn an arm, neck, or waist | Multiply into `Transform`, every frame, in `RunService.PreSimulation` |
| Write a rig attachment's `CFrame` instead | Never. It breaks how animations fit different bodies |
| Set the pose on the server so others see it | Send only the aim direction, and pose the joints on each client |
| Turn an arm toward a point by hand | `IKControl` |

- An animation resets `Transform` every frame, but **a joint with no animation on it keeps your last value, so turns add up**. Use
  `turnJoint` in `first-person/joints-by-code.md`.
- Skip the frame while `animator.EvaluationThrottled` is true.
- Roblox's newest post uses `RunService:BindToSimulation` for this. It needs `Workspace.UseFixedSimulation`, which we
  don't have on, so use `PreSimulation`.
- `Motor6D` still works in our own models, such as a weapon or a view model.

## Ready-made or our own

**Build our own (ours).** Don't insert either script below without asking the person. They are useful to compare with.

| Script | Good | Problem for us |
|---|---|---|
| EasyFirstPerson, updated October 2026 | Works with any tool and the new joints | Moves the character's **real arms** to the camera, on that player's computer only |
| [R15 First Person View Model](https://devforum.roblox.com/t/r15-first-person-view-model-avatarjointupgrade-enabled/4682991), June 2026 | Made for the new joints, by the maker of a very large game | Works the way third-person animations look, with an offset per tool |

Reported trouble from moving the real arms: the server's `Touched` events don't fire for the arms or the weapon,
ragdolls freeze in the air, swimming breaks, and weapons joined to the torso stay behind. A separate pair of arms
avoids all four.

## Weapons going through walls

The video's pickaxe pokes through a wall when you walk up to it. Two ways to stop it:

- **Shrink it to 0.2 (ours, tested):** `viewModel:ScaleTo(0.2)`, and multiply `OFFSET` and every joint position you set by
  0.2 too. It looks the same size but sits too close to reach the wall: standing against one, the eye was 1.09 studs
  away and the muzzle 0.65 ahead. The video's 0.1 is too small. The camera draws nothing closer than 0.1 studs
  (`Camera.NearPlaneZ` is -0.1), which cut off the back of a long gun.
- **Start the trail further out when it's shrunk (tested):** at `origin + (muzzle.WorldPosition - origin) / SCALE`, where
  `origin` is the camera's position. From the real muzzle, a 0.05-stud trail filled the screen.
- **Pull it back (ours):** raycast 3 studs forward, and slide the weapon back and down as the wall gets closer.

Try the first one first.

## Sprinting

From our playtest (2026-12-29): walk at 16, sprint at 22, 100 stamina, minus 25 a second while sprinting and plus 15 a second otherwise.

- **When stamina reaches 0, turn sprint off until the player presses it again.** Checking only `stamina > 0` refills a sliver and
  spends it on the next frame, so the speed flickered between 16 and 22 every frame.
- Drain only while `Humanoid.MoveDirection.Magnitude` is over 0.1, and stop sprinting while aiming.
- **Check:** hold sprint until it's empty and count `WalkSpeed` changes. After the fix there were exactly 2: up once, down once.
- A phone uses an on and off button (`ui-design/touch-buttons.md`).

## What first person changes elsewhere (ours)

- **Aim:** attacks go where the camera looks, not only where the body faces. `combat.md` has the check.
- **Feedback:** you can't see your own body, so a hit on you needs a sound, a short arm jolt, and a mark around
  the middle of the screen pointing to where it came from ("Hurt mark" in `ui-design/hud.md`). When you land a hit, pause the swing
  for 0.06 seconds (`combat/hit-stop-and-shake.md`).
- **Hurt roll:** when you're hurt, tilt the camera 3 degrees around its Z axis and multiply the tilt by `math.exp(-10 * deltaTime)` each
  frame. A sampled run peaked at 1.8 degrees, at about 20 FPS (our playtest, 2026-12-29). Skip it when
  `GuiService.ReducedMotionEnabled` is on.
- **Muzzle flashes and hand effects** start from the view model for you, and from the real weapon for others.
- **Shots** are checked from the camera, but drawn from the barrel.
- **Detail:** weapons and hands fill the screen. Give a view model weapon a 1024 texture and most of its triangles on the
  side you see. The one others see can be simpler.
- **World:** the eye is about 4.5 studs up, and players stand against walls. Check textures, edges, and z-fighting from
  1 to 3 studs away.
- **Spawning:** set `SpawnLocation.Duration` to 0. The default is 10 seconds of `ForceField`, which draws red stars across a
  first-person view. To protect a new player, ignore damage on the server, or set the `ForceField`'s `Visible` to false.
- **Smoke, flashes, and blood** can cover the whole view. Keep them short and off the middle.
