# Lantern Drift

A tiny 2D sneaking game made in **Godot 4.7.2** over three days in December 2026. You're a small glowing orb in a pitch-dark cavern, and **your light is your life**.

**[Play it in your browser](https://lantern-drift-six.vercel.app)** on a computer, phone or tablet. There's nothing to install. On a phone, it's best from your home screen, where it opens without the browser's bars: open the browser's menu, choose Add to Home Screen, and start it from the glowing orb icon.

On an iPhone, open the link in Safari, tap the menu beside the address (three lines, or three dots on older versions), then Share, then Add to Home Screen. You may need to tap View More or scroll to see it. If there's a Share button on the screen already, start there.

**New here?** Pick what brought you:
- **I want to play.** Use the link above, then see [Controls](#controls) and [The challenge](#the-challenge).
- **I'm learning Godot.** [Run it yourself](#run-it-yourself) and make a small first change, then [learn from the code](#learn-from-the-code).
- **I want to build on it.** Start with [Run it yourself](#run-it-yourself), then read [CLAUDE.md](CLAUDE.md) for the code conventions, the checks, and how to rebuild the web version in `web/`.
- **I want to see how a game gets made.** Go to [How it's made](#how-its-made).

| Drift gently and you slip by | Rush and they notice |
| --- | --- |
| ![A gold orb in a circle of dim light, with a shadow at its edge](docs/careful.png) | ![The orb glowing red with a ring around it, and the shadow's eyes turned red](docs/too_fast.png) |

Your light drains all the time. Grab shards to refill it, and reach the exit before it goes out. There are three levels, The Drift, The Narrows and The Deep, and each one adds something new to the dark.

The game never explains what's out there, so this page won't either. If you want spoilers, they're all in the [Game Brief](GAME_BRIEF.md).

## Controls
| | Touch | Keyboard | Controller |
| --- | --- | --- | --- |
| Drift | Drag anywhere | WASD or arrow keys | Left stick or D-pad |
| Begin / next level | Tap | Enter or Space | A / Cross |
| Try again after your light goes out | Tap | R | A / Cross |
| Restart the level | Top right corner | R | Start / Options |

## The challenge
Beat the teacher's run: **3:01 with one lights out**.

The end screen shows your time and your lights out for each level, and the totals. Every try counts toward your time, so going out costs you both. Nothing is saved, so take a screenshot if you want to prove it.

## Where it stands
Finished. The three levels are v1.0, from December 9, 2026. The web version, touch controls and the home screen icon came after, and didn't change the levels.

## Run it yourself
1. Get [Godot 4.7.2](https://github.com/godotengine/godot/releases/tag/4.7.2-stable), the standard version. It's free, and the game doesn't use C#.
2. Download this repo (the green **Code** button, then **Download ZIP**) and unzip it, or clone it.
3. In Godot's Project Manager, choose **Import** and pick `project.godot`.
4. Press **F5** to play from the title.

### Your first change
You can't break anything that matters: this is your own copy.
1. In Godot, open `main.tscn` and click the **Player** node.
2. In the Inspector on the right, under **Movement**, change **Drag** from 1.6 to 0.4. Rest your mouse on any setting to see what it does.
3. Save, then press **F5**. The orb slides as if the cavern were made of ice.
4. Put it back to 1.6 when you're done.

There's math in that slide. Once you let go, the orb glides about as far as its speed divided by its drag. At a speed of 200, that's 200 ÷ 1.6 = 125 pixels. With a drag of 0.4, it's 500.

## Learn from the code
**What happens when you press play:**
1. [scripts/title.gd](scripts/title.gd) waits for you to begin, then opens `main.tscn`, which holds every level.
2. [scripts/main.gd](scripts/main.gd) keeps the level you're on, removes the others, and turns out the lights.
3. [scripts/player.gd](scripts/player.gd) moves the orb and drains its light. It announces what happened ("hurt", "died"), and `main.gd` listens.
4. [scripts/exit_portal.gd](scripts/exit_portal.gd) announces that you got out, and `main.gd` opens the next level when you're ready.
5. After the third level, `main.gd` adds up your times and shows the end screen.

There are no image or sound files from anywhere else: scripts draw every shape and make every sound. The comments explain Godot ideas as they come up. If you want to see how one thing works:

| If you're curious about | Open |
| --- | --- |
| Floaty movement: a push, some drag, and a speed limit | [scripts/player.gd](scripts/player.gd) |
| An enemy that patrols, notices you, chases, and gives up | [scripts/shadow.gd](scripts/shadow.gd) |
| Checking whether a wall is in the way (a raycast) | `_can_see_player` in [scripts/shadow.gd](scripts/shadow.gd) |
| Shapes that show up in the editor as you build (`@tool`) | [scripts/wall.gd](scripts/wall.gd) |
| Camera shake and a split-second freeze when you're hit | [scripts/main.gd](scripts/main.gd) |
| A thumbstick that appears wherever you touch | [scripts/touch.gd](scripts/touch.gd) |
| Making sounds out of numbers | [scripts/tone.gd](scripts/tone.gd) |
| Drawing a picture by asking every pixel how far it is from the center | [tools/make_app_icon.gd](tools/make_app_icon.gd) |
| What's hiding in levels 2 and 3 (spoilers) | [scripts/current.gd](scripts/current.gd) and [scripts/watcher.gd](scripts/watcher.gd) |

## How it's made
Randall directs the game and makes every creative call. Claude, an AI, writes the code. High school students playtested it. The whole process is in this repo. Everything here but CLAUDE.md is full of spoilers, so play first:

| File | Open it to find out | Length |
| --- | --- | --- |
| [studio/WHAT_I_LEARNED.md](studio/WHAT_I_LEARNED.md) | What went right and wrong, and the Godot concepts used, compared to Roblox and React | Medium |
| [GAME_BRIEF.md](GAME_BRIEF.md) | The question the game tries to answer, and the design behind it | Long |
| [studio/PLAYTESTS.md](studio/PLAYTESTS.md) | What happened when students played | Short |
| [studio/DECISIONS.md](studio/DECISIONS.md) | Why something is the way it is: every decision, with its reason | Medium, newest first |
| [studio/PHASE.md](studio/PHASE.md) | The checklist it had to pass to be finished | Short |
| [CLAUDE.md](CLAUDE.md) | The rules Claude follows, and the checks to run after a change | Medium |

Lantern Drift is the first of a trilogy. Next come [Lantern Echo](https://github.com/Lokie-ree/lantern-echo) and [Lantern Leap](https://github.com/Lokie-ree/lantern-leap).

## License
[MIT](LICENSE). You can read, copy, change, and reuse this code, including in your own games. Just keep the license notice.

Made with [Godot Engine](https://godotengine.org), which has its own [MIT license](https://godotengine.org/license). The `web/` folder contains Godot's web player.
