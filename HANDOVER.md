# Crown & Hearth • v2.1.0 handover

Read this and [ROADMAP.md](ROADMAP.md) for current work. Use the [player guide](README.md) for gameplay. The [archive](docs/archive/) is historical reference. Open individual sections only when needed.

## Where to work

- Godot 4.7.2 standard, Compatibility renderer, 1440 × 900 design space. `demo.tscn` runs `workshop.gd`. The empty editor scene is expected. `title.gd` owns starts and naming. `workshop.new_company` creates one or four founders before hires. Preserve slot zero, profile IDs, kit order and records when rebuilding a character.
- `company.gd` advances the simulation. One hour takes 16 simulation seconds. `camp_ui.gd` stops normal time in modals. Route village actions through `town/…` and draw hit areas in `company_hud.gd`. Wait for a rendered frame before clicking in tests.
- `village.gd` owns Northgate services and daily resets. `northgate.gd` owns Mill Lane, `mill_lane.gd` draws it. Key and promise deadlines use absolute hours. The existing daily stall, camp stock and production reservations stay independent of the bag, chest and counter. Only the protagonist can operate Mill Lane. Shop visitors are scheduled transactions. The upstairs room uses a clickable floor plan.
- `expedition.gd` owns safe passage. Keep civilian travel possible without combat. `labour.gd` and `production.gd` reserve goods via active and queued jobs. Cancel through the work system. Preserve task IDs and use `market.available` for shared stock.
- `snapshots.gd` writes version 25, reads 5–25 and rebuilds the world before restoring references. Versions through 24 default to Edwin and empty Mill Lane accounts. Pre-24 defaults to four founders. Keep the project name and save directory stable. Never test against player slots.

## Verification

Run with the Godot editor binary so assertions are enabled.

```sh
godot --headless --import
godot --headless --script res://tests/northgate.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/northgate_controls.gd
```

The week test covers wages, lease lapse, late payment, shop visits, debt, save round trips and travel. The controls test uses a display and the actual title and village inputs. Add the [existing suite](docs/archive/README.md#verification) for broader regressions. Check old saves by writing into a spare slot and reloading.

Follow [AGENTS.md](AGENTS.md) for delivery. For subsystem details see the historical [source map](docs/archive/HANDOVER.md#source-map), [save history](docs/archive/HANDOVER.md#save-contract-and-compatibility), [benchmarks](docs/archive/HANDOVER.md#field-performance) and [desktop packaging](docs/archive/HANDOFF-v1.8.3.md#desktop-packaging).
