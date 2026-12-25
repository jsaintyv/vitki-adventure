# Boss 1

The boss has **9 hit points**. Each time it loses a hit point, its behavior becomes more aggressive.

## AI

The boss is driven by a **state machine**. The state changes every time `state_timer` fires. The duration of `state_timer` depends on the boss's remaining life: the lower its health, the faster it changes state.

**Direction:** the boss always moves toward the player. This direction is recomputed each time `state_timer` fires.

### State machine — main loop

1. **Idle** — animation: `boss_animated.default`
2. **WalkToPlayer** — walk toward the player — animation: `boss_animated.walk`
3. **If near the player** — animation: `boss_animated.attack`
4. **WalkToPlayer** — walk toward the player — animation: `boss_animated.walk`
5. **If near the player** — animation: `boss_animated.attack`

### When the boss takes damage

- Play animation: `boss_animated.damage`

### After taking damage

1. Hide `boss_animated`
2. Show `rage_animated` and play its animation
3. Once the `rage_animated` animation is finished:
   - Hide `rage_animated`
   - Show `boss_animated`
4. Return to the main loop

## Kill zone

| Condition | Collision shapes enabled |
|---|---|
| Boss moves left | `kz_collisiion_left` |
| Boss moves left and attacks | `kz_collisiion_left` (whole animation) + `hit_kill_zone_left` (frames 5 and 6 only) |
| Boss moves right | `kz_collisiion_right` |
| Boss moves right and attacks | `kz_collisiion_right` (whole animation) + `hit_kill_zone_right` (frames 5 and 6 only) |

The `hit_kill_zone_*` shapes are toggled on `BossAnimated.frame_changed` and are only enabled while the `attack` animation is on frame 5 or 6. `AttackSound` plays when frame 5 is reached. On frames 5-6 the player's camera shakes, and on frame 5 a `manaDropable.tscn` is dropped from above the boss (`MANA_DROP_HEIGHT`).

## Death

At 0 HP the boss plays `boss_animated.dead`, disables its own collision and all kill zones, drops `key.tscn` at its position, and is freed when the animation ends.

## Implementation (`scripts/boss1.gd`)

### Constants

| Constant | Value | Role |
|---|---|---|
| `SPEED` | 60 | Horizontal walk speed |
| `MAX_LIFE` | 9 | Hit points at spawn |
| `ATTACK_RANGE` | 100.0 | Distance to the player below which the boss attacks |
| `STATE_TIME_MAX` | 2.0 | `state_timer` duration at full life |
| `STATE_TIME_MIN` | 0.4 | `state_timer` duration at 1 HP |
| `KEY_SCENE` | `preload("res://scenes/key.tscn")` | Item dropped on death |
| `MANA_SCENE` | `preload("res://scenes/manaDropable.tscn")` | Mana dropped from the ceiling on attack frame 5 |
| `MANA_DROP_HEIGHT` | 150.0 | Height above the boss where the mana spawns |
| `CAMERA_SHAKE_STRENGTH` | 8.0 | Max camera offset during the shake |

### Variables

| Variable | Role |
|---|---|
| `life` | Remaining hit points (starts at `MAX_LIFE`) |
| `direction` | `-1` (left) or `1` (right), recomputed toward the player on each `state_timer` tick |
| `killed` | True once the boss is dead |
| `state` | Current state of the `State` enum |
| `player` | Reference to the `Player` node, looked up lazily by name |

### States (`enum State`)

| State | Behavior |
|---|---|
| `IDLE` | Plays `default`, no movement. Entered at spawn and after an attack |
| `WALK` | Moves toward the player at `SPEED`, plays `walk`, enables the side kill zone |
| `ATTACK` | Plays `attack` once, enables the side kill zone + hit kill zone on frames 5-6, plays `AttackSound` on frame 5; back to `IDLE` when the animation ends |
| `DAMAGE` | Plays `damage` after a hit; boss is invulnerable during `DAMAGE`/`RAGE` |
| `RAGE` | `boss_animated` hidden, `rage_animated` shown and played once with `RageSound`; back to `IDLE` when it ends |
| `DEAD` | Plays `dead`, drops the key, freed when the animation ends |

### Logic flow

- `_ready()` — starts `state_timer` (repeating), connects `animation_finished` signals, makes the rage animation non-looping so its finish can be detected, disables all kill zones.
- `_on_state_timer_timeout()` — main loop tick: updates `direction` toward the player, then `ATTACK` if within `ATTACK_RANGE`, otherwise `WALK`.
- `setKilled()` / `take_damage(amount)` — damage entry point (`setKilled` is the interface used by `fireball.gd`, one fireball = 1 damage). Decrements `life`, plays `damage`; at 0 HP calls `_die()`.
- `_state_time_for_life()` — `lerp(STATE_TIME_MIN, STATE_TIME_MAX, life / MAX_LIFE)`, applied to `state_timer.wait_time` after each rage, so the boss reacts faster as its life drops.
- `_update_kill_zones()` — disables all four kill zone shapes, then re-enables them according to the table above based on `state` and `direction`.
- `_find_player()` — finds the node named `Player` in the current scene (falls back to the tree root), called lazily so scene load order does not matter.
