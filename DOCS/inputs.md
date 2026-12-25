# Inputs

Game controls are driven by **custom input actions** registered at runtime by
the `Settings` autoload (`scripts/settings.gd`, `setup_input_actions()`):

| Action         | Keyboard keys        | On-screen button          |
|----------------|----------------------|---------------------------|
| `move_left`    | A, Left arrow        | Left (bottom left)        |
| `move_right`   | D, Right arrow       | Right (bottom left)       |
| `jump`         | Space, W, Up arrow   | Jump (bottom right)       |
| `cast_spell`   | E                    | screen tap / left click   |
| `switch_spell` | T                    | Spell (bottom right)      |

On PC, the **mouse wheel up/down** and **middle click** also switch the current
spell; they are handled directly in `player.gd` `_unhandled_input` (wheel ticks
leave an InputMap action "pressed", so they cannot live in the action itself).

## Spell selection model

The player has a **currently selected spell** (`GameManager.current_spell`,
a `Settings.Spell` enum: `CRATE` or `FIREBALL`). `switch_spell` (key T or the
Spell button, plus mouse wheel / middle click on PC) toggles
between the two; the current spell is shown in the `SpellLabel` of the HUD.
`cast_spell` (key E) casts the selected spell toward the mouse cursor; a
**tap or left click on the game screen** casts the selected spell toward the
tap/click position (`player.gd` `_unhandled_input`). Crates spawn 40 px from
the player in the cast direction; fireballs fly toward it.

## On-screen touch controls

`scenes/game_ux.tscn` contains a `TouchControls` layer with move left/right
buttons on the bottom left and spell/jump buttons on the bottom right. The
buttons feed the input actions above via `Input.action_press` /
`Input.action_release` (`scripts/game_ux.gd`), so keyboard and touch share
the same code path in `player.gd`.

Visibility is controlled by the **Touch controls** setting in
`scenes/settings_menu.tscn` (Auto / Always / Never), persisted by the
`Settings` autoload in `user://settings.cfg` (`controls_display`):

- **Auto** (default): shown only on mobile devices or touchscreens
  (`OS.has_feature("mobile")` or `DisplayServer.FEATURE_TOUCHSCREEN`).
- **Always**: force-display the button controller.
- **Never**: hide it.
