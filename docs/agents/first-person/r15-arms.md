# First-person arms from the player's own avatar

Part of `first-person.md`. Read that first for what applies to every part.

The person rejected a made-up arm with a ball for a wrist, and asked for the real R15 arm and movement built on the
R15 rig. This is how our build does it (ours, tested 2026-12-29 with one player and one avatar). The code is `_Arm.luau`
in `GunClientService`, once the foundation branch is merged.

## Build the arm

1. Wait until `player:HasAppearanceLoaded()` is true, for 2 seconds at most. The avatar's parts are replaced when its
   appearance loads, so an earlier copy shows the grey default.
2. Clone `UpperArm`, `LowerArm`, and `Hand` of each side. Keep only `SurfaceAppearance` and `DataModelMesh` children. If a
   part is missing, use a block: 1 x 1.17 x 1, 1 x 1.05 x 1, and 1 x 0.3 x 1.
3. Set `LocalTransparencyModifier` to 0 on the copies. The camera hides the real arms, and a clone starts hidden.
4. Turn off `Anchored`, `CanCollide`, `CanQuery`, `CanTouch`, and `CastShadow`, and turn on `Massless`.
5. Scale all three so the shoulder to the hand is 1.05 studs. Then one set of poses fits every avatar.
6. Join them with `Motor6D`s at the rig's own points: `LeftShoulderRigAttachment`, `LeftElbowRigAttachment`, and
   `LeftWristRigAttachment` (and the `Right` ones). Use only the shoulder's height, not its sideways offset, or the elbow
   goes out of line.
7. Put them in a `Model` with a `Humanoid` whose `EvaluateStateMachine` is off, and copy in the `Shirt` and
   `BodyColors`. Clothes are drawn only on a model with a `Humanoid`. We haven't tested a shirt yet.

## Pose the arm

A pose is four values: `Shoulder`, `Hand`, and `Elbow` (the direction the elbow points) as `Vector3`s, and `Wrist` as a
`CFrame`. Code finds the elbow from the two arm lengths, `a` (upper) and `b` (lower), and the distance `d` from shoulder to hand:

- Keep `d` between `abs(a - b) + 0.05` and `(a + b) * 0.97`, so the arm never locks straight. When the hand is too far
  away, move the shoulder, since it's off screen.
- `along = (d^2 + a^2 - b^2) / (2 * d)` and `out = sqrt(a^2 - along^2)`. The elbow is at
  `shoulder + direction * along + elbowDirection * out`.

**Keep wrist bends small.** The hand and forearm are separate blocks, so a bend opens a notch between them:

| Bend | Result |
|---|---|
| 40 degrees | An obvious gap. Rejected |
| 12 degrees, seen side-on | A small notch |
| Up to 20 degrees, seen from behind the hand | No gap |
| 0 degrees side-on | No gap. Use this for the equip turn |

Get the movement from the elbow and from turning the whole arm, not from the wrist.

## Move the real body too

Other players see the character, so the throw also turns its joints: `LeftShoulder` 82 degrees, `LeftElbow` 10, and
`LeftWrist` 20.

- The joint can be an `AnimationConstraint` or a `Motor6D`, depending on the avatar. Both have `Transform`. Search for either.
- Look the joint up each frame, or again after the appearance loads. One saved at spawn may belong to a removed part.

## Check it worked

1. Compare `MeshId` and `Color` of each view arm part with the same part of the character. All must match.
2. Record the distance between `Part0.CFrame * C0` and `Part1.CFrame * C1` for all six joints through a full reload. Ours
   stayed at 0.000 studs.
3. Freeze each key pose and look at it. Screenshots take about 2.5 seconds each, too slow to catch a moving hand.
4. Aim and reload with the hand up. It must go down for both.
