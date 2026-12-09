# Lantern Drift: what I learned

> **DRAFT by Claude, for Randall to rewrite in his own voice.** Facts come from `DECISIONS.md`, `PLAYTESTS.md`, and PRs 1–18. Lines marked ✏️ need your words.

## The prototype in one paragraph
Lantern Drift is a tiny 2D game made in Godot 4.7.2 over three days (2026-12-06 to 12-08). You drift a glowing orb through dark caverns. Your light is your health and drains constantly. Shards refill it, and shadows chase you if you move too fast. Level 2 adds invisible currents, and level 3 adds watchers whose gaze burns your light. It was my first engine outside Roblox Studio.

## Did it answer the Question?
*Can "your light is the only lens" make a small drift game feel mysterious?*
**Partly.** Five students played. Four finished all three levels, and they were tense and engaged the whole time. "It looks like a fun simple drift game, but it's actually thought provoking." Nobody called it mysterious, though, so that half is unproven.
✏️ *What do you think made it tense but not mysterious?*

## What went right
- **Constraints made it better.** Banning tinted zones (pillar 2) forced currents to be felt through sound, specks, and shoves, and students still found them.
- **Each level taught itself.** Students worked out the speed limit, the currents, and the watchers with no text.
- **Controller support was cheap** (Godot's built-in actions already mapped the stick) and brought in testers who won't use a keyboard.
- **The studio kit** (phases, scope lock, decision log) turned "what next?" into a short list of calls for me to make.
✏️ *Your favorite moment:*

## What went wrong, and what I'd do differently
- **I built a twist before designing it.** The first currents (PR 6) broke the dark look. *Next time: do the design pass, with pillars, before building any quirk.*
- **Tuning wasn't counted while it happened.** *Next time: log every tune round in `PHASE.md` as it happens, and cap each one at 2.*
- **There was no baseline playtest before the twists,** so I can't tell how much the currents changed the difficulty. *Next time: have students play the core slice first.*
- **I playtested on the wrong branch once** (currents "missing"). *Next time: check the branch before every playtest.*
- **Level 2 ended up harder than level 3.** *Next time: line up difficulty across the whole game, not one level at a time.*
✏️ *Anything else:*

## Godot concepts I used (with a Roblox / React comparison)
| Godot | What it did here | Roblox / React comparison |
| --- | --- | --- |
| **Node / Scene** | Everything is a node. `main.tscn` holds the levels, and `title.tscn` is the title screen | Instance / Model or place |
| **CharacterBody2D + `move_and_slide()`** | The orb's floaty movement | A Humanoid you steer yourself |
| **Area2D** | Shards, shadows, currents, and the exit detect overlaps | `Touched` events |
| **Signals** (`died.emit()`, `.connect()`) | The player tells main it died or got hurt | `Event:Connect()` / React callbacks |
| **`@export` + `@export_group`** | Every number is tunable in the Inspector | Attributes / component props |
| **`@tool` + `_draw()`** | Graybox shapes drawn in code, visible in the editor | Plugin-drawn adornments |
| **PointLight2D, CanvasModulate, LightOccluder2D** | The darkness, your light, and watcher beams stopped by walls | Lighting + SurfaceLights |
| **Raycasts** (`intersect_ray`) | Shadows and watchers need line of sight | `workspace:Raycast()` |
| **Tween** (parallel, chained, looping, `await finished`) | Pickup swell, watcher sweep, fades, the title's breathing light | TweenService |
| **Code-generated audio** (`AudioStreamWAV`) | Hum, chime, thud, current rush, watcher drone, with no sound files | Building a Sound from raw data |
| **`Engine.time_scale`** | Hit-stop freeze-frame | Slowing `RunService` time |
| **Input + joypads** (`Input.get_vector`, `InputEventJoypadButton`) | Keyboard and controller, with an analog deadzone | `UserInputService` / `ContextActionService` |
| **`static var` + `change_scene_to_file()`** | Level index and stats survive scene changes | Module state across place teleports |
| **Export presets** | A Windows `.exe` that runs without Godot | Publishing a place |

## Numbers worth remembering
See **Keep** in `GAME_BRIEF.md` for the values behind the feel. The short version is drain 10–12/s, 48 light per shard, and "too fast" above 230.

## For prototype 2
Parked ideas are in `GAME_BRIEF.md` → Parking lot: competition and replay (a student wants to "outdo his classmate"), a web build on itch.io, rebalancing level 2 vs 3, and pushing the mystery further.
✏️ *What I want to learn next in Godot:*
