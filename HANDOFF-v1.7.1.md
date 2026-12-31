# Crown & Hearth v1.7.1 | Briar Meadow

A four-person party answering the smallest summons now starts at size 1180, with Edwin and both infantry wings visible between the command panels. The v1.7.0 opening used size 3600. Scroll out to see the archers, the red host and the approaching reserves. In a saved battle, the camera stays where you left it.

## Visual evidence

These are 1440 × 900 Godot captures. Open any image at full resolution to inspect the equipment and labels. The [v1.2 camp](docs/v1.7.1/camp-1.2.png) guided the palette and shapes. The two current camp captures matched byte for byte, so they share one file.

| Scene | v1.7.0 | v1.7.1 |
| --- | --- | --- |
| First summons, untouched camera | ![Old attack](docs/v1.7.1/meadow-default.png) | ![New attack](docs/v1.7.1/opening.png) |
| Camp zoom, size 1050 | ![Old close](docs/v1.7.1/meadow-close.png) | ![New close](docs/v1.7.1/close.png) |
| Same zoom, turned 180° | ![Old reverse](docs/v1.7.1/meadow-reversed.png) | ![New reverse](docs/v1.7.1/reversed.png) |
| First contact, size 1500 | ![Old contact](docs/v1.7.1/meadow-contact.png) | ![New contact](docs/v1.7.1/contact.png) |
| Command view, size 5000 | ![Old wide](docs/v1.7.1/meadow-wide.png) | ![New wide](docs/v1.7.1/wide.png) |
| Defence, six party members plus one paid soldier | ![Old defence](docs/v1.7.1/meadow-defence.png) | ![New defence](docs/v1.7.1/defence.png) |
| Harland’s reserves arrive, size 5000 | ![Old reserves](docs/v1.7.1/meadow-reinforcements.png) | ![New reserves](docs/v1.7.1/reinforcements.png) |
| Briarwood Pass | ![Old camp](docs/v1.7.1/camp-1.7.0.png) | ![Unchanged camp](docs/v1.7.1/camp-1.7.0.png) |

## Reproduce the playtest

Start a new camp. Press **F4 → Feudal service → Swear to Lord Harland → 4 levies → Muster the west levy → Answer summons**. Compare the opening before moving the wheel. Orbit with the middle mouse button, zoom from the levy out to the red line and back, then press P. Edwin’s diamond sits above his health bar. A diamond inside a formation badge marks a line entrusted to him. In a crush, use the right panel to inspect formations whose badges have no clear space.

[Run the capture script](README.md#verification) to compare the scenes. It advances Edwin for 366 simulation steps for the contact shot, withdraws and brings two recruits and a paid soldier to the next call. It then turns the camera towards the rear to catch the first allied reserve deployment. The opening, close, reverse and camp references came from the original handoff. The remaining baseline shots use the same script against main at `425fc93`.

## Performance

Both builds ran on the same Linux host with an Intel Xeon Platinum 8573C, a two-CPU quota, Godot 4.7.2 Compatibility and Mesa 25.0.7 llvmpipe under a virtual X display. These are software-rendered timings. The graphical runs were repeated one at a time after the controls suite finished. Other checks shared the CPU during the headless runs, so small differences in simulation time can reflect host load. The benchmark uses independent battles, with paired camera sizes of 1050 and 5000.

Each cell gives mean / 95th percentile milliseconds. Headless timings cover each simulation step over a full battle. Graphical timings cover 30 consecutive 1440 × 900 frames near first contact, with a simulation step per frame.

| Simulation time | v1.7.0 close | v1.7.1 close | v1.7.0 wide | v1.7.1 wide |
| --- | ---: | ---: | ---: | ---: |
| 20 per side | 0.79 / 2.83 | 1.32 / 4.41 | 0.83 / 2.98 | 1.07 / 2.24 |
| 50 per side | 3.96 / 13.62 | 3.32 / 10.03 | 1.46 / 4.59 | 2.61 / 8.26 |
| 100 per side | 3.26 / 13.21 | 2.44 / 8.17 | 3.15 / 12.92 | 2.59 / 9.39 |
| 250 per side | 10.13 / 48.74 | 5.37 / 23.12 | 10.77 / 53.79 | 6.95 / 30.45 |

| Frame time | v1.7.0 close | v1.7.1 close | v1.7.0 wide | v1.7.1 wide |
| --- | ---: | ---: | ---: | ---: |
| 20 per side | 1111.47 / 1915.66 | 552.36 / 670.02 | 648.98 / 960.75 | 669.77 / 747.01 |
| 50 per side | 670.19 / 812.44 | 742.97 / 882.74 | 511.18 / 660.86 | 674.86 / 747.78 |
| 100 per side | 886.33 / 1051.65 | 1027.41 / 1104.31 | 521.43 / 725.08 | 733.54 / 866.96 |
| 250 per side | 1069.97 / 1259.05 | 1523.42 / 2270.69 | 644.19 / 788.97 | 847.31 / 1011.27 |

The camera pairs matched at every size. In both versions, the 20 and 50 battles ended in victory and the 100 and 250 battles in defeat. Both builds took the same number of steps to resolve each encounter. The graphical comparison covers 6.5 simulated seconds. The full headless battles cover resolution.

Software rendering stuttered even at 20 per side. The 250-per-side close view rose from 1070 to 1523 ms per frame, and the wide view rose from 644 to 847 ms. The close view reached 2271 ms at the 95th percentile. The 20-per-side close baseline was unusually slow, and the host varied between runs. These short samples cannot establish a speedup. Retest on a hardware GPU before raising the cap. The 500-per-side experiment remains outside the playable menu.

## Verification and limits

A real format 22 defence saved on v1.7.0 loaded in v1.7.1 and matched the original data after saving again and reloading. It retained a rotated size-3600 camera, six party members, an injured companion at 84 HP, one paid soldier, Oak on Hold and Bows on Follow. Edwin commanded Levy and Bows. Harland retained East and Reserve. The readers for versions 5–22 are unchanged. This check used one format 22 sample.

The ranks use three uniform styles with shared weapons and animations. At close quarters, fighters can still overlap. A formation badge can disappear when the formation leaves the screen or no clear label position remains. The side panel still lists every allied line. Ground cover is decorative. The track and stones do not change movement. See the [project handover](HANDOVER.md#verification-and-release) for the regression suite and next milestone.
