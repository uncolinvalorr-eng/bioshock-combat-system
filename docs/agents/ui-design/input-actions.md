# One action, every input

Part of `ui-design.md`. Read that first for what applies to every part. Button sizes and places are in `touch-buttons.md`.

From BrawlDev's "Mobile Buttons & Context Input" (Roblox Advanced Scripting #14, December 2023), checked against Roblox's docs on
2026-12-29. The code below is ours. It passed the type checker and **hasn't been run in Studio**.

## Don't use ContextActionService

The video is built on `ContextActionService:BindAction`. Roblox's reference now says it isn't recommended for new work and is planned for
deprecation, and points to the **Input Action System**. This game uses neither: each system listens to `UserInputService`, and
`TouchControlsSystem` calls the same functions. Keep that for existing controls. Ask the person before moving them all over.

Its automatic phone buttons don't suit this game either:

- The first one appears on top of the jump button (seen in the video at 22:38).
- There can be at most 7 (Roblox).
- The round background can't be replaced: Roblox swaps its picture on every press and release (shown at 27:33).

## What to keep from it

1. **A control exists only while it can do something.** The video turns a key on in `Tool.Equipped` and off in `Tool.Unequipped`. On a phone this
   also frees space: a weapon with no ammo needs no Reload button.
2. **One action, several inputs.** Keyboard, gamepad, and touch all reach one function, so there is one set of rules.
3. **Act on the press, and handle the end.** Check for `Begin`. A held action also has to stop on `End` and on `Cancel`, which Roblox sends when the
   action is turned off mid-press. The video handles only `Begin`, so copying it for Fire would leave the gun firing.

## Where the video is wrong

| It says | Roblox's docs say |
|---|---|
| Priority goes from 0 to 100 | Any whole number. `Low` is 1000, `Medium` 2000, `High` 3000 |
| Plain `BindAction` has the highest priority, "like 100" | It uses 2000. It beat his 0 and 1 only because those are lower |
| Two actions without a priority are both bound to the key (it doesn't say which runs) | The one bound last runs. The other runs only if the first returns `Enum.ContextActionResult.Pass` |

## The Input Action System

| Object | Job |
|---|---|
| `InputContext` | A group of actions. Turn the group on and off with `Enabled` |
| `InputAction` | One thing the player can do, such as Reload. Fires `Pressed` and `Released` |
| `InputBinding` | One way to do it: a `KeyCode`, or a `UIButton` for touch. Put several in one action |

- With `Sink` on, a context keeps its keys from contexts with a lower `Priority`. Contexts with the same priority still get them.
- `UIButton` takes a `GuiButton`. Our touch buttons are `Frame`s with `Active = false`, so the finger on Fire can also turn the camera. Test that a
  bound `GuiButton` still allows that before using one for Fire.

```lua
local function addBinding(action: InputAction, keyCode: Enum.KeyCode)
	const binding = Instance.new("InputBinding")
	binding.KeyCode = keyCode
	binding.Parent = action
end

local function newReloadContext(parent: Instance, reload: () -> ()): InputContext
	const context = Instance.new("InputContext")
	context.Name = "Gun"
	const action = Instance.new("InputAction")
	action.Name = "Reload"
	action.Type = Enum.InputActionType.Bool
	addBinding(action, Enum.KeyCode.R)
	addBinding(action, Enum.KeyCode.ButtonX)
	action.Pressed:Connect(reload)
	action.Parent = context
	context.Parent = parent
	return context
end
```

Set `context.Enabled = false` while the player holds a weapon that can't reload.

## Check it worked

1. Press the key, then the gamepad button. Each press runs the action once.
2. Turn the context off and press again. Nothing happens.
3. Hold a held action, turn its context off, and let go. The action must have stopped.
