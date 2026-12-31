# Crown & Hearth v1.8.2 • Life at camp

**Keep new content on hold.** This pass starts with the first morning at Briarwood Pass. All four companions, both meals and the original 32 silver are still there. The immediate choice is what to ask the party to do.

## Before and after

| v1.8.1 | v1.8.2 |
| --- | --- |
| ![Old camp with a stack of activity buttons](docs/v1.8.2/before.png) | ![Camp with five activity menus and a collapsible suggestion](docs/v1.8.2/camp.png) |
| ![All duty options on every row](docs/v1.8.2/before-jobs.png) | ![One assignment per person and a shared kitchen](docs/v1.8.2/jobs.png) |

Open **Camp**, **Company**, **Trade**, **Travel** or **Warfare** from the world or a management screen. Each menu gives a short explanation and shows available shortcuts. The [Camp menu](docs/v1.8.2/menu.png) also shows meals and sleeping capacity. Save, load and help live in the top-right menu. The crest brings the camera back to camp.

Opening a list suspends time. Esc dismisses the current layer and preserves manual pause. In **Duties & rest**, click the current duty to see [what each worker can do](docs/v1.8.2/duties.png). Shift-click the new assignment to apply it to the whole selection. Producers still work through Production.

## One morning, two ways to play

- **Guided** — Click Gather timber, wait for delivery, mine stone and choose a site. A second click on View workers centres the camera without restarting their work. Place the storehouse, press X to interrupt construction, then resume it from the guide. Six timber and four stone are spent once.
- **Manual** — Select Edwin and Elsbeth, then right-click the nearest pine. Send Aldric and Hugo to the rocks. Both markers are accessible with the guide open. Press Tab and B when materials arrive. The [building catalogue](docs/v1.8.2/build.png) leaves the clearing in view. **Camp works** holds refining, upgrades and demolition.
- **Next choice** — Check the beds or take *Bridge repairs* under Trade → Merchant orders. The same stockpile now supplies the customer. The [order card](docs/v1.8.2/delivery.png) links back to the contract when five timber are available. Deliver before closing to raise the purse from 32 to 53 silver.

The suggestion is optional and follows the current situation. Escort duty, a visit to Northgate, injuries or a food shortage can take precedence. Orders for the party use the existing command queue and can replace earlier commands. Collapsing the guide leaves the simulation alone. Menu state and the collapsed preference last only for the current session.

## Verification

All [44 checks](README.md#verification) passed with Godot 4.7.2 standard edition on Linux using the Compatibility renderer. The 22 simulation scripts ran headless and the 22 graphical scripts used a virtual display with software rendering. The new `tests/camp_ui.gd` drives the guided morning, trade and the six-person roster through on-screen controls. Set `THORNWATCH_CAPTURES` to an existing empty directory for captures at 1440 × 900. The before images come from the same opening camera and roster on v1.8.1.

Save format 23 is unchanged. A test slot from v1.8.1 contained two woodcutters, an accepted merchant order and a paused clock. Loading it in v1.8.2, saving in another slot and loading again preserved the captured state. The guide picked up the active order.

## What still needs a player

The automated checks establish that actions work. They cannot tell us whether a new player spots the next step. Watch someone find work, recognise a shortage, deliver an order, travel and find the party again without prompting. Record the first hesitation and what the player expected to happen. The production, equipment and battle screens still present many decisions at once. Their detailed layouts and the character creator remain candidates for the next usability pass. No new encounters, economy changes or campaign progression rules were added.
