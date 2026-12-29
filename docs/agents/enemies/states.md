# Enemy states and patrols

Part of `enemies.md`. Read that first for what applies to every part.

How to keep an enemy with several behaviors readable. Read it when an enemy does more than stand, chase, and swing, or needs a patrol. From
"How to make guard NPCs using a state machine" (Roblox Creators, April 2026). Values marked video are read from its code. The code here is
our typed version. It passed 12 checks outside Roblox. **The playable test uses plain
`if` branches instead**, with the states below and a `State` attribute, and works (Studio, one player, 2026-12-29). Start with that, and move to the machine when
the branches get hard to follow.

## The idea

- An enemy is always in exactly one **state**: patrolling, noticing, chasing, attacking, searching.
- A **transition** says: from these states, go to that one when this test is true.
- One small function runs on every tick. It takes the first transition that passes. If none does, it runs the state's own work.
- Everything the enemy remembers (target, timers, patrol point) is in one table, the **context**.

A new enemy is then a new list of transitions that reuses the same states. For an enemy with 3 states or fewer, plain `if` is shorter.

## The code

```lua
export type State<Context> = {
	Name: string,
	OnEnter: ((Context) -> ())?,
	OnStay: ((Context) -> ())?,
	OnExit: ((Context) -> ())?,
}
export type Transition<Context> = {
	From: { State<Context> },
	To: State<Context>,
	Test: (Context) -> boolean,
}
export type Machine<Context> = {
	Active: State<Context>,
	-- The first one that passes wins, so put the most urgent first.
	Transitions: { Transition<Context> },
	Context: Context,
}

local function tick<Context>(machine: Machine<Context>)
	const active = machine.Active
	const context = machine.Context
	for _, transition in machine.Transitions do
		if table.find(transition.From, active) and transition.Test(context) then
			if active.OnExit then
				active.OnExit(context)
			end
			machine.Active = transition.To
			if transition.To.OnEnter then
				transition.To.OnEnter(context)
			end
			return
		end
	end
	if active.OnStay then
		active.OnStay(context)
	end
end

-- The next patrol point: one step forward or back around the loop.
local function pickNextPoint(current: number, count: number): number
	const step = if math.random(2) == 1 then 1 else -1
	return (current - 1 + step) % count + 1
end
```

- **Start the first state yourself:** `tick` doesn't call `OnEnter` for the state the machine begins in.
- **Run it from the enemy's own loop** every 0.15 seconds, as `enemies.md` does. The video uses `RunService.Heartbeat`, 60 times a second. With
  `Heartbeat`, a state that waits, such as one calling `walkAsync` or `task.wait`, would run again before it had finished.
- Tests only look and answer. The video's `isPlayerNearby` also stores the target, which is the one exception worth keeping: it saves a second search.
- Set the model's `State` attribute in `tick` after a change, `model:SetAttribute("State", transition.To.Name)`. Clients can play the right sound and animation from
  it, and you can watch it in the Properties window.

## States for our enemy (ours)

In the order the transitions should be checked:

| From | To | When |
|---|---|---|
| Any living state | Stunned | It was parried or stunned (`enemies/bosses.md`) |
| Stunned | Chase | The stun time is over |
| Search | Chase | `findPlayerNear` returns someone. No second notice |
| Patrol, Idle | Notice | `findPlayerNear` returns someone |
| Patrol, Idle | Search | It lost health and has no target. It goes to where the nearest player within 120 studs is |
| Notice | Chase | 0.4 seconds have passed. Measured: about 0.56, because the loop checks every 0.15 |
| Chase | Attack | It has an attack turn, is in reach, and is at its spot (`enemies/spacing.md`) |
| Attack | Chase | The recovery is over |
| Chase | Search | It hasn't seen the target for 0.5 seconds, or the target died |
| Search | Patrol | 4 seconds have passed since it last saw them (playtest) |
| Patrol | Idle | It is within 3 studs of the patrol point |
| Idle | Patrol | 1 second has passed (video) |

- **Notice** is a short beat where it stops, turns, and makes one sound. The player learns they've been seen.
- **An enemy shot from beyond its sight must react.** Ours stood still until we added the health row above.
- `Attack` leaves only by its own timer or a stun, so a player who steps out of reach can't cancel a swing.
- **Stunned is set by the stun function, not by this loop.** The loop can still be waiting on an attack, and showed it 0.7 to 0.9 seconds late. See `combat/abilities.md`.
- Leaving Chase or Attack for anything but each other calls `leaveRing`.
- Death isn't a state: stop the loop on `Humanoid.Died`.

## Patrols

Idle pauses and tagged patrol points aren't in the playable test yet, so this section is untested.

- Put parts at the points and tag them, with a number attribute `Order` starting at 1. Read them once at the start, sorted by it.
- Pick the next point with `pickNextPoint`. Going to a neighbor on either side looks less mechanical than a fixed loop, and players
  can't memorize it (video).
- Walk there with `walkAsync` from `enemies/moving.md`. The video's plain `MoveTo` works only because its castle has a clear walkway between
  flags.
- Start each guard at a different point, and give each a different pause, `0.8 + 0.7 * math.random()` seconds (ours), so two never walk in step.

| Value | Video | Ours |
|---|---|---|
| Counts as at the point | 7 studs | 3, or it cuts corners in a corridor |
| Pause at a point | 1 second | 0.8 to 1.5 |
| Notices players at | 50 studs, through walls | 26, with sight |
| Attack reach | 10 studs, with a sword | 6.5 |
| Time between attacks | 1 second | 0.8 wind-up and 0.9 recovery |

## Problems in the video's version

- **Nothing leads out of Attack.** The guard chases the same player forever, and stands still once that player leaves the game.
- It takes the first player within 50 studs, not the closest, and doesn't check walls or health.
- All nine guards walk to the player's exact position, so they bunch up. In the test, that kills the player within seconds. Use the ring in `enemies/spacing.md`.

## Check it worked

- Compare with our times. Seen from 20 studs: notice after 0.12 seconds, chase at 0.68, first attack at 2.48. (These runs had a 0.6 second wind-up.) Shot from 33 studs: search 0.13 seconds later, chase after
  1.15, attack after 3.35.
- Watch the model's `State` attribute through one full round: Patrol, Idle, Patrol, Notice, Chase, Attack, Chase, Search, Patrol.
- Step in and out at the edge of its sight for 10 seconds. It must not play its notice sound more than once every 2 seconds.
- Leave the game while it's chasing. With a second player watching, it returns to its patrol.
- Let two guards patrol for 2 minutes. They shouldn't end up walking side by side.
