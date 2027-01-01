# Crown & Hearth • v2.9.0 handover

Read this and [ROADMAP.md](ROADMAP.md) for current work. Use the [player guide](README.md) for gameplay. The [archive](docs/archive/) is historical reference. Open individual sections only when needed.

## Where to work

- Godot 4.7.2 standard, Compatibility renderer, 1440 × 900 design space. `demo.tscn` runs `workshop.gd`. The empty editor scene is expected. `title.gd` owns starts and naming. `workshop.new_company` creates one or four founders before hires. Preserve slot zero, profile IDs, kit order and records when rebuilding a character.
- `company.gd` advances the simulation. One hour takes 16 simulation seconds. `camp_ui.gd` stops normal time in modals. Route village actions through `town/…` and draw hit areas in `company_hud.gd`. Wait for a rendered frame before clicking in tests.
- `village.gd` owns Northgate services and daily resets. `northgate.gd` owns Mill Lane, `mill_lane.gd` draws it. Key and promise deadlines use absolute hours. The existing daily stall, camp stock and production reservations stay independent of the bag, chest and counter. Only the protagonist can operate Mill Lane. Shop visitors are scheduled transactions. The upstairs room uses a clickable floor plan.
- `river.gd` owns the optional flood, route, carter, letter, destination and daily bakehouse limits. `river_panel.gd` draws the crossing, quay and interiors. Village tab 6 and Travel → River crossing reach the same screen. `lane.advance_to` handles elapsed hours. The party remains together at its Northgate positions while the far bank is open. `camp_ui.gd` routes input to the town, saves or title until the return trip. Reload on the quay, regardless of which interior was open.
- `expedition.gd` owns safe passage. Keep civilian travel possible without combat. `labour.gd` and `production.gd` reserve goods via active and queued jobs. Cancel through the work system. Preserve task IDs and use `market.available` for shared stock.
- `snapshots.gd` writes version 27, reads 5–27 and rebuilds the world before restoring references. Through 26, the new chronicle starts empty. Through 25, the flood starts inactive and all Mill Lane data stays intact. Versions through 24 default to Edwin and empty Mill Lane accounts. Pre-24 defaults to four founders. Keep the project name and save directory stable. Never test against player slots.

## Life & land

- `village.chronicle` belongs to the campaign. `company.gd` handles the modal and actions. F6, Company, Northgate and the hamlet marker in the expedition journal enter the same screen. Keep the Alderwick and battle input guards ahead of the modal.
- `chronicle.gd` regenerates choices before each click and uses Mill Lane’s clock advancement. Timed work must finish before midnight. Waiting crosses day boundaries. Storehouse moves use ten-minute intervals. Tab, selection, notes and retirement confirmation stay out of saves. Account state, position, evidence and witness status persist.
- `watch.gd` owns the floor, patrol and charges. Kit uses the same sale code through `river.gd`. `household.gd` settles board and properties in plot order before `council.gd` consumes a ration, changes population and collects dues. Deeds settle even in Alderwick. The bag belongs to the leader. The well uses `market.change` for shared timber.
- `council.gd` handles civic and military recognition, appointments, elections, petitions and succession. A charter payment can answer a summons through `fealty.supply` without adding a victory. The successor keeps founder ID zero and the existing rig. Start a fresh career with `progression.new_record`. Preserve other profiles, shared gear and obligations. The old founder story still uses the slot-zero choices.
- `chronicle_panel.gd` draws the book and patrol. `stonebrook.gd` draws a separate 3D district with camp meshes. Its viewport updates on state changes. No pathfinding obstacles are added to the road. The North Road map opens the same district from a distance.

## Verification

Run with the Godot editor binary so assertions are enabled.

```sh
godot --headless --import
godot --headless --script res://tests/chronicle.gd
godot --headless --script res://tests/estates.gd
godot --headless --script res://tests/inheritance.gd
godot --headless --script res://tests/spurs.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/chronicle_controls.gd
godot --headless --script res://tests/river.gd
godot --headless --script res://tests/river_party.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/river_controls.gd
godot --headless --script res://tests/northgate.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/northgate_controls.gd
```

The chronicle and controls checks start from a paid room with no grants. They cover civil election, refusal, succession, losing support, real clicks and time advancement. The inheritance test jumps to the eve of a birthday and tests the minimum age. The estates test checks the flood, a treaty, both banks, crime and winter rent. The spurs check uses the fealty battle fixture to exercise the campaign gate and aid. Capture the book with `THORNWATCH_CAPTURES` set to an existing folder.

The river tests exercise all four routes, saved evidence, finite stocks, courier payment, travel without money, missed supper, debt, both save locations and the title. Set `THORNWATCH_CAPTURES` to an existing empty directory for the graphical river captures. Check the map labels and a saved return trip. For a manual test, compare the [route table](README.md#a-day-on-the-river) with the Mill Lane cart and account entries after midnight.

The week test covers wages, lease lapse, late payment, shop visits, debt, save round trips and travel. The controls test uses a display and the actual title and village inputs. Add the [existing suite](docs/archive/README.md#verification) for broader regressions. Check old saves by writing into a spare slot and reloading.

Follow [AGENTS.md](AGENTS.md) for delivery. For subsystem details see the historical [source map](docs/archive/HANDOVER.md#source-map), [save history](docs/archive/HANDOVER.md#save-contract-and-compatibility), [benchmarks](docs/archive/HANDOVER.md#field-performance) and [desktop packaging](docs/archive/HANDOFF-v1.8.3.md#desktop-packaging).

### v2.2 release checks

The three river checks passed on Linux with Godot 4.7.2. A format 25 slot created in v2.1 with a room key, wheat in the bag and chest, and an active promise matched after saving and reading format 26, apart from the version and new river fields. Both desktop archives passed integrity checks. The Linux export launched headlessly and with software rendering. The Windows export still needs a Windows playtest.

Automated graphical launches used the dummy audio driver. On forced exit with `--quit-after`, both v2.1 and v2.2 reported one retained WAV stream and one playback instance. Check normal shutdown and audio on desktop hardware. The journey itself uses elapsed campaign time and the map. Odo’s delivery follows the route schedule without a cart animation.

### v2.9 release checks

Godot 4.7.2 on Linux passed the five checks above for Life & land and 16 existing scripts. The regression set covered river, river_party, northgate, village, expedition, market, progression, life, fealty, service, military, stories, river_controls, northgate_controls, camp_controls and camp_ui. The controls checks used software rendering and dummy audio. The six-day election was played through the actual interface. A v2.2 format 26 slot containing a room deadline, bag, chest, active promise and flood matched after reloading and writing format 27 apart from the version and added chronicle.

The Linux and Windows exports passed archive checks. The extracted Linux release launched headlessly and on the Cloud desktop. Forced graphical shutdown with dummy audio still reported the two audio instances noted above. Windows runtime, hardware audio and extended balance testing remain open.
