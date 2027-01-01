# Crown & Hearth • v2.2.0 handover

Read this and [ROADMAP.md](ROADMAP.md) for current work. Use the [player guide](README.md) for gameplay. The [archive](docs/archive/) is historical reference. Open individual sections only when needed.

## Where to work

- Godot 4.7.2 standard, Compatibility renderer, 1440 × 900 design space. `demo.tscn` runs `workshop.gd`. The empty editor scene is expected. `title.gd` owns starts and naming. `workshop.new_company` creates one or four founders before hires. Preserve slot zero, profile IDs, kit order and records when rebuilding a character.
- `company.gd` advances the simulation. One hour takes 16 simulation seconds. `camp_ui.gd` stops normal time in modals. Route village actions through `town/…` and draw hit areas in `company_hud.gd`. Wait for a rendered frame before clicking in tests.
- `village.gd` owns Northgate services and daily resets. `northgate.gd` owns Mill Lane, `mill_lane.gd` draws it. Key and promise deadlines use absolute hours. The existing daily stall, camp stock and production reservations stay independent of the bag, chest and counter. Only the protagonist can operate Mill Lane. Shop visitors are scheduled transactions. The upstairs room uses a clickable floor plan.
- `river.gd` owns the optional flood, route, carter, letter, destination and daily bakehouse limits. `river_panel.gd` draws the crossing, quay and interiors. Village tab 6 and Travel → River crossing reach the same screen. `lane.advance_to` handles elapsed hours. The party remains together at its Northgate positions while the far bank is open. `camp_ui.gd` routes input to the town, saves or title until the return trip. Reload on the quay, regardless of which interior was open.
- `expedition.gd` owns safe passage. Keep civilian travel possible without combat. `labour.gd` and `production.gd` reserve goods via active and queued jobs. Cancel through the work system. Preserve task IDs and use `market.available` for shared stock.
- `snapshots.gd` writes version 26, reads 5–26 and rebuilds the world before restoring references. Through 25, the flood starts inactive and all Mill Lane data stays intact. Versions through 24 default to Edwin and empty Mill Lane accounts. Pre-24 defaults to four founders. Keep the project name and save directory stable. Never test against player slots.

## Verification

Run with the Godot editor binary so assertions are enabled.

```sh
godot --headless --import
godot --headless --script res://tests/river.gd
godot --headless --script res://tests/river_party.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/river_controls.gd
godot --headless --script res://tests/northgate.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/northgate_controls.gd
```

The river tests exercise all four routes, saved evidence, finite stocks, courier payment, travel without money, missed supper, debt, both save locations and the title. Set `THORNWATCH_CAPTURES` to an existing empty directory for the graphical river captures. Check the map labels and a saved return trip. For a manual test, compare the [route table](README.md#a-day-on-the-river) with the Mill Lane cart and account entries after midnight.

The week test covers wages, lease lapse, late payment, shop visits, debt, save round trips and travel. The controls test uses a display and the actual title and village inputs. Add the [existing suite](docs/archive/README.md#verification) for broader regressions. Check old saves by writing into a spare slot and reloading.

Follow [AGENTS.md](AGENTS.md) for delivery. For subsystem details see the historical [source map](docs/archive/HANDOVER.md#source-map), [save history](docs/archive/HANDOVER.md#save-contract-and-compatibility), [benchmarks](docs/archive/HANDOVER.md#field-performance) and [desktop packaging](docs/archive/HANDOFF-v1.8.3.md#desktop-packaging).

### v2.2 release checks

The three river checks passed on Linux with Godot 4.7.2. A format 25 slot created in v2.1 with a room key, wheat in the bag and chest, and an active promise matched after saving and reading format 26, apart from the version and new river fields. Both desktop archives passed integrity checks. The Linux export launched headlessly and with software rendering. The Windows export still needs a Windows playtest.

Automated graphical launches used the dummy audio driver. On forced exit with `--quit-after`, both v2.1 and v2.2 reported one retained WAV stream and one playback instance. Check normal shutdown and audio on desktop hardware. The journey itself uses elapsed campaign time and the map. Odo’s delivery follows the route schedule without a cart animation.
