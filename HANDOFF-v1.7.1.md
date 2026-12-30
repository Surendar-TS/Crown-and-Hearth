# Crown & Hearth | v1.7.1 battlefield graphics restoration

**Next milestone · Planning handoff**<br>
Start from v1.7.0 (`32815a2`, PR #8) or a newer revision containing its feudal service changes. Use Godot 4.7.2 standard edition with the Compatibility renderer. Sieges follow in v1.8.0.

**The first acceptance check is the view a player gets when they answer a summons.** At 20 per side, Edwin should be easy to find, the levy should look like people from Briarwood Pass and the ground should feel like a meadow in the same valley. A player should see that quality before touching the zoom wheel.

## Visual evidence

These are unedited 1440 × 900 Godot captures from the same Linux software renderer. They show the starting builds. Use them for comparison when reviewing v1.7.1.

| Reference | What to look for |
| --- | --- |
| [v1.2 camp](docs/v1.7.1/camp-1.2.png) · `1ca286b` | Faceted clothing, distinct silhouettes, warm light, long shadows, worn paths, mixed ground cover and irregular edges. This is the art reference. |
| [v1.7.0 camp](docs/v1.7.1/camp-1.7.0.png) | The original character geometry and detail are still present. Spring changes the palette. Preserve the camp and creator. |
| [v1.7.0 summons opening](docs/v1.7.1/meadow-default.png) | The empty grid dominates the frame. The party is tiny, formation labels crowd the figures and soldiers cast little visible shade. |
| [Meadow at camp zoom](docs/v1.7.1/meadow-close.png) · [same view rotated 180°](docs/v1.7.1/meadow-reversed.png) | At the same scale as camp the repeated soldiers and bare ground are still visible. Grass reappears when the camera turns. |

![Starting point for a four-person company answering its first summons in v1.7.0](docs/v1.7.1/meadow-default.png)

## Implementation order

1. **Make the ground readable from every direction.** In `field_view.gd`, `meadow()` lays down a regular 230 cm grid. Its grass triangles all face the same way. Fix face orientation and test crossed or two-sided tufts. Break up the grid with irregular colour patches, worn tracks, stones and groups of grass or wildflowers. Borrow the forms and colours in `road.gd` and `builder.gd`. Frame the field with woodland and fences outside the fighting area. Keep the walkable surface flat and clear so fighters never pass through decorative obstacles.
2. **Frame the party and the battle.** In `company.gd`, `distance` sets the orthographic camera size. Camp starts at 1050. In `field_battle.gd`, `enter()` starts independent battles at 2450 and summons at 3600, even with 20 per side. Try a closer opening for small groups and scale framing with the formation footprint. Keep the wide command view available. Check the placement of labels and the gold command diamonds in `field_panel.gd`. Apply new defaults only to fresh encounters.
3. **Restore detail to nearby fighters.** Compare `field_view.gd`’s `uniform()` and `distant()` with `figure.gd` and `marcher.gd`. Give nearby ranks distinct helmets, tunics, belts, shields, boots and weapon profiles. Keep teal and red legible. Use stable variations keyed to fighter identity so turning the camera or loading a save never changes an outfit. Retain batched rendering for the ranks and the existing personal character rigs.
4. **Keep soldiers grounded as the camera moves.** In `refresh()`, camera sizes above 2200 force every batched fighter into the simplest mesh. At closer zoom, screen position also affects detail. In `setup()`, distant batches have shadow casting disabled. Both current opening views trigger this combination. Test an intermediate mesh and smoother transitions based on projected size. Keep cast shadows nearby and visible contact shade at command scale. Check `field_troops.gdshader` for matching limb motion, attacks, blocking and hit feedback across detail levels.

## First playtest and sign-off

From a fresh camp, use **F4 → Feudal service → Swear to Lord Harland → 4 levies → Muster the west levy → Answer summons**. Capture the untouched opening. While paused, zoom to camp scale, orbit a full circle, then move through the detail transition in both directions. Unpause, fight through first contact and inspect a reserve arrival. Save with **K**, reload, finish or retreat and repeat on defence.

| Check | Evidence to deliver |
| --- | --- |
| Visual comparison | Same-resolution before and after images of the opening, close view at size 1050 with orbit 0 and π, first contact and wide view at 5000. Include an unchanged camp view. Keep the HUD visible in the opening. |
| Readability | Edwin, archers, infantry, sides and controllable formations remain identifiable. Grass stays visible through rotation. No mass change of silhouettes or disappearing shadows during zoom. |
| Gameplay | Repeat with six party members, paid troops and an independent battle. Verify aim, picking, orders, delegation, reserve timing and return to camp. Edwin controls Levy on attack and Levy plus Bows on defence. Harland retains the reserve. |
| Persistence | Load a real v1.7.0 format 22 field save. Verify camera, identities, injuries, orders and authority before and after a round trip. Preserve readers for formats 5–22. Keep visual variation separate from simulation state and randomness. |
| Scale | Compare 20, 50, 100 and 250 per side on the same hardware and renderer before and after. Record mean and 95th-percentile simulation and frame times, plus any visible stutter. Check camera parity. Keep 500 per side experimental. |

The previous Linux runs used Mesa llvmpipe. Record that separately from hardware GPU results. The existing benchmark covers independent battles, so inspect both feudal openings separately. Headless checks skip the field meshes and cannot verify visual quality.

## Verification and delivery

Run from the project root. The graphical commands need a display.

```sh
godot --headless --import
godot --headless --script res://tests/field.gd
godot --headless --script res://tests/fealty.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/field_controls.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/fealty_controls.gd
godot --headless --script res://tests/field_benchmark.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/field_benchmark.gd
```

If the starting zoom changes, update the fixed 2450 comparison in `tests/field_controls.gd` to check zoom against the actual starting size. Keep the assertion that the wheel moves the camera. Add coverage for the feudal opening and reload. Run the regression suite in README.md before release.

When the graphics work is complete, follow AGENTS.md and the packaging checklist in HANDOVER.md. Update the version and documentation, include the comparison images, performance results and remaining limitations in the PR, and deliver a verified source ZIP. Leave merging to the maintainer.
