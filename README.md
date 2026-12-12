# Black Vespers

The abbey has kept you in chains for a century. Tonight you take it.

## Play on Windows

Extract the Windows ZIP and open BlackVespers.exe. The 64-bit game runs offline with its data embedded. It uses Godot 4.4.1 Compatibility and requires a working OpenGL 3.3 driver. Windows may flag the unsigned local build.

Use 1–3 or the arrow keys to choose a class, then press Enter. You can also click a portrait and select Enter the crypt. Esc quits from the title.

Corrupt the three gold shrines with E. Each restores your health and mana and adds 10 maximum HP. The northern seal will open. Defeat the High Inquisitor beyond it. Check the east crypt for a ring, and look for gold masonry in the cathedral. This is a single-session game. Leaving a run resets progress.

| Input | Action |
| --- | --- |
| WASD | Move and strafe |
| Mouse or left/right arrows | Turn |
| Left click or Space | Basic attack |
| Right click or F | Cast selected spell |
| 1–3 | Select an unlocked spell |
| E | Corrupt a nearby shrine or open a hidden passage |
| H | Drink a tonic |
| I, then E | View inventory and toggle the Ring of Ruin |
| B | Read spell effects and mana costs |
| M | View the abbey map and visited tiles |
| Esc | Pause or return from a menu |
| Q / V in pause | Cycle graphics / toggle audio |
| F3 / F11 | Toggle FPS / fullscreen |

Aim at the center of an enemy. Hold attack to repeat. Death Knights need to get close. Mana replenishes over time. Every four kills unlocks a spell until level 3. Raise Dead consumes a fallen enemy and replaces your current servant.

## Intel HD 520 performance check

Press F8 at the title for a 15-second rendering benchmark. Each preset warms up for one second and samples four seconds with nine moving enemies, torches and spell particles. The target is at least 30 FPS on Low on an i7-6500U, HD 520 and 16 GB RAM. The benchmark measures average rendering speed. Use F3 in combat to check real gameplay.

The game starts at Medium. Low renders at 320 × 180, Medium at 480 × 270 and High at 640 × 360. The interface stays at a separate resolution. Four seconds below 30 FPS reduces the preset one step during play.

## Source and verification

Import project.godot in Godot 4.4.1. Run these commands inside the game folder with Godot on PATH.

```
godot --headless --import
godot --headless --script tests/run.gd
godot --audio-driver Dummy --script tests/screens.gd
godot --headless --export-release "Windows Desktop" build/BlackVespers.exe
```

The screen test needs a graphical display. It saves captures under the Godot user data folder or an existing BV_CAPTURE directory. Export requires matching Godot templates and an existing build directory.

The Windows archive includes Godot's MIT license and third-party notices. Cinzel is distributed under the SIL Open Font License in art/OFL.txt. Textures, sprites and sound effects were created for this game.
