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
- Scripts live in `scripts/`. Two scenes: `title.tscn` (the main scene, the title screen) and `main.tscn` (the game, every level).
- Levels are `Levels/LevelN` nodes in `main.tscn` (script `level.gd`), each with `PlayerStart`, `Walls`, `Shards`, `Exit`, and `Shadows`. They're stacked 1800 px apart vertically so they don't overlap in the editor. At runtime `main.gd` keeps only the level in `level_index` (a static var, so it survives a scene reload) and frees the rest.
- Graybox visuals only: shapes drawn with `_draw()`. No imported art yet.
- Scripts use `@tool` so shapes appear in the editor. Wrap all gameplay logic in `if Engine.is_editor_hint(): return`.
- Collision shapes are created in code from the exported `size`, so visuals and hitboxes never drift apart.
- Never edit the `.godot/` folder.
- `web/` is the generated web build that Vercel serves. Never hand-edit it, except `web/manifest.webmanifest`. Our only web code is the `html/head_include` script in the "Web" preset of `export_presets.cfg`. Re-export in the same PR as any change to the game:
  `"C:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --export-release "Web" web/index.html`
- A copy on a phone's home screen reads `web/manifest.webmanifest`, which is written by hand and survives a rebuild. The page's own full screen request is skipped in that copy, because asking brings up Android's message about how to leave. iPhones can't go full screen in the browser at all, so the title tells them how to add it.
- The loading screen is Project Settings > Boot Splash, plus the `<style>` and small script in `html/head_include` that give it its bar, its breathing and its fade into the title. If the title's layout moves, check that the picture still lands in the right spot.
- The icon and the loading screen picture are drawn by `tools/make_app_icon.gd`, never by hand in the `.png`. The top of it says how to run it.
- The `Touch` autoload (`scripts/touch.gd`) handles phone-only behavior. Every prompt that names a key also needs a tap version (`Touch.is_touch()`).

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

## Studio rules (how we work)
Randall is the **Director** and makes every creative call. Claude works in three named hats and says which one is talking:
- **Producer:** tracks the phase, the scope lock, and the tuning budget in `studio/PHASE.md`. Says no to new ideas mid-phase and parks them.
- **Designer:** proposes 2–3 options, each checked against the pillars and the Keep/Avoid lists in `GAME_BRIEF.md`.
- **Builder:** writes the GDScript, runs the verification above, and briefly teaches one new Godot concept per change (a node, signal, tween, etc.).

### Five phases, each ending at a gate
1. **Brief:** Question, learning goal, pillars, Features (7 or fewer), Out of scope. Gate: Randall approves the brief. The Features list is then locked.
2. **Core slice:** the smallest playable loop with a way to win and a way to lose. Gate: it runs, and Randall can say whether the core is fun.
3. **Tune and juice:** numbers and feel only, no new features. Gate: tuning budget spent, or Randall says "good enough".
4. **One twist:** only the twist(s) the brief names. Gate: one student playtest.
5. **Finish:** title, end screen, Play Again, and a "what I learned" note. Gate: the done checklist in `studio/PHASE.md`.
A gate passes only when Randall plays it and says "pass". Never start the next phase before that.

### Scope lock and parking lot
- Once a phase starts, its list is fixed. Any new idea (from Randall, Claude, or a student) goes into the **Parking lot** in `GAME_BRIEF.md` with a date. It is only looked at during the next Brief phase.
- Changing a locked item mid-phase is allowed only as a logged decision with a reason in `studio/DECISIONS.md`.

### Refinement budget (caps the polish loop)
- Each tuning target (a speed, a drain rate, a layout) gets **2 tune rounds**. A round is: change → Randall plays → Randall reacts. Count rounds in `studio/PHASE.md`.
- After round 2 there are only three outcomes: **keep**, **cut**, or **park** for the next prototype. Log which in `studio/DECISIONS.md`.
- Each phase gets about **3 sittings**. When they run out, the Producer runs a short cut review (what to cut, what to keep), then the gate.

### Working rhythm
- One change per branch and PR. Propose → Randall signs off → build → verify headless → Randall playtests.
- Every call Randall makes goes in `studio/DECISIONS.md` the same day (date, decision, why). Don't re-open a logged decision unless Randall asks.
- Update `studio/PHASE.md` at the end of each sitting.
- Keep `README.md` current: it's the first thing a visitor sees. When a change affects what players see, the controls or how to run the game, update it in the same PR. Keep currents, watchers and other surprises out of it, because the game teaches them without words. Its screenshots live in `docs/`, which Godot skips.
