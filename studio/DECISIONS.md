# Lantern Drift: decision log

One line per call Randall makes. Newest first. Don't re-open a logged decision unless Randall asks.

| Date | Decision | Why | Decided by |
| --- | --- | --- | --- |
| 2027-01-01 | The loading screen shows the game's own picture, which shrinks into its place on the title | Godot's gray screen and the hard cut to the title looked unpolished, and it's the first thing players see | Randall |
| 2026-12-31 | Give Drift and Echo what Lantern Leap has: a home screen copy with its own icon that opens full screen, and a README for visitors. The game itself stays as tagged | To finish the trilogy to one standard, and catch anything missed, before the studio kit is updated and the intermediate prototypes start | Randall |
| 2026-12-11 | Web port done (PRs 24 to 26). Park touch-stick feathering for a cleanup pass across all three beginner prototypes | Harder to feather than a controller, but fixing it now would sidetrack prototype 2 | Randall |
| 2026-12-11 | Post-v1.0 port: a web build on Vercel, then taps on the menus, then a touch thumbstick, as three small PRs (reusing Lantern Echo's web setup and iPhone sound fix) | So family can play from a link, and students on phones; v1.0 itself stays as tagged | Randall |
| 2026-12-09 | Make the repo public, with a README and an MIT license, before tagging v1.0 | So interested students can read and learn from the code | Randall |
| 2026-12-09 | Add a Windows .exe export to the v1.0 gate; park a web/itch.io build for prototype 2 | A frozen build anyone can play without the editor; web needs its own testing | Randall |
| 2026-12-08 | Title screen and end screen pass (full playthrough on a PS5 controller) | "A hell of a build for 3 days" | Randall |
| 2026-12-08 | End screen stats: time (every attempt) and lights out, per level and total; no timer during play; no saving | Rewards careful play; save data is out of scope | Randall |
| 2026-12-08 | Title screen: dark, a breathing orb, text lit only by its light, no tagline, no menu | Pillars 1 and 2; menus are out of scope | Randall |
| 2026-12-08 | HUD cleanup, option B: no light number (your light circle is the meter), level name fades in and out, centered win/lose, controls only at the start of L1. Build paused while Randall reviews the process | Fits pillar 2 and pushes the unproven "mysterious" half of the Question | Randall |
| 2026-12-08 | Phase 4 gate: **pass**. Start Phase 5 (Finish) with HUD cleanup on its list | 4 of 5 students finished all three levels, and both twists taught themselves | Randall |
| 2026-12-08 | HUD light shows the light left above the death line, so it reads 0 when a run ends | It read about 23 at death, which looked like a bug | Randall |
| 2026-12-08 | Park "L2 is harder than L3" for the next prototype | Currents carry the difficulty; reopening tuning now would stall Finish | Randall |
| 2026-12-08 | Keep the L2 middle current at 260 (tune target closed after 1 round) | No student complained about it | Randall |
| 2026-12-08 | The Question's answer is "partly": tense and thought-provoking, mystery unproven | Student playtest notes | Randall |
| 2026-12-08 | Add controller support mid-phase (analog stick + D-pad to drift, A to continue, Start to restart), and make it standard in every prototype after this | Several students will only playtest with a controller; the Phase 4 gate needs testers | Randall |
| 2026-12-07 | Pause L2 middle-current tuning until another player tries round 1 | Still felt unfair to Randall, but it might be a keyboard-skill issue | Randall |
| 2026-12-07 | L2 middle current, round 1: strength 400 → 260, and move its shadow's patrol out of the current (x 1600–1900) | Fighting the current and the shadow together was "brutal". Randall never reached the third current. | Randall |
| 2026-12-07 | Adopt the trimmed studio kit (phases, scope lock, 2 tune rounds, decision log) | Too many critical decisions were being made on the fly | Randall |
| 2026-12-07 | L3 watchers, option A: a still watcher's sweeping gaze burns your light (about 40/s) while you're in it; plus one current in L3 | Timing is level 3's skill; the gaze is real light, so it keeps the dark look | Randall |
| 2026-12-07 | Ease level 1 to 4 shadows, 10/s drain after closing its edge gaps | Kept running out of light at 5 shadows and 11/s | Randall |
| 2026-12-07 | Level skill arc: L1 drift/sneak, L2 resist (currents), L3 timing (watchers) | One new idea per level | Randall |
| 2026-12-07 | Rework currents as invisible (sound + specks in your light); park PR 6's streaks | Streaks broke the clean dark look | Randall |
| 2026-12-07 | Five design pillars; feel = mysterious | Design pass before building more twists | Randall |
| 2026-12-07 | Game feel A–D: speed warning, pickup burst, hit impact, code-generated sounds | Phase 2 of the v0.2 plan | Randall |
| 2026-12-06 | Difficulty middle ground: 11/s drain, 48 per shard, 5 shadows | 9/s too easy, 13/s almost unfair | Randall |
