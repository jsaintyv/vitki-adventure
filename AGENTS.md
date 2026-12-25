# AGENTS.md — Vitki Adventure

## Project overview

Vitki Adventure is a simple 2D platformer built with **Godot 4.8** (GL Compatibility renderer, GDScript). Most art assets come from https://opengameart.org/.

## Repository layout

- `project.godot` — Godot project config. Main scene: `res://scenes/main_menu.tscn`. Autoload: `Settings` (`scripts/settings.gd`).
- `scenes/` — Godot scenes (`.tscn`): `main_menu.tscn` (home screen), `settings_menu.tscn` (music volume), `level_1.tscn` (first level), plus entity scenes (`player`, `slime`, `gold2`, `flower`, `kill_zone`, `game_ux`).
- `scripts/` — GDScript files (`.gd`), one per scene where applicable.
- `assets/` — sprites and tilesets (`characters/`, `lands/`, `items/`).
- `music/`, `sound/` — audio files. Music plays on the `Music` audio bus (see `default_bus_layout.tres`).
- `build/` — export builds.

## Conventions

- Game title is **Vitki Adventure** (also set in `project.godot` `config/name`).
- Scenes live in `scenes/`, scripts in `scripts/`; scene/script names use snake_case.
- Music volume is persisted by the `Settings` autoload in `user://settings.cfg` and applied to the `Music` bus — do not set bus volume directly elsewhere.
- Menu flow: `main_menu.tscn` → `level_1.tscn` (Chapter 1) or `settings_menu.tscn` (Settings, with a Back button to the main menu).
- Never run `git commit` autonomously — only commit when the user explicitly asks.
- Spell rules (one casted artifact at a time, `casted` node, despawn animation) are documented in `DOCS/spells.md` — keep it in sync with `scripts/player.gd`.

## DOCS

- `DOCS/inputs.md` describe how inputs are handled
- `DOCS/spells.md` describe how spells are handled
- `DOCS/bosss1.md` describe how boss1 is scripted

## Running

Open the project folder in the Godot 4.8 editor and press Run (main scene is the home screen). No build step is required for development.

## Godot binary

Godot is available as alias or with GODOT_HOME environment variable.