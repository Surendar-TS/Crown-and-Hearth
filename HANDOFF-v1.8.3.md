# Crown & Hearth v1.8.3 • Briarwood Pass

[Start the demo](PLAY.md) · [Player guide](README.md) · [Developer handover](HANDOVER.md)

![Edwin in front of the pass on the title screen](docs/v1.8.3/title.png)

## Presenting the demo

Start with **Guided first day**. The four prompts use the existing simulation, stockpile, merchant, armoury and scout encounter. There are no free resources or guaranteed outcomes. The game stays open after the battle. Review wounds, manage recovery or return to the same camp. Choose **End walkthrough** from the menu to keep playing peacefully at any time.

| At camp | At the market | Back after the fight |
| --- | --- | --- |
| ![A shared stockpile and a single suggestion](docs/v1.8.3/start.png) | ![The accepted timber order](docs/v1.8.3/merchant.png) | ![Party, loot, supplies and recovery](docs/v1.8.3/outcome.png) |

In the recorded run, the party started at 09:00 with 32 silver, built storage, delivered five timber for Bridge repairs and equipped Edwin with the spare gambeson. They secured the pass at 11:45 with 53 silver. The footage condenses the simulation and holds on menus. The playable game has its own time controls.

## Interface changes

| Area | v1.8.2 | v1.8.3 |
| --- | --- | --- |
| Character workshop | ![Previous editor](docs/v1.8.3/old-editor.png) | ![Change Edwin before entering the camp](docs/v1.8.3/character.png) |
| Production | ![Previous recipe list](docs/v1.8.3/old-production.png) | ![Select an activity and find the required workplace](docs/v1.8.3/production.png) |
| Armoury | ![Previous equipment table](docs/v1.8.3/old-gear.png) | ![Choose an item to equip, return or craft](docs/v1.8.3/armoury.png) |
| Combat | ![Previous command layout](docs/v1.8.3/old-combat.png) | ![Companion roles and orders on one strip](docs/v1.8.3/battle.png) |

- The creator and title share the same character. The top-right menu can take a running camp back to the title. Resume keeps that camp. New game asks before discarding it.
- Production links to relevant workplaces and ingredients. The camp guide can reopen the group that contains a queued recipe. Visiting the market for missing crafting supplies remembers the selected person and item.
- The battle strip keeps health, roles and companion orders together. The report offers recovery, equipment and a return to play. Dismissing the report clears its click targets immediately.
- F11 toggles fullscreen. F8 toggles wind, interface, work and combat sounds. Sound generation uses its own random number generator.

## Verification

Godot 4.7.2 standard edition on Linux, Compatibility renderer. [All test commands](README.md#verification) use an editor binary with assertions enabled.

- 22 simulation checks and 23 graphical checks passed, including siege spacing, combat controls, production, equipment, village travel and camp navigation.
- [The integrated walkthrough](tests/demo.gd) edits Edwin, follows the route, opens a queued recipe from camp, returns from the market, saves, then loads from the title. It checks the building, armour and purse after reload. It uses a separate test slot prefix.
- A v1.8.2 camp with two workers and an active Bridge repairs contract matched its saved data after loading in v1.8.3, saving into a second slot and reloading. Save format 23 is unchanged. The guide is session-only. Load resumes free play. There is no autosave.
- Both desktop ZIPs passed integrity checks. The extracted Linux release launched headlessly and displayed the title in a graphical session. The unsigned Windows x86-64 build was exported and checked for packaging only.

## Desktop packaging

Install matching Godot 4.7.2 export templates. Create the two output folders outside the project first.

```sh
godot --headless --import
godot --headless --export-release Linux ../Linux/CrownAndHearth.x86_64
godot --headless --export-release Windows ../Windows/CrownAndHearth.exe
```

Keep each executable and its own `CrownAndHearth.pck` together. Include [PLAY.md](PLAY.md) as `Start here.txt`, both font OFL files and the matching Godot LICENSE.txt and COPYRIGHT.txt in the package. Preserve the Linux executable permission. Archive each platform separately. Source archives are generated from the committed tree per [the checklist](HANDOVER.md#packaging-checklist).

## What to check in person

The scripted checks used software rendering at 1440 × 900 and a dummy audio driver. Check fullscreen, text size, sound balance and battle pacing on the presentation computer. Try following a blocked recipe or recovering after a defeat without the player guide. Test the Windows build on Windows before presenting from that platform. Keep content expansion on hold for playtest feedback.
