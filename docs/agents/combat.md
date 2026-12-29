# Combat

How melee combat should feel and how to build it. Read it before making or changing an attack, a hit, or
knockback. Animation methods are in `animation.md`, and hit effects are in `vfx.md`.

**This game is first person.** Attacks go where the camera looks, and each one needs a first-person animation and a
body animation with the same timing. `first-person.md` covers the arms and the feedback the attacker sees.

The feel and the numbers come from one tutorial: a three-hit sword combo on an R6 character. Its code isn't
safe for a multiplayer game, so the build section is our own design. Only the enemy attack marked "playtest" is tested here. Treat
the numbers as a starting point and agree on the final ones with the person. Points marked "(ours)" are our
own advice. Guns are in `guns.md`. Enemies that notice and chase are in `enemies.md`.

## Parts in their own files

Read only the ones the task needs.

| File | Read it when |
|---|---|
| `combat/building.md` | Writing the code for an attack, an enemy swing, hits, or knockback |
| `combat/abilities.md` | Adding a power, or anything with energy, a cooldown, or a stun |
| `combat/block-and-parry.md` | Adding a block or a parry, for players or enemies |
| `combat/dash.md` | Adding a dash or a dodge, or anything else that throws the player sideways |
| `combat/hit-stop-and-shake.md` | Making a hit feel heavy, or shaking the camera for a hit, slam, or explosion |

## What makes a hit feel good

All of these start on the same moment, when the blade lands:

1. The target snaps into a hit reaction.
2. The target is pushed back.
3. Blood or sparks burst, plus one slash mark.
4. A hit sound plays. The swing has its own, separate sound that plays even on a miss.

The attacker also steps forward a little on each swing, which keeps them in range for the next hit.

## The combo

Times are in seconds. The tutorial's animations run at 30 frames a second.

| | Swing 1 | Swing 2 | Finisher |
|---|---|---|---|
| Motion | Across the body | Back the other way | Overhead, straight down |
| Keys at frame | 0, 3, 5, 11 | 0, 3, 6, 9, 13 | 0, 3, 7, 9, 16 |
| Animation length | 0.37 | 0.43 | 0.53 |
| Damage dealt | 5 | 5 | 5 |
| Wait before the next swing | 0.3 | 0.3 | 1 |
| Knockback speed, studs a second | 10 | 10 | 40 |

- **Start each swing where the last one ended.** Copy the end pose into the first frame of the next animation,
  so the combo flows.
- **Make the finisher different:** another direction, a stronger push, and a long wait after it. The wait gives
  the target a chance to answer.
- **Damage waits for the blade.** The tutorial waits 0.15 seconds after the click. Take the time from the
  strike frame of each animation instead of one number for all three (ours).
- **Each push lasts 0.2 seconds**, sideways only. The attacker's step forward is 7 studs a second.
- **Hit reaction:** keys at frames 0, 4, 6, and 12. Throw the torso and head back, spread the arms and legs,
  then return to normal. Exaggerate it, because it only shows for a moment.
- **Reset the combo** when the player stops attacking for about a second (ours). The tutorial never does, so
  a finisher can come out as the first hit of the next fight.
- **Remember one early click** and use it when the wait ends (ours). Otherwise fast clicks feel ignored.

## Mistakes in the tutorial to avoid

| The tutorial | Problem | Do this |
|---|---|---|
| Server trusts every "I swung" message | A cheater can send hundreds a second | Server checks cooldown, weapon, and state |
| Player's game says it's the last hit | Every hit can be a finisher | Server counts the combo |
| Hit box centered on the attacker | Hits people behind them | Put the box in front |
| "9, 9, 9" added on both sides | The box is really 18 studs wide | Set the full size, sized to the weapon |
| Push uses the way the target faces | From behind, it pulls them closer | Push from attacker to target |
| Takes the first part found | Hits a random person in the box | Collect each character once, then choose |
| No wall check | Hits through walls | Raycast from attacker to target |
| Compares names to skip yourself | An NPC can share a player's name | Compare the character itself |
| Swing sound plays only for the attacker | Nobody else hears it | Play it on every client, from the character |
| `FindPartsInRegion3`, `BodyVelocity`, `Humanoid:LoadAnimation` | Deprecated by Roblox | See `combat/building.md` |

## Checking it

- Look up, down, and at the floor while attacking. Hits should match what the middle of the screen shows.
- Attack from behind, from the side, through a wall, and with several targets in the box.
- Spam clicks, swap weapons mid-swing, and die mid-swing.
- Watch from a second player's screen: swing, reaction, push, and sounds should all show there.
- Test with added network delay. Hits should still feel fair to both players.
