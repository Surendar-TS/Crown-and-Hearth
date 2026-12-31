# Crown & Hearth v1.8.1 | A clear path through Thornwatch

At Briarwood Pass, press **F4 → Sieges**. Leave West and East on Advance. The wings form up on opposite sides of the ram, leaving the crew room to strike the gate. After the breach, follow them through the opening and use the middle mouse button to look along the wall.

## What changed on screen

| v1.8.0 | v1.8.1 |
| --- | --- |
| ![The west wing overlaps the ram](docs/v1.8.0/ram.png) | ![The wings wait on either side of the ram](docs/v1.8.1/ram.png) |
| ![Only the marker shows where Edwin is behind the tower](docs/v1.8.1/old-angle.png) | ![A local opening in the foreground reveals Edwin and the nearest fighters](docs/v1.8.1/through.png) |

The lower comparison places Edwin at the same point between the towers, at the lowest tilt and a quarter-turn from the opening view. The [straight view](docs/v1.8.1/front.png) shows the same paused moment in v1.8.1. Combat targeting and shots through the gate follow the existing rules. Rotating the camera cannot open a path through stone.

## Try both roles

1. **Assault with one meal.** Call your reserve. Walk beside the ram, then try to cross its path. The moving ram can push Edwin to one side. When it reaches the gate, walk around the back. Order companions to defend ground near a wheel and check that they take posts beside the frame.
2. **Save between strikes.** Reload, check gate health and resume. After the [breach](docs/v1.8.1/breach.png), step into the gap, pause with **P** and rotate. Look for Edwin’s shield under the gold diamond. Tilt up again to see the tower return.
3. **Defend with two meals** from a fresh camp. Watch both attacking wings and check Harland’s arrival at 20 seconds. His formation stays independent. Withdraw and confirm that the camp camera returns.

## Results

The simulation sampled living fighters every 0.1 seconds in a fresh 20 vs 20 battle. Edwin stayed at his starting point. On assault the reserve was called immediately. The old ram footprint check used a rectangle 150 cm wide and 220 cm long centred on the frame. The new movement check also includes room for shoulders and the striker.

| Role | Meals | Peak fighters inside the frame, old → new | Breach time in both versions |
| --- | ---: | ---: | ---: |
| Assault | 1 | 2 → 0 | 15.2 s |
| Assault | 2 | 2 → 0 | 13.2 s |
| Defence | 1 | 3 → 0 | 15.2 s |
| Defence | 2 | 3 → 0 | 21.2 s |

The closest sampled pair near the closed gate was about 57 cm apart in v1.8.0 and 91 cm in v1.8.1. Both attacking wings sent fighters through the opening in all four runs. These figures describe the staging period with Advance orders. Units can still bunch together in melee.

In separate scripted battles, Edwin walked towards the standard, closed on nearby enemies and made light attacks. With companions ordered to the ring after the breach, the attackers captured it with either provision choice. The defenders also held with either choice when companions guarded the ring from the start. These examples show that both objectives are achievable. They do not measure win rates.

## Reproduce the checks

Use Godot 4.7.2 and the [verification commands](README.md#verification). Run `tests/siege_spacing.gd` for both roles, the four breach times, ram routing and wing passage. Run `tests/siege.gd` for combat, saves and return to camp. Set `THORNWATCH_CAPTURES` to an empty folder when running `tests/siege_controls.gd` to reproduce the current screenshots at 1440 × 900.

A format 23 assault saved six seconds into v1.8.0 loaded with identical data. The first field tick moved overlapping fighters clear. The battle survived saving to another slot, reloading and breaching the gate. Keep a backup of important slots. Other historical formats were not individually retested.

The cutaway checks the line from a fighter’s chest to the camera. A helmet or weapon may still disappear behind an edge, and other fighters can obscure Edwin. Enemies alone do not trigger a cutaway while the gate is closed. Graphics checks used Mesa software rendering on Linux. Hardware GPU performance and standalone exports remain unverified.
