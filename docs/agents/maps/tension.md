# Making a place feel tense

Part of `maps.md`. Read that first for what applies to every part.

Unease that lasts, without relying on jump scares. From World of Level Design's video on horror in Alan Wake (labeled video), which gives three
principles and no settings. All numbers are ours and untested.

**Jump scares wear out** (video): a few work, then they feel cheap. Use 1 per level at most, and none in a team match.

## The three principles

| Principle | In the video | For us |
|---|---|---|
| **Alone** | Empty, far-off places, at night, in fog or rain | A drowned city: no other people, sea dark beyond the windows, 1 or 2 traces of someone who just left per room |
| **Contrast** | The same diner is warm and friendly, then its hallway goes quiet and dark | Warm, dry spawn foyer; colder, wetter, and quieter toward the pump rooms |
| **The unknown** | Shapes on the path that vanish; a storm explained only at the end; horror films that hide the monster for half the film | Something large passes a window, never seen whole. Hint 3 times before showing anything |

## Going from calm to tense

The video's diner hallway changes in this order. Do it over 20 to 30 studs of walking, about 2 seconds:

1. **Sound first:** fade the room's bed to a third of its `Volume` over 1.5 seconds, and leave one small sound, such as a drip.
2. **Light:** from `Brightness` 0.6 to 0.3, and from warm rgb(255, 214, 160) to cool rgb(190, 215, 235).
3. **Shape:** ceiling 17 down to 9 studs, or a hall 8 wide.
4. **Then nothing happens,** at least 2 times out of 3.

**Calm has to come first, and last longer.** 2 minutes of calm or exploring for each 30 seconds of tension in a story level.

## Dark, but still readable

Seen in the video's pictures, not said in it. The scenes are dark in the foreground, but most keep one of these:

- **A pale background.** Fog behind the trees and the bridge is lighter than they are, so they show as dark shapes (5:25, 7:22).
- **One bright spot at the end of the path:** a lit tunnel end (5:12, 8:27) or a street lamp (0:39). It shows where to go.
- **One small warm or red light** in a blue-gray scene (7:35).

For us: in a dark room, put the brightest lamp at the exit, at least twice the `Brightness` of the others (ours, untested).

## In the team map

- Tension is for looks and sound only. **Players must always be visible:** a character against any wall keeps the gray difference of 60 from
  `color.md`, and no spot a player can stand in gets less than 0.3 `Brightness`.
- No fog under 160 studs, our longest view, and no shapes that look like players.
- Things outside the windows are the best place for the unknown, since nobody shoots there. Move them at 5 to 10 studs a second, every 60 to
  120 seconds.

Many Roblox players are children. Blood, gore, and strong scares change the age label an experience gets, so check the content maturity
questionnaire in the Creator Dashboard before adding any.

## Check it worked

- Someone walks through with sound on and says where they slowed down. It's where step 1 happens.
- Mute it and walk again. If it feels the same, the sound isn't doing its job.
- In a team match nobody says "I couldn't see them".
