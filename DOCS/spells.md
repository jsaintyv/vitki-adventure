# Spells

## Mana: every spell costs 1 mana point

Casting a spell (the selected spell, cast with **E** or a screen tap — see
`DOCS/inputs.md`) consumes **1 mana point**. The
player can hold at most **7 mana** (starts with **3**) and must collect mana
pickups to cast spells. When mana reaches **0**, spells can no longer be cast
until the player picks up more mana.

### How it works

- The mana counter lives in the **GameManager** (`var mana = 3`).
- `dec_mana()` decrements mana (floored at 0) and refreshes the HUD; it is
  called once per cast — in `spawn_crate()` and at the top of
  `spawn_fireball()`.
- Both cast paths in `player.gd` (`cast_selected_spell`) are guarded by
  `game_manager.mana > 0`, so with 0 mana the cast does nothing (no crate, no
  fireball).
- `add_mana()` increments mana (capped at **7**) and refreshes the HUD.
- Mana pickups are `Area2D` nodes (`scenes/mana.tscn`): on `body_entered`, if
  the sprite is still visible, they call `add_mana()`, play a pickup sound,
  hide the sprite, and free themselves when the sound finishes.
- HUD: the `ManaSphere` AnimatedSprite2D in `GameUX` plays the animation
  `"load" + str(mana)` (`load0` … `load7`), so the sphere visually empties and
  fills with the counter.
- **Persistence between chapters**: the GameManager is recreated on every scene
  change, so the mana level is stored in the `Settings` autoload
  (`saved_mana`). Only `save_mana()` writes it — called by each exit zone
  (`exitChapter1/2/3.gd`) **before** `change_scene_to_file` — and
  `GameManager._ready()` restores it, so the player enters a chapter with the
  mana they had when leaving the previous one. Starting chapter 1 from the
  main menu resets `Settings.saved_mana` to 3 (new run). `updateMana()` only
  refreshes the HUD, it never saves.
- **Death resets mana to the level-entry value**: `kill_zone.gd` reloads the
  current scene on death, and since nothing writes `saved_mana` during a run,
  the reload restores the mana the player had when entering the level —
  collecting mana then dying does not accumulate.
- `GameManager._ready()` restores mana then calls `updateMana()` via
  `call_deferred`, because GameManager precedes GameUX in the scene tree and
  the `ManaSphere` HUD is not ready yet at `_ready()` time.

### Implementation notes

- `scripts/game_manager.gd` — `mana`, `add_mana()`, `dec_mana()`, `updateMana()`, `_ready()` restore.
- `scripts/settings.gd` — autoload holding `saved_mana` across chapter transitions.
- `scripts/exitChapter1/2/3.gd` — `save_mana()` before each `change_scene_to_file`.
- `scripts/main_menu.gd` — resets `saved_mana = 3` when starting chapter 1.
- `scripts/kill_zone.gd` — reloads the scene on death, which restores the entry mana.
- `scripts/player.gd` — `cast_selected_spell()` guards on `mana > 0`, `dec_mana()` calls.
- `scripts/mana.gd` — pickup on `body_entered`, sound, `queue_free()`.
- `scenes/mana.tscn` — Mana Area2D (circle shape, animated sprite, pickup sound).
- `scenes/game_ux.tscn` — `ManaSphere` AnimatedSprite2D with `load0`–`load7`.

## Rule: one casted artifact at a time

The player can only have **one casted crate** active at any moment. When the
player casts a new crate (selected spell = crate, cast with **E** or a screen
tap), any previously casted crate is despawned.

### How it works

- All casted crates (and future magic artifacts) are stored as children of a
  dedicated node named **`casted`** in the current level.
- Before spawning a new crate, the game despawns every instance under `casted`.
- The crate spawns 40 px from the player in the cast direction (toward the
  mouse cursor for key **E**, toward the tap/click position on touch).
- Despawning plays the crate's **`casting`** animation (once, no loop) and
  frees the crate when the animation finishes — while the new crate appears
  at the same time.
- The new crate's normal sprite is hidden at spawn and revealed when its
  `casting` animation reaches the **2nd frame**.

### Implementation notes

- `scripts/player.gd` — `spawn_crate(dir)`, `despawn_crate()`, `get_casted_node()`.
- `scenes/crate.tscn` — contains the `Casting` AnimatedSprite2D (hidden by
  default) with the `casting` animation.

## Fireball

Casting with the fireball selected (key **E** or a screen tap) launches a
fireball from the player toward the cast target (mouse cursor or tap position).

### How it works

- The fireball travels in a straight line at `SPEED` in the cast direction
  (toward the mouse cursor or tap position) and is rotated to face that direction.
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

- `scripts/player.gd` — `spawn_fireball(dir)`, cast via `cast_selected_spell()` (edge-detected `cast_spell` action / screen tap).
- `scripts/fireball.gd` — movement, rotation, lifetime timer, hit handling.
- `scenes/fireball.tscn` — Node2D root with `FireballSprite` and `Area2D`.
