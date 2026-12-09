# Lantern Drift

A tiny 2D game made in **Godot 4.7.2** over three days in December 2026.

You drift a glowing orb through pitch-dark caverns. **Your light is your health**, and it drains all the time. Grab shards to refill it, and reach the exit before it goes out. Move too fast and the shadows notice you.

- **Level 1, The Drift:** learn to drift and sneak past the shadows.
- **Level 2, The Narrows:** invisible currents you can hear before you see them.
- **Level 3, The Deep:** still watchers whose sweeping gaze burns your light.

**The challenge:** beat the teacher's run of **3:01 with one lights out** (see `studio/PLAYTESTS.md`).

## Play it
- **Download Godot 4.7.2** (free) from [godotengine.org](https://godotengine.org/download).
- **Get this project:** click the green **Code** button above, then **Download ZIP**, and unzip it.
- **Open it:** in Godot's Project Manager, click **Import**, pick the `project.godot` file, then press **F5** to play.

| Action | Keyboard | Controller |
| --- | --- | --- |
| Drift | WASD or arrow keys | Left stick or D-pad |
| Start / next level | Enter or Space | A / Cross |
| Restart level | R | Start / Options |

## How it was made
This was built studio-style. Randall was the **director** who made every creative call, and Claude (an AI) did the building in three roles: producer, designer, and builder. The whole process is in the repo, so you can read *why* the game is the way it is, not just *how*:

| File | What's in it |
| --- | --- |
| `GAME_BRIEF.md` | The design: the question the game tries to answer, its pillars, the features, and the ideas saved for later |
| `studio/DECISIONS.md` | Every decision, with the date and the reason |
| `studio/PLAYTESTS.md` | What happened when students played it |
| `studio/WHAT_I_LEARNED.md` | What went right and wrong, plus the Godot concepts used, compared to Roblox |
| `CLAUDE.md` | The rules the AI builder followed |

## Reading the code
Everything is in `scripts/`. A good order for a beginner:
1. `player.gd`: movement, the light, and the speed limit.
2. `shadow.gd`: patrolling, chasing, and line of sight.
3. `main.gd`: picking a level, winning and losing, the HUD, and fades.
4. `current.gd` and `watcher.gd`: the level 2 and level 3 twists.
5. `tone.gd`: every sound, generated with math (there are no sound files).

There's no art. Every shape is drawn in code with `_draw()`, and every tuning number is an `@export` you can change in Godot's Inspector. Try making the shadows faster, or the light drain slower, and see what happens.

## License
[MIT](LICENSE). You can read, copy, change, and reuse this code, including in your own games. Just keep the license notice.
