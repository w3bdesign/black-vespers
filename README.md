# Black Vespers

The abbey has kept you in chains for a century. Tonight you take it.

**Black Vespers** is a single-player, first-person dungeon crawler built in Godot 4.4.1. Escape the crypt, corrupt three shrines, and face the High Inquisitor in the cathedral.

## Gameplay demo

[![A Necromancer raises a skeleton and casts Bone Shard in the crypt. Open the full gameplay video.](docs/demo/preview.gif)](docs/demo/black-vespers.mp4)

[Watch the 22-second demo with game audio](docs/demo/black-vespers.mp4) · MP4 · 720p

Follow a Necromancer from the crypt to the first shrine. The recording uses scripted player inputs in the game engine.

## Play on Windows

Extract the Windows ZIP and open BlackVespers.exe. The 64-bit game runs offline with its data embedded. It uses Godot 4.4.1 Compatibility and requires a working OpenGL 3.3 driver. Windows may flag the unsigned local build.

Choose a class with **1–3** or the arrow keys and press **Enter**. You can also click a portrait and select **Enter the crypt**. Esc quits from the title. Leaving a run resets your progress.

## Choose your villain

![Class selection with portraits of the Necromancer, Warlock, and Death Knight](docs/screenshots/classes.png)

| Class | Starting spells | Level 2 | Level 3 |
| --- | --- | --- | --- |
| Necromancer | Raise Dead and Bone Shard | Increased spell damage | Drain Life |
| Warlock | Hellfire | Curse | Inferno |
| Death Knight | Dark Strike | Soul Shield | Death Grip |

**Playing a Necromancer?** Press **F** or right-click as soon as you enter the crypt. A fallen guard lies ahead, ready to serve you. Raise Dead costs 26 mana and consumes one body. Casting it again replaces your servant. Your skeleton seeks out nearby enemies and follows you when combat ends.

**Attack alongside your skeleton.** After summoning, Bone Shard is selected automatically. Aim at an enemy and press **F** or right-click to cast. Switch between Raise Dead (**1**) and Bone Shard (**2**) from the start. **Left click** or **Space** always gives you a free basic attack, even at zero mana.

![A newly raised green servant advances toward the first sentinel in the Forgotten Crypts](docs/screenshots/servant.png)

## Survive the abbey

![A Warlock casts Hellfire at a Paladin in the torchlit Sanctum](docs/screenshots/sanctum.png)

- **Watch enemy hands.** When a guard winds up, step aside before the swing. Dodge glowing bolts by strafing or taking cover behind a pillar. Enemies briefly pursue your last known position.
- **Find the shrines.** Open the map with **M** and look for gold diamonds. Stand beside each shrine and press **E** to restore health and mana and gain 10 maximum HP.
- **Break the seal.** Corrupting all three shrines opens the northern gate. Watch for the High Inquisitor’s three-way volley.

![The High Inquisitor launches a spread of fiery bolts between stained glass windows](docs/screenshots/cathedral.png)

## Controls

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
| T in pause | Toggle vertical sync if you see tearing (off by default) |
| F3 / F11 | Toggle FPS / fullscreen |

Aim at the center of an enemy. Hold attack to repeat. Death Knights need to get close. Mana replenishes over time. Level up at four and eight kills to increase your damage, health and mana.

## Intel HD 520 performance check

Press F8 at the title for a 15-second rendering benchmark. Each preset warms up for one second and samples four seconds with nine moving enemies, torches and spell particles. The target is at least 30 FPS on Low on an i7-6500U, HD 520 and 16 GB RAM. The benchmark measures average rendering speed. Use F3 in combat to check real gameplay.

The game starts on High. To change presets, press Esc during play and then Q. Low renders at 320 × 180, Medium at 480 × 270 and High at 640 × 360. The interface renders at 960 × 540 on Low and 1280 × 720 otherwise, even in fullscreen. Low keeps the torch flames and omits their translucent halos. Four seconds below 30 FPS reduces the preset one step during play.

## Source and verification

If you downloaded the Windows release, extract `BlackVespers-Source.zip` first. Import `project.godot` in Godot 4.4.1 and press F5 to play. Run these commands inside the game folder with Godot on PATH.

```
godot --headless --import
godot --headless --script tests/run.gd
godot --audio-driver Dummy --script tests/screens.gd
godot --headless --export-release "Windows Desktop" build/BlackVespers.exe
```

The screen test needs a graphical display. It saves captures under the Godot user data folder or an existing BV_CAPTURE directory. Export requires matching Godot templates and an existing build directory.

The game includes ready-to-use art and audio. To regenerate these assets from the game folder, install Python 3 and Pillow, then run `python tools/assets.py` followed by `python tools/animate.py`.

## License

The Black Vespers game code, original artwork, sound effects, and documentation are licensed under the [GNU Affero General Public License, version 3 only](LICENSE) (`AGPL-3.0-only`). You may redistribute and modify them under those terms. The game comes without warranty. The Windows release includes the corresponding Godot project and asset generators in `BlackVespers-Source.zip`.

Third-party components retain their own licenses.

- [Godot Engine](https://godotengine.org/license/) uses the MIT license. The Windows package includes the engine license and third-party notices.
- The Cinzel typeface by the Cinzel Project Authors uses the [SIL Open Font License 1.1](art/OFL.txt).
