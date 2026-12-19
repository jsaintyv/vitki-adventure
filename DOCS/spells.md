# Spells

## Rule: one casted artifact at a time

The player can only have **one casted crate** active at any moment. When the
player casts a new crate (key **T**), any previously casted crate is despawned.

### How it works

- All casted crates (and future magic artifacts) are stored as children of a
  dedicated node named **`casted`** in the current level.
- Before spawning a new crate, the game counts the instances under `casted`.
  If any exist, each one is despawned.
- Despawning plays the crate's **`casting`** animation (once, no loop) and
  frees the crate when the animation finishes — while the new crate appears
  at the same time.
- The new crate's normal sprite is hidden at spawn and revealed when its
  `casting` animation reaches the **2nd frame**.

### Implementation notes

- `scripts/player.gd` — `spawn_crate()`, `despawn_crate()`, `get_casted_node()`.
- `scenes/crate.tscn` — contains the `Casting` AnimatedSprite2D (hidden by
  default) with the `casting` animation.

## Fireball (key E)

Pressing **E** launches a fireball from the player toward the mouse cursor.

### How it works

- The fireball travels in a straight line at `SPEED` in the direction of
  `get_global_mouse_position()` and is rotated to face that direction.
- It is spawned 40 px away from the player and added directly to the current
  level (not under `casted`, so casting a crate does not despawn fireballs,
  and multiple fireballs can be active at once).
- On contact (`Area2D.body_entered`), the fireball is destroyed. If the body
  is an enemy `CharacterBody2D` (anything but the `Player`), it is killed via
  `setKilled()` when available, otherwise freed.
- The fireball also despawns after `MAX_LIFETIME` seconds (3 s).
- Chapter 2 trap: if the fireball hits the body owning a `CuteRopeDetection`
  shape (`Trap/HookRope`), the `Trap/Hook/WeightBoulder` RigidBody2D is
  unfreezed (`freeze = false`, `sleeping = false`). The `Trap/Hook/PinJoint2D`
  is kept on purpose: the boulder then swings from the hook like a pendulum.

### Implementation notes

- `scripts/player.gd` — `spawn_fireball()`, edge-detected on `KEY_E`.
- `scripts/fireball.gd` — movement, rotation, lifetime timer, hit handling.
- `scenes/fireball.tscn` — Node2D root with `FireballSprite` and `Area2D`.
