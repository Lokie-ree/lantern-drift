# CLAUDE.md — Lantern Drift

Tiny 2D Godot prototype. The design source of truth is `GAME_BRIEF.md`. Read it before changing gameplay.

## Engine & language
- **Godot 4.7.2, GDScript only.** Never use Godot 3 syntax:
  - `@export`, `@onready`, `@tool` (not `export`, `onready`, `tool`)
  - `CharacterBody2D` + `velocity` + `move_and_slide()` with no arguments (not `KinematicBody2D`)
  - `signal_name.connect(callable)` and `signal_name.emit()` (not `connect("sig", self, "fn")` or `emit_signal`)
  - `await` (not `yield`); `queue_redraw()` (not `update()`)
- Use static typing on variables, parameters, and return types (`var speed: float = 10.0`, `-> void`).
- If an expression's type can't be inferred (dynamic node access), use an explicit type instead of `:=`.

## Tuning rules
- Every gameplay number (speeds, radii, timers, drain amounts, colors) is an `@export` variable, grouped with `@export_group`. Don't hard-code magic numbers in logic.
- Give each export a `##` doc comment so it shows a tooltip in the Inspector.
- Change values in `main.tscn` or the Inspector. Change script defaults only when the new value should apply everywhere.

## Project conventions
- Scripts live in `scripts/`. The single scene is `main.tscn`.
- Levels are `Levels/LevelN` nodes in `main.tscn` (script `level.gd`), each with `PlayerStart`, `Walls`, `Shards`, `Exit`, and `Shadows`. They're stacked 1800 px apart vertically so they don't overlap in the editor. At runtime `main.gd` keeps only the level in `level_index` (a static var, so it survives a scene reload) and frees the rest.
- Graybox visuals only: shapes drawn with `_draw()`. No imported art yet.
- Scripts use `@tool` so shapes appear in the editor. Wrap all gameplay logic in `if Engine.is_editor_hint(): return`.
- Collision shapes are created in code from the exported `size`, so visuals and hitboxes never drift apart.
- Never edit the `.godot/` folder.

## Verification (required after every change)
Run from the project folder (adjust the Godot path if needed):

```
"C:\Tools\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . --quit
```

For a runtime smoke test that runs about 2 seconds of gameplay logic:

```
"C:\Tools\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . --quit-after 120
```

A change counts as done only when the output has **no** `SCRIPT ERROR`, `Parse Error`, or `ERROR:` lines. If any appear, fix them and run again before reporting back.
