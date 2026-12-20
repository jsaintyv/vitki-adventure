---
name: godot-chapter-level
description: Load when building or editing chapter level scenes (chapter1/chapter2/chapter3 .tscn) in the Vitki Adventure Godot 4 project (repo folder `orko-adventure`). Covers the TileMap `tile_data` Format 2 bit encoding, the chapter scene node structure, the reusable tile brushes (c1/c2) used for Chapter3, entity/exit placement conventions, and tooling gotchas for editing large .tscn files.
---

# Vitki Adventure — Godot chapter levels (repo folder: `orko-adventure`)

The game is **Vitki Adventure** (see `AGENTS.md` and `project.godot`
`config/name`); the Git repository folder is named `orko-adventure`.

Everything needed to construct a new chapter level (e.g. `scenes/chapter3.tscn`)
that follows the same design as `scenes/chapter2.tscn`, without re-deriving the
TileMap binary format.

## Project conventions (from AGENTS.md)

- Godot **4.8**, GL Compatibility renderer, GDScript. Main scene
  `res://scenes/main_menu.tscn`; autoload `Settings` (`scripts/settings.gd`).
- Scenes in `scenes/`, scripts in `scripts/`, names in **snake_case**.
- Music plays on the `Music` audio bus; volume is owned by the `Settings`
  autoload — never set bus volume directly in a scene.
- Menu flow: `main_menu.tscn` → `chapter1.tscn` (→ `chapter2.tscn` → ...).
- **Never `git commit` autonomously** — only when the user explicitly asks.
- Spell rules (one casted artifact at a time, `casted` node, despawn anim) are
  documented in `DOCS/spells.md` — keep in sync with `scripts/player.gd`.

## Chapter scene structure (template)

Root is a `Node2D` named `ChapterN`. Required children, in this style:

```
ChapterN (Node2D)
├── Parallax2D            scale (1.5,1.5)  ← changed from (0.5,0.5); scroll_scale (1.05,1.05), repeat_size (3695,0)
│   └── Sprite2D          texture = assets/parallaxBackground/forest.jpeg
├── LevelMenu             instance scenes/level_menu.tscn
├── GameManager           script scripts/game_manager.gd, unique_name_in_owner
├── Player                instance scenes/player.tscn, unique_name_in_owner, z_index=5,
│   │                     position (x, 69), collision_layer=3
│   └── Camera2D          position (1,0), zoom (2,2), limit_bottom = 162
├── TileMap               position (0,-3), tile_set, format = 2
│                         layer_0/name = "Background"  (decor, copy from chapter2)
│                         layer_1/name = "Mid"          (playable level)
├── KillZone              instance scenes/kill_zone.tscn
│   └── CollisionShape2D  position (-16,162), WorldBoundaryShape2D (floor = death)
├── flowers               Node (decor)
├── GameUX                instance scenes/game_ux.tscn, unique_name_in_owner
├── AllGolds              Node
│   ├── Label             hint text (use literal \n inside the quoted string)
│   ├── Gold, Gold2...    instance scenes/gold2.tscn
├── Music                 AudioStreamPlayer2D, stream music/No More Magic.mp3,
│                         autoplay, bus = &"Music", parameters/looping = true
├── enemies               Node2D
│   └── Orc, Orc2...      instance scenes/orc.tscn
└── Exit                  Area2D + CollisionShape2D (RectangleShape2D)  [optional]
```

`ext_resource` ids must be unique within the file. The TileMap uses
`format = 2` and a shared `TileSet` sub_resource with three atlas sources.

> Parallax2D `scale` is now **(1.5, 1.5)** in chapter2 (changed from the old
> `(0.5, 0.5)`); use `(1.5, 1.5)` for every new chapter so the background matches.

## TileMap `tile_data` — Format 2 bit encoding (the key fact)

Each cell is **3 int32** in the `PackedInt32Array`:

```
int0 = (x & 0xFFFF) | ((y & 0xFFFF) << 16)        # both coords packed in int0
int1 = (source & 0xFFFF) | ((atlas_x & 0xFFFF) << 16)
int2 = (atlas_y & 0xFFFF) | ((alt & 0xFFFF) << 16)
```

Decode (signed 16-bit fields):

```
x      = s16(int0 & 0xFFFF)
y      = s16(int0 >> 16)
source = int1 & 0xFFFF
atlas_x= s16(int1 >> 16)
atlas_y= int2 & 0xFFFF
alt    = s16(int2 >> 16)
```

Encode (use `| 0` to get 32-bit two's complement):

```js
const s16 = v => { v = ((v % 65536) + 65536) % 65536; return v >= 32768 ? v - 65536 : v; };
const enc0 = (x, y) => (((x & 0xFFFF) | ((y & 0xFFFF) << 16)) | 0);
const dec0 = c0 => [s16(c0 & 0xFFFF), s16((c0 >> 16) & 0xFFFF)];
```

- TileSet sources (order in the `TileSet`): **0 = plateform_tiles.png**,
  **1 = castle.png**, **2 = forest.png** (`assets/lands/`).
- A tile key in a `TileSetAtlasSource` is `atlas_x:atlas_y/alt`.
- **Always round-trip test** the encoder against an existing layer before
  trusting it: decode every cell of `chapter2` layer_1, re-encode, assert
  equality (this caught the correct packing: both coords live in `int0`).

## Reusable tile brushes (c1, c2 pairs) — as used to build Chapter3

`c1 = source | (atlas_x << 16)`, `c2 = atlas_y | (alt << 16)` (alt = 0 here).

Ground (source 2, forest), top row `c2=0`, bottom row `c2=1`, atlas_x cycles 0,1,2,3:

| atlas_x | c1 | top c2 | bottom c2 |
|---|---|---|---|
| 0 | 2 | 0 | 1 |
| 1 | 65538 | 0 | 1 |
| 2 | 131074 | 0 | 1 |
| 3 | 196610 | 0 | 1 |

Ground variant sections (source 2): atlas_x 28/29 → c1 `1835010`/`1900546`,
c2 `12`(top)/`13`(bottom); atlas_x 26..29 → c1 `1703938`/`1769474`/`1835010`/`1900546`,
c2 `14`(top)/`15`(bottom).

Wall (source 0, castle): atlas_x = 18 if x odd else 19 → c1 `1179648`(18)/`1245184`(19);
atlas_y = 14 if y odd else 15 → c2 `14`/`15`.

High platform (source 2): atlas_x cycles 12,13,14,15 → c1 `786434`/`851970`/`917506`/`983042`,
c2 `20`(top)/`21`(bottom).

Mid platform (source 0): atlas_x cycles 24,25 → c1 `1572864`/`1638400`, c2 `5`(top)/`6`(bottom);
right cap atlas_x 26 → c1 `1703936`, c2 `6`.

## Chapter3 level layout (reference, cell coords)

Ground top row `y=3`, bottom row `y=4`, x from `-10` to `60` (left wall occupies
x `-12..-11`, y `-3..4`). High platform x `20..45` at y `-8`/`-7`. Mid platform
x `-6..2` at y `-3`/`-2`. Right platform x `52..57` at y `-4`/`-3`.
Layer_0 "Background" kept identical to chapter2's.

## Entity placement conventions (world coords)

- Ground top row `y=3` → world top ≈ `3*32 - 3 = 93`. Player start y ≈ **69**
  (chapter3 used `(-150, 69)`).
- Golds on ground y ≈ **60**; gold on the high platform (top world ≈ `-259`)
  at y ≈ **-280** (chapter3: `(1024, -280)`).
- Orcs on ground y ≈ **88** (chapter3: x `500`, `900`, `1300`).
- Camera `limit_bottom = 162`, zoom `(2,2)`; KillZone `WorldBoundaryShape2D`
  at `(-16, 162)`.
- Exit: an `Area2D` aligned on the **exit tile `12:20` of source 0**
  (plateform_tiles.png, key `12:20/0`; encoded as c1 `786432`, c2 `20`). Find
  that tile's cell in the layer tile_data; its world pos = `(x*32, y*32)` +
  TileMap offset `(0,-3)`. chapter3: that tile is at cell `(88, 0)` → world
  `(2816, -3)`. The **effective zone = `Area2D.position` +
  `CollisionShape2D.position`** (chapter3: Area2D `(2010, 61)` + shape offset
  `(820, -85)` ≈ `(2830, -24)`, `RectangleShape2D` `48 x 96`) — it must cover the
  `12:20`/source-0 tile cell. Fallback if that tile is absent: place the exit
  just past the ground end (`max x cell * 32`; chapter3 ground ends at cell 60
  → world 1920). When placing in the editor, verify the shape overlaps the
  intended tile cell; if it lands off the TileMap, adjust the shape offset by
  hand (had to be fixed in chapter3).

## Exit alignment — always confirm with the user first

When this skill is invoked to build or edit a chapter and an exit must be
placed or moved, **ask the user before placing it** using `ask_user_question`,
e.g. "Aligner la zone de sortie sur la tuile `12:20` de la source 0
(plateform_tiles) ?" with options **Oui** / **Non**. Only align the exit
`Area2D` + `CollisionShape2D` on the cell of tile `12:20`/source 0 when the user
answers Oui; otherwise use the ground-end fallback rule above.

## Exit pattern (chapter chaining)

Create `scripts/exitChapterN.gd` (+ `.gd.uid` with a fresh `uid://...`) — all
exit scripts live in `scripts/`, never in `scenes/`:

```gdscript
extends Area2D

func _on_body_entered(body: Node2D) -> void:
	print("Enter exit")
	get_tree().change_scene_to_file("res://scenes/<next>.tscn")
```

Then in the scene: add an `ext_resource` for the script, a
`RectangleShape2D` sub_resource, and append:

```
[node name="Exit" type="Area2D" parent="." unique_id=...]
position = Vector2(2010, 61)
script = ExtResource("<id>")

[node name="CollisionShape2D" type="CollisionShape2D" parent="Exit" unique_id=...]
shape = SubResource("RectangleShape2D_<id>")

[connection signal="body_entered" from="Exit" to="Exit" method="_on_body_entered"]
```

Current chain (all in `scripts/`): `exitChapter1.gd` → `chapter2.tscn`,
`exitChapter2.gd` → `chapter3.tscn`, `exitChapter3.gd` → `main_menu.tscn`
(last chapter). The Area2D node can be named freely (chapter2 uses `Areas2D`).
When moving/adding an exit script, also update the `ext_resource` `path` in the
`.tscn` (keep the `uid` matching the `.gd.uid` file).

## Tooling gotchas when editing large .tscn files

- `tools.file_system.read_file` **truncates at ~28 KB** — chapter .tscn files are
  ~80 KB. Use `bash` with `grep`/`awk`/`sed`/`perl` to inspect or patch big lines
  (e.g. replace the whole `layer_1/tile_data = PackedInt32Array(...)` line via
  `awk` reading the new array from a file).
- `python3` is **not allowed**; use `run_typescript` (sandbox) or `awk`.
- `bash` on `/tmp` can be blocked by smart-approve — put temp files under
  `.godot/tmp/` inside the repo (`.godot/` is gitignored) and clean them up.
- In `.tscn`, a multi-line `Label.text` may be stored as real line breaks; a
  single-line string with `\n` uses literal backslash-n. Match the exact bytes
  (`sed -n 'Np' file | cat -A`) before editing.
- To verify a generated level: decode `layer_1` from the saved file, render it as
  ASCII (map source 0 → `W`, source 2 ground → `#`, source 2 platform → `p`),
  and check every used tile `src:ax:ay/alt` exists in the tileset sub_resources
  (`comm` between used keys and keys parsed from the `TileSetAtlasSource`
  blocks, with `LC_ALL=C sort`).
