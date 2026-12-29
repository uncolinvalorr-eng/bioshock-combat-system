# Combat animations

Part of `animation.md`. Read that first for what applies to every part.

## Combat animations (ours)

- **Three parts:** wind-up, strike, recovery. The strike is the fastest, only a few frames. The wind-up tells
  the opponent what's coming, so its length is a balance decision to agree with the person.
- **Pose with the whole body.** Power starts in the feet and hips, then the waist, shoulder, elbow, and wrist,
  each a few frames after the last. Bend the knees, twist the waist against the hips, and exaggerate more
  than feels natural.
- **Keep elbows and knees slightly bent**, even at full reach, and bend them only the way real ones go.
- **Hold the hit pose** for two or three frames so players can read it.
- **Mark the important moments** with animation events, such as the swing sound or a trail. Code listens with
  [`GetMarkerReachedSignal`](https://create.roblox.com/docs/animation/events). Whether a hit counts is still
  decided on the server, never by a client's marker.
- **Set the priority:** `Action` for attacks, so they play over walking, and `Idle` or `Movement` for the rest.
- Leave the legs without keys on attacks that can be used while running, so the run animation still shows.
- **Real timings to start from:** `combat.md` has the key frames of a three-hit sword combo and a hit reaction.
  In a combo, start each swing from the last pose of the one before.
- Look at it from the game's real camera and distance.

### Attack poses, step by step (ours)

At 30 frames a second, using swing 1 in `combat.md` (keys at 0, 3, 5, and 11). The angles are starting points.

1. **Frame 0, ready:** the last pose of the previous swing, or the idle.
2. **Frame 3, wind-up:** waist turned 30 to 45 degrees away from the target, elbow bent about 90, weight on the back
   foot, hips down 0.2 to 0.3 studs.
3. **Frame 5, strike:** waist turned 30 to 45 degrees past the target, arm out but elbow still bent 10 to 15,
   weight on the front foot. Put the `Hit` marker here.
4. **Frames 5 to 7:** hold, letting the arm drift 5 degrees further.
5. **Frame 11, recovery:** back to the idle, or into the next swing's first pose.

Slow in, fast through: wind-up keys ease out, and the two keys around the strike are close to Linear.
