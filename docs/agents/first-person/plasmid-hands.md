# The hand that casts a power

Part of `first-person.md`. Read that first for what applies to every part.

How a casting hand sits, idles, and throws. The person chose one video as the style reference: "All Plasmids and
Vigors of Bioshock (2007 - 2014)" (`FM-mm5SZQX8`). Use its timing and shape of movement. Don't copy its art, sounds,
icons, or text. **Only the electric and fire powers are built.** The rest are here for later, so don't add them unasked.

## How far to trust the numbers

- **Measured** means read from frames, with the video time in seconds. The video is 1080p at 60 fps and plays in real
  time. Electric casts were read at 20 to 30 frames a second, so those times are good to about ±0.05 s. Everything read
  at 4 frames a second is good to about ±0.25 s, and is written with "about".
- Clips are cut together with blurs and fades, so an equip can start before the clip does.
- **By eye** means judged from a picture without measuring it.
- **Ours, untested** means calculated or guessed, and not yet seen in Studio.
- Positions are shares of the screen, `(across, down)`, from the top left. Read off a 10% grid, so good to about ±0.03.

## The shared style

| | Game 1 | Game 2 | Infinite |
|---|---|---|---|
| Hands | Hand **or** weapon. The weapon leaves the screen | Left hand and gun together | Left hand holds the gun, and leaves it only to cast |
| Idle hand area | Across 0.15 to 0.33, down 0.52 to 1 (28.0) | Across 0.08 to 0.28, down 0.61 to 1 (47.6, 53.6) | On the gun: across 0.18 to 0.42, down 0.64 to 1 (86.0) |
| Middle of the palm | (0.26, 0.70) | (0.17, 0.80) | On the gun |
| Weapon | None | Right third, from 0.66 across | Right half |

Ours is closest to Infinite, because the left hand holds the gun. Borrow game 2's free hand for a few seconds after an
equip or a cast.

- **Always the left hand.** Insect Swarm in game 1 is the exception: both hands open.
- **The middle stays clear.** At idle the hand never goes above halfway up the screen. A cast can go a little higher,
  to about 0.35 down (551.5, 1338.25), but stays left of the crosshair. Cyclone Trap's flick goes higher still, near the left edge.
- **Pose at idle:** the forearm comes from the bottom left and leans about 25 to 30° to the right (by eye). The palm
  faces the right of the screen. Fingers are half curled, as if round a ball. Many powers do hold a glowing ball.
- **The hand hardly moves at idle.** It floats by about 4 to 5% of the screen height in total, over 2 seconds or more
  (by eye, 27.0 to 29.3). No twitch was seen. The glow does the work.
- **The gun doesn't react** to a cast in game 2 or Infinite. Only the light on it changes.
- **The hand shows which power is ready** by its skin and what it holds: veins, ice, embers, a ball.
- **Every cast has the same three beats:** the hand moves away from the target, snaps forward and opens, then stays out
  long enough to read before it sinks back.

## Timings

| Part | Electric, game 1 | Electric, game 2 | Other powers |
|---|---|---|---|
| Equip | 0.3 s, rising from below (39.40 to 39.70). The start may be cut | Not shown clearly | Not measured |
| Glow at idle | Lit 0.7 to 0.8 s, dark 0.5 to 0.7 s. Repeats every 1.35 to 1.5 s (21.0 to 22.7, 27.0 to 29.3) | Small arcs almost all the time | Ball glows steadily, smoke drifts off it |
| Wind-up, start to bolt | 0.18 s (15.25 to 15.43) | 0.2 s (44.17 to 44.37), 0.2 s (48.00 to 48.20) | About 0.25 to 0.5 s |
| Bolt visible | 0.27 s (15.43 to 15.70) | 0.16 s (44.37), 0.17 s (48.20) | |
| Hand held out | Not held. It starts back at once | 0.4 s from bolt or just before (44.40 to 44.77, 48.20 to 48.63) | About 0.25 to 0.5 s |
| Return | 0.15 to 0.4 s, back at 15.85 | 0.15 to 0.2 s (44.77 to 44.97, 48.67 to 48.80) | About 0.25 s |
| Whole cast | 0.6 s | 0.8 s | About 0.75 to 1 s |

Infinite's electric quick cast takes about 0.65 s (76.25 to 76.9). A held one charges for about 0.4 s, then throws at
85.0 and is back on the gun by 85.5.

A 2.6 second fidget plays once in game 2 (49.7 to 52.3): the hand drops, comes up palm up with a bright ball, closes to
a fist, and returns to idle. The raised arm at 64.15 and 68.25 is most likely an energy injection, because the energy
bar fills. Don't use it as an idle.

## The electric power in detail

**Idle.** Lit veins climb from the wrist to the fingers in about 0.1 to 0.2 s, hold with uneven brightness, then fade
until the hand looks normal. In game 2 thin arcs jump around the hand and wrist instead, and trail to its lower left.

**Cast.** The hand *dips* first. In game 1 it bends inward. In game 2 it drops right off the bottom of the screen for
0.1 s. It then snaps up and forward with the palm turned to the target. A bright cyan ball sits in front of the palm
for as long as the bolt shows. The veins stay lit for about 0.3 s after the hand is back.

**Upgraded.** The palm stays forward with the ball and arcs for as long as the button is held (58.2 to 63.1).

**World.** A jagged bolt, a blue-violet light on the room, small arcs on the target for as long as it's stunned, and
arcs over water that shock everything standing in it. It also stops turrets, cameras, and bots, and opens shorted
switches. Our bolt is in `vfx/lightning.md`.

**Left out on purpose:** game 1 turns the whole screen white for 0.17 s on each cast. Ours never does.

### What to change in our build, biggest gain first

The first build had no idle: the hand rose in 0.1 s, cast at 0.15 s, held for 0.2 s, and dropped in 0.2 s. A second one,
in progress on 2026-12-29, adds an equip, an idle, a turning wrist, and arcs on the hand. These are the changes the
video asks for. Positions are measured like the gun's `REST`. Everything in this list is ours, untested.

1. **Move the hand left.** Idle at `(-1.26, 0.54, -0.45)`, which is (0.24, 0.74) on screen. A hand at
   `(-0.62, 0.66, -0.45)` shows at (0.37, 0.70), too near the middle. Blend `LEFT_ELBOW`'s X from -0.75 to -1.5 as the
   hand leaves the gun, or the forearm leans the wrong way.
2. **Dip before the throw.** At 0.1 s, `(-1.20, 0.25, -0.25)`, which is (0.23, 0.89) on screen, with the wrist bent back
   toward the player.
3. **Throw and hold.** At 0.17 s, `(-1.40, 0.58, -0.95)`, which is (0.27, 0.68) on screen, palm to the target. Stay
   until 0.55 s and reach idle at 0.75 s. `Windup` can stay at 0.15.
4. **Make the glow breathe.** One cycle is 1.4 s: 0.15 up, 0.45 at full, 0.2 down, 0.6 at 15%. Use it for the arcs and
   the light on the hand. Hold it at full from the start of a cast until 0.3 s after the hand is back.
5. **Float more, twitch never.** Move ±0.05 in Y over 2.4 s, and ±0.012 in X over 4.8 s.
6. **Ball of light.** A Neon ball 0.3 across, 0.35 in front of the palm, for 0.17 s from the bolt. Light it with one
   `PointLight` that rises in 0.03 s and fades by 0.17 s.
7. **Equip.** 0.3 s from below to idle. A longer one that turns the hand over, about 1.1 s, suits the first time a player
   gets the power. The video doesn't show one for the electric power.

After a cast, keep the hand at idle for 2.5 s, then put it back on the gun in 0.3 s. Aiming and reloading put it back
at once, because the gun needs it.

## The fire power in detail

Seen at 10 to 12 frames a second in the video:

- **Game 1.** The hand turns palm up, a flame grows round it for about 0.7 s (158.3), the fingers snap, and it goes out
  as the target catches (159.3). The hand stays out for about 1 s, cracked and glowing.
- **Game 2.** The hand cups a flame at about (0.2, 0.75). It closes and the flame dims for about 0.4 s, then snaps up
  and flares. It holds for 0.4 s, sinks off the screen, and is back with a new flame about 0.5 s later.

Ours follows game 2, sped up. Seen in Studio. `_IncinerateHand.luau` holds the poses and `_HandFire.luau` the flame.

| Seconds | Hand | Flame, 1 is idle |
|---|---|---|
| 0 | Idle: hand (-1.2, 0.65, -0.8), elbow (0, -1, -0.3), so the arm stands up like a torch | 1 |
| 0.18 | Drawn in: (-1.12, 0.42, -0.35), elbow (0.5, -0.3, 1) | 0.35 |
| 0.28 | Snapped out: (-1.02, 0.74, -1.02), elbow (-0.9, -0.8, 0.2) | Rising to 1.5 |
| 0.3 | The fire leaves | 0 |
| 0.65 | Still held out | 0 |
| 0.88 | Below the screen: (-1.2, -0.3, -0.3) | 0 |
| 1 to 1.3 | Coming back, idle at 1.25 | 0 to 1 |

- **The snap is the elbow** swinging from one side to the other in 0.1 s, which rolls the whole arm. Rolling only the
  hand block would open a gap at the wrist.
- **The flame** sits 0.12 hand widths past the fingers. Set its attachment's `WorldCFrame` to a position with no
  rotation every frame, so fire rises however the hand is turned. All layers use `LockedToPart`.
- **Embers:** 8 jagged lines of 3 `Beam`s on the hand only, rgb(255, 96, 24), `Brightness` 1.6, `LightEmission` 0, kept
  0.012 off the skin. With `LightEmission` 0.6 and `Brightness` 3 they turned white on a pale hand. Lines that ran on to
  the forearm floated off it when the wrist bent.
- Too little energy: flame and embers at 0.3.

## Doing it with a block for a hand

Our arm is the player's own R15 arm: upper arm, forearm, and one hand block with no fingers. Wrist bends over about 20 degrees
open a gap, so where a pose below bends the wrist further, turn the whole arm instead (`first-person/r15-arms.md`).

| In the video | Ours |
|---|---|
| Fingers half curled at idle | Wrist turned so the wide face of the hand points right, with arcs on that face |
| Fingers spread at release | The whole hand tips back 40 to 60° in 0.07 s, so the palm faces the target |
| Finger snap for fire | A quick 60 to 80° roll of the wrist in 0.1 s, with the flame starting at the end of it |
| Fist closing | The hand pulls 0.2 toward the player and the glow tightens to half its size |
| Fingers round a ball | A ball part 0.3 across, 0.05 clear of the palm. The hand sits under it, palm up |
| Pointing | The arm straightens at the target. Show a ring where the power will land |
| Veins under the skin | Beams or thin Neon strips on the hand, at least 0.005 studs clear of its faces after scaling |

The angles are ours, untested. A wrist's direction depends on how its joint was built, so set the turn by looking at it.
Keep the wrist's rest rotation and multiply the pose onto it.

### From a place on the screen to a pose

`OFFSET` is where the view model sits from the camera, `(0, -1.2, -1.5)`. The arms are scaled about the camera, so the
scale doesn't change where they show.

```lua
-- Turns a place on the screen, from 0 to 1, into a hand position measured like REST.
local function getHandPosition(
	across: number,
	down: number,
	z: number,
	fieldOfView: number
): Vector3
	const offset = Vector3.new(0, -1.2, -1.5)
	const aspect = 16 / 9
	const height = 2 * -(offset.Z + z) * math.tan(math.rad(fieldOfView / 2))
	return Vector3.new(
		(across - 0.5) * height * aspect - offset.X,
		(0.5 - down) * height - offset.Y,
		z
	)
end

-- How bright the hand is at idle, from 0.15 to 1.
local function getSurge(elapsed: number, isReducedMotion: boolean): number
	if isReducedMotion then
		return 0.5
	end
	const now = elapsed % 1.4
	const up = math.clamp(now / 0.15, 0, 1)
	const down = math.clamp((now - 0.6) / 0.2, 0, 1)
	const alpha = up * (1 - down)
	return 0.15 + 0.85 * alpha * alpha * (3 - 2 * alpha)
end
```

`getHandPosition(0.24, 0.74, -0.45, 70)` gives about `(-1.26, 0.54, -0.45)`. Work poses out once and store them. The
hand sits farther from the edge on a wider screen and nearer on a narrower one.

### Flashing and reduced motion

- **No more than 3 flashes a second**, counting the hand, the bolt, and the target together. The idle glow is one rise
  every 1.4 s. The video's own flicker, a jump every 0.07 to 0.2 s, is too fast to copy.
- Thin arcs may change shape every 0.09 s if they stay on the hand and don't change the room's light.
- **Reduced motion** (`GuiService.ReducedMotionEnabled`): no float and no dip. Glow steady at 0.5. Arcs change once a
  second. The ball of light fades in and out without a `PointLight`. The hand still rises, so the player sees the cast.

## Every power in the video

All rows except electric and fire are **reference only, not built**. Hand looks and motions are from frames. Times are
about ±0.25 s unless the table above gives them.

| Power (game) | Idle | Cast motion | On the hand | In the world | What it does |
|---|---|---|---|---|---|
| **Electric: built** (all three) | Claw, palm right | Dip, snap forward, hold | Blue veins and arcs. Crystals in Infinite | Jagged bolt, arcs on target and water | Stuns, stops machines, shocks water. Infinite can set it as a trap |
| **Fire, Incinerate: built** (1, 2) | Cupped, glowing fingertips. Small flame in game 2 | Like a finger snap (157.75 to 158.5). Palm push in game 2 (190.1) | Cracked, ember-red skin, flame round the hand | Target or oil catches fire. Held: a jet of flame | Burns, lights oil, melts ice |
| Fire grenade, Devil's Kiss (Infinite). Reference only, not built | On the gun | Overhand throw, 0.4 s (227.1 to 227.5) | Embers | Ball that bursts on landing | Burning blast. Held: a trap |
| Ice, Winter Blast (1, 2), and Infinite's version. Reference only, not built | Closed fist, low | Fist pulls in, opens toward the target (294.25 to 294.5), open to about 295.0 | Frosted skin, ice spikes | Burst of ice. Held: a jet. Infinite can set a trap | Freezes enemies so they shatter, and freezes water |
| Push, Sonic Boom (1). Reference only, not built | Relaxed, fingers forward, no glow | Flat push (404.5 to 404.75), low until 405.5 | None | Ripple in the air | Throws enemies and objects back |
| Telekinesis (1, 2). Reference only, not built | Loose, palm down | Claw opens to pull. Open palm throws (432.5) | None | Object floats by the hand, air ripples | Catches and throws objects |
| Gravity Well (2, add-on). Reference only, not built | Holds a black shiny ball | Throw (508.0 to 508.25). Ball back at about 509.25 | Dark ball | Pulls everything to one point | Gathers enemies, and can be a trap |
| Lift, Bucking Bronco (Infinite). Reference only, not built | On the gun | Hand comes up, fingers spread, for about 0.5 s (551.25 to 551.75) | Skin cracks like stone | Ground bursts up in a line | Lifts enemies so they hang helpless |
| Water, Undertow (Infinite). Reference only, not built | On the gun | Push with open hand (585.75). Pull: hand held up as a claw for about 4 s (601.0 to 605.5) | Suckers and coral, water round the wrist | Wave outward, or a rope of water | Knocks enemies away, or drags them in |
| Aero Dash (2, multiplayer). Reference only, not built | Hand not shown | None seen | None | Mist and blurred view, about 0.5 s | Dash forward |
| Charge (Infinite). Reference only, not built | On the gun | Raised hook spins while held, then a rush of about 0.5 s (623.75) | Hook in the hand | Tunnel of white streaks, yellow cracks at the edges | Rush at an enemy and hit it |
| Bees, Insect Swarm (1, 2). Reference only, not built | Loose fist, back of the hand to the player | Both hands open upward (644.75 to 645.5) in game 1. One hand in game 2 | Swollen skin with holes. Honeycomb in game 2 | Yellow swarm that follows the target | Distracts and hurts |
| Helper, Summon Eleanor (2). Reference only, not built | Holds a smoking purple ball | Hand shown open (725.25), closes, ball back at 726.25 | Purple ball, rays for about 1.5 s | Purple cloud | Calls a helper |
| Crows (Infinite). Reference only, not built | On the gun | Open-hand throw. Trap: hand up for about 1.5 s (768.0 to 769.25) | Feathers and claws | Flock covers enemies | Distracts and hurts. Trap |
| Enrage (1), Hypnotize (2). Reference only, not built | Holds a red ball | Ball thrown at about 804.25, new one in hand by 805.0 | Red ball in the palm | Red cloud on the target | Target attacks others. Upgraded: fights for you |
| Hypnotize Big Daddy (1). Reference only, not built | Holds a green ball | Throw with a turned wrist (821.5), ball back at about 822.25 | Green, bark-like skin | Green cloud on the target | A big guard protects you |
| Possession (Infinite). Reference only, not built | On the gun | Hand opens at about 897.25 to 897.5 | Pale green glow | Green ghost flies to the target | Machines and people fight for you. Trap |
| Security Bullseye (1), Command (2). Reference only, not built | Holds a cyan ball | Throw (940.25), ball back at about 941.0 | Cyan ball, small sparks | Blue rings on the target | Security attacks the target. Upgraded: calls bots |
| Target Dummy (1), Decoy (2). Reference only, not built | Loose hand, fingers forward. A small wire shape in game 2 | Hand up and open, then a finger points (1020.5 to 1020.75) | Pale skin in game 1 | See-through copy of the player | Draws attacks. Upgraded: sends damage back |
| Scout (2). Reference only, not built | Hand turns see-through | Not shown clearly | Ghostly hand | Body stays behind, view glows | Look ahead as a ghost, and still use powers |
| Houdini (2, multiplayer). Reference only, not built | Hand not shown | Hand and gun leave (1095.5 to 1095.75) | Red mist | View loses color | Invisible for a short time |
| Peeping Tom (Infinite, add-on). Reference only, not built | On the gun | Hand comes up, back to the player (1110.75). Held up while the button is | Fingertips glow violet, then veins | White outlines through walls, violet view | See enemies through walls. Held: invisible |
| Cyclone Trap (1). Reference only, not built | One finger points up, small whirl round it | Finger flicks up and out (1131.5 to 1131.75), hand back at about 1132.75 | Small whirl on the finger | Green ring shows where it lands, then a flat white whirl | Throws enemies up. Mixes with other powers |
| Geyser Trap (2, multiplayer). Reference only, not built | Not read closely | Not read closely | Not read closely | Jet of water from the floor | Throws players up |
| Return to Sender (Infinite). Reference only, not built | On the gun | Open palm forward (1338.25 to 1338.5), closes at 1338.75 | None | Swirling cyan disc on the left, about 0.3 of the screen wide, for about 4.5 s | Blocks shots. Held: catches them and throws them back |
| Ironsides (Infinite, add-on). Reference only, not built | On the gun | Open palm (1365.0 to 1365.25). Held up while the button is | None | Blue ring low round the player, for about 2.5 s | Blocks shots. Held: turns them into ammo |

When one of these is wanted, watch its part of the video again at 10 to 15 frames a second first. Most of these rows
were read at 4.

## Check it worked

1. Record a cast at 60 fps and step through it. The hand is at its lowest at 0.1 s, or frame 6, and the bolt appears
   at 0.15 s plus the player's ping.
2. Take a picture at idle on a 16:9 window at field of view 70. The palm is within 0.03 of (0.24, 0.74), and no part of
   the hand or arm is above halfway or within 0.1 of the crosshair.
3. Hold the camera still at idle for 10 s. Count 7 glow rises, and no jumps in the hand.
4. Cast as often as the cooldown allows for 5 s. Count the flashes in any one second: never more than 3.
5. Turn on reduced motion and repeat. The hand rises and returns, and nothing floats or pulses.
6. Start a reload and an aim during idle. The left hand is on the gun again within 0.3 s.
7. Look from the side for flickering faces where strips, the ball, and the hand meet.
