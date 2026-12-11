# Lantern Drift — Game Brief (v0.1 graybox)

## Question this prototype answers
Can "your light is the only lens" make a small drift game feel mysterious?

**Answer (student playtest, 2026-12-08): partly.** The light-only rule made it tense and thought-provoking, and players' brains were "engaged the entire time". Nobody described it as mysterious or creepy, though, so the mystery half is unproven. See `studio/PLAYTESTS.md`.

## Learning goal (Godot)
Signals, tweens, `_draw()` graybox shapes, and code-generated audio in Godot 4.

## One-line pitch
You are a small glowing orb drifting through a dark cavern. Your light is your life: it shrinks every second, light shards restore it, and shadows hunt you if you move carelessly fast.

## Core loop
1. **Drift**: steer the orb with gentle thrust and glide on its momentum.
2. **Collect**: grab light shards (they glimmer in the dark) to grow your light radius.
3. **Sneak**: get past patrolling shadows by keeping your speed down.
4. **Escape**: find the exit portal before your light goes out.

## Movement feel: floaty inertia
- WASD or arrow keys add **thrust**. The orb accelerates gradually and glides to a stop when you let go.
- A **speed limit** sits below top speed. Holding a direction for more than about half a second pushes you past it.
- Skill expression: tapping and feathering input to drift quietly, versus committing to a fast burst.
- Visual tell: the orb turns **red** while you're too fast, and the HUD warns you.

## Win condition: reach the exit
- A pulsing green portal sits at the far end of the cavern. Touching it wins the run.
- Shards are **fuel**, not a checklist. You only need enough of them to get there.

## Lose condition: light runs out
- Your light radius drains constantly.
- Touching a shadow removes a big chunk of light, knocks you back, and gives you a short invulnerability flicker. The knockback never counts as "too fast", so one hit can't chain into another.
- When your light shrinks to the minimum radius, the run ends.

## Hazards: shadows that chase while you're fast
- Each shadow patrols back and forth between two points.
- If you are **moving too fast**, **within its detection radius**, and **in its line of sight** (walls block it), it breaks patrol and chases you. Its eyes turn red.
- Slow down and, after a brief moment, it loses interest and drifts back to its patrol.
- Each shadow is **leashed** to its home area and won't chase you across the whole map.

## Graybox scope (what exists now)
- Three hand-placed levels that get harder. Each one starts at full light:
  1. **The Drift**: three zig-zag dividers that run wall to wall, so there are no shortcuts. 8 shards, 4 shadows, drain 10/s. (Closing the edge gaps on 2026-12-07 forced the route past every shadow, and Randall kept running out of light at 5 shadows and 11/s, so the ledge shadow was removed.)
  2. **The Narrows**: three long switchback corridors with pillars for cover. 10 shards, 5 shadows, drain 10.5/s. (The first version had 8 shards, 6 shadows, and 11.5/s, and Randall couldn't beat it in 5 tries. Its route is about 2.6 times longer than level 1's.)
     - **Skill: resist. Quirk: currents.** You can't see them in the dark. You hear a soft rush about 350 px away, and inside your light you see specks drifting with the flow. If you drift in a current, it carries you to about 250 px/s, just over the speed limit, so you have to brake. The first current is in the top corridor, which has no shadows. The middle current flows against the route. The bottom one pushes you toward the exit guard.
  3. **The Deep**: a bigger cavern with four columns and cover ledges. 12 shards, 7 shadows, drain 12/s, and a faster exit guard.
     - **Skill: timing. Quirk: watchers.** A watcher never moves. Its one cold eye sweeps a beam of real blue light back and forth (a 60–70° arc, 3 s per pass, a 0.6 s rest at each end). Walls block the beam. While you're inside it, it burns about 40 light per second, and its eye flares white. A low drone swells as the beam swings toward you, so you can hear it coming in the dark. The first watcher is near the start with no shadows around it, guarding a shard. The second guards the bottom of the third corridor, where a shadow patrols. One current in the second corridor flows up, with the route, at strength 300 (drift alone stays under the speed limit; thrusting with it does not).
- Reaching the exit clears the level. Press **Enter** for the next level, or **R** to replay. Clearing level 3 wins the game.
- Darkness via CanvasModulate, with the orb's PointLight2D as your light radius.
- Controller support: the left stick (analog, 0.2 deadzone) or D-pad drifts; A continues (next level after a win, retry after a loss); Start restarts.
- HUD: light value, a "too fast" warning, and win/lose messages. Press **R** to restart.
- Every gameplay number is an `@export` variable you can tune in the Inspector.

## Design pillars (every level quirk must pass all five)
1. **Reveal, don't show.** You first sense a quirk at the edge of perception (a sound, a glint, motion), and you only understand it up close, inside your light.
2. **Your light is the only lens.** Quirks read through your light radius, glowing things, or sound. They never draw their own boxes or tinted zones.
3. **Every quirk bends slow vs. fast.** It adds a new reason to speed up or slow down instead of a separate system.
4. **Learn it from one safe encounter, with no text.**
5. **One new idea per level.** Only the last level combines them.

The feel is mysterious. Level skills: 1 = drift and sneak, 2 = resist (currents), 3 = timing (watchers, whose gaze burns your light).

## Game feel (v0.2)
- **Speed warning:** the orb warms from gold to red and a ring closes in on it between 70% and 100% of the speed limit. Over the limit, the ring pulses.
- **Shard pickup:** a spark burst, a light flash, and the light swelling out to its new size.
- **Shadow hit:** a camera shake and a ~70 ms freeze-frame.
- **Placeholder sound, generated in code (no audio files):** a hum that rises in pitch and volume with speed, a rising chime on pickup, and a falling thud on a hit.

## Features (locked)
- [x] Floaty-inertia orb with a speed limit and a "too fast" tell
- [x] Light that drains, shards that restore it, exit portal to win
- [x] Shadows that chase when you're fast, with line of sight and a leash
- [x] Three levels that get harder (The Drift, The Narrows, The Deep)
- [x] Game feel: speed warning, pickup burst, hit impact, placeholder sounds
- [x] Level twists: L2 currents, L3 watchers (student playtest passed 2026-12-08)
- [x] Controller support (added 2026-12-08)
- [x] Finish: title screen, fades, victory summary, Play Again, HUD cleanup (PRs 15–18, Randall's full playthrough 2026-12-08)

## Keep
What Randall loves as built, never changed without asking. Add the values behind each line.
- The clean dark look: no tinted zones, no visible streaks *(Randall, 2026-12-07)*
- Difficulty middle ground *(Randall, 2026-12-07)* · 48 light per shard · drain per level: L1 10/s, L2 10.5/s, L3 12/s · light 240 start / 340 max, run ends at 24 · shadow hit -70
- Movement feel *(Randall, 2026-12-07)* · thrust 600, max speed 340, drag 1.6, "too fast" above 230 · controller stick deadzone 0.2
- Shadows *(Randall, 2026-12-06)* · patrol 80, chase 210 (exit guards 235–245), detect 300, leash 475, forget 0.7 s, walls block sight
- L2 middle current *(Randall, 2026-12-08)* · strength 260, its shadow patrols x 1600–1900 outside the current
- L3 watchers *(student playtest, 2026-12-08)* · burn 40/s, beam 520 px, 28° cone, 60–70° sweep, 3 s per pass, 0.6 s rest
- Your light is the meter: no light number on screen *(Randall, 2026-12-08)*

## Avoid
- Visuals that break the clean dark aesthetic (PR 6's current streaks were rejected)
- Text tutorials: quirks are learned from one safe encounter

## Parking lot
New ideas during a locked phase go here with a date. Reviewed only at the next Brief phase.
- 2026-12-08: Level 2 plays harder than level 3 (about 3.5+ tries vs 3.25, and one tester quit on L2). Currents carry the difficulty. Reorder or rebalance in the next prototype.
- 2026-12-08: A student asked for more levels "so he can outdo his classmate". It's a signal for competition and replay (times, scores, more levels). Candidate for prototype 2's Question.
  - 2026-12-09: Randall's challenge to the class: if three students beat his posted run, he adds a couple more levels. If they do, decide at the next Brief whether that's a v1.1 of Lantern Drift or part of prototype 2.
- 2026-12-09: Web build on itch.io so students can play from home (Chromebooks included). The project already uses the Compatibility renderer that web export needs. Also fixes school PCs whose Smart App Control blocks the unsigned .exe (seen 2026-12-09).
  - 2026-12-11: Done as a Vercel web build with touch controls (PRs 24 to 26).
- 2026-12-11: The touch thumbstick is much harder to feather than a controller stick (Randall, Android). Part of a cleanup pass across all three beginner prototypes.
- 2026-12-08: Push the "mysterious" half of the Question further (the playtest found tension, not mystery).

## Out of scope for now
Art, real sound design and music, menus, save data, carrying light between levels.

## Tuning questions to answer by playtesting
- Is the drain rate tense but fair? (2026-12-06 tuning history: the original, 9/s drain and 55 per shard, was too easy once the map was learned. A hard pass at 13/s, 40 per shard, and 6 shadows felt almost unfair. The current middle ground is 11/s drain, about 20 s from start light to empty with no shards, and 48 per shard.)
- Is "too fast" easy to read and easy to avoid on purpose?
- Do shadows feel threatening without feeling unfair?
