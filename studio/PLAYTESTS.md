# Lantern Drift: playtest notes

## 2026-12-09: the benchmark run (Randall, v1.0 .exe, PS5 controller)
The run the class is challenged to beat:

| Level | Time | Lights out |
| --- | --- | --- |
| The Drift | 0:38 | 0 |
| The Narrows | 0:57 | 0 |
| The Deep | 1:26 | 1 |
| **Total** | **3:01** | **1** |

### Challenge board (runs that beat 3:01)
| # | Date | Player | Drift | Narrows | Deep | Total | Lights out |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2026-12-09 | Student F | 0:28 | 0:36 | 0:39 | **1:44** | 0 |

The first challenger beat the teacher's run by 1:17 with no lights out, and more than halved the time on The Deep (0:39 vs 1:26). *Design note for prototype 2:* the levels have a high skill ceiling, and a learned route can be rushed. That's good news for a competition Question, but it's also a sign that the mystery fades once players know the map (Randall's hunch in `WHAT_I_LEARNED.md`).

The deal: if three students beat it, Randall adds a couple more levels (see the parking lot in `GAME_BRIEF.md`). The exe ran on 2 of 3 school Windows devices. The third blocks it with Smart App Control (unsigned app). A web build is the fix, and it's parked.

## 2026-12-08: student playtest (Phase 4 gate)
5 students on Randall's PC, keyboard and controller. Told only the controls. Notes from Randall.

**Results:** 4 of 5 finished all three levels. One stopped after failing level 2 twice (cleared level 1 in 2 tries).

Attempts to first clear:

| Tester | L1 | L2 | L3 |
| --- | --- | --- | --- |
| A | 2 | 5 | 2 |
| B | 4 | 2 | 3 |
| C | 3 | 2 | 3 |
| D | 4 | 5+ | 5 |
| E | 2 | quit after 2 | - |

**Feel (the Question):** light and time were always in play, and the tension was visible. Little confusion, brains engaged the whole time. "Looks like a fun simple drift game, but it's actually thought provoking." Not clearly described as creepy or mysterious.

**Did each level teach itself?**
- L1: most players feathered and took their time. One found it only after being chased 4–5 times.
- L2: players felt the currents by sound and by being shoved. The specks are noticed.
- L3: players caught on to the watchers quickly.

**Tuning:**
- Nobody complained about the L2 middle current (strength 260).
- Several said L2 was harder than L3, maybe because L3 has more room to move.
- Currents, and how they escalate everything else, were the biggest threat.
- Once players knew each level's mechanic, failures came from light drain (too cautious or too fast) and from shadows chasing them after a current.

**Controller:** some players feathered the stick, some held it. The difficulty didn't change much with a controller.

**Bug spotted:** the HUD light number reads about 23 when a run ends, because the run ends at `lose_radius` (24), not 0. Fix in Phase 5's HUD cleanup. Randall also once saw 71, which the code can't produce on a death. Unconfirmed.
