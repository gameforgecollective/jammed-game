# JAMMED!

JAMMED! is a chaotic offline indie game-jam management game made in Godot 4.7.2. Race a ticking deadline with Mika through ideation, production, bug-fixing, polish, and submission while juggling features, runaway bugs, energy, morale, devlogs, and three rival teams.

## Play

**Play free in your browser:** https://gameforgecollective.github.io/jammed-game/

The downloadable desktop builds are distributed separately from this source repository. The Windows build runs on Windows x86_64; the Linux build runs on Linux x86_64. Extract the ZIP and launch the executable inside.

## Build from source

Install Godot 4.7.2, then run:

```bash
godot --path . --editor
# or run the project directly
godot --path .
```

The web export is configured in `export_presets.cfg`. The Linux and Windows desktop presets are also included. Generated `dist/` builds are intentionally ignored because release binaries are distributed separately.

## Controls

Keyboard shortcuts are shown in the in-game How to Play screen. The core shortcuts include Q/W/E for features, A/S/D/F/Z/X/C/V/B for work actions, 1–5 for bug tools, Space to ship, and Esc to pause. Mouse, keyboard, gamepad, and landscape-phone layouts are supported.

## Project layout

- `scripts/jam/` — simulation, content, UI controller, cards, characters, effects, and preferences
- `scenes/jam_main.tscn` — main game scene
- `assets/audio/` — original synthesized music and sound effects
- `test/jam_smoke.gd` — headless progression smoke test
- `tools/generate_audio.py` — reproducible procedural audio generator

## License and assets

This repository contains original JAMMED! game code, text, procedural art, and synthesized audio created for this project. Template assets and fonts retain their original notices and provenance files. See the included project metadata and font license files for attribution details.

JAMMED! is offline by design. There is no payment flow or network leaderboard in the game; campaign progress and best scores are stored locally.
