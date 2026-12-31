# Crown & Hearth v1.8.0 | Thornwatch Gate

Open **F4 → Sieges** at Briarwood Pass. The [player guide](README.md#siege-of-thornwatch-gate) explains the orders. The [technical handoff](HANDOVER.md#thornwatch-gate) covers the simulation and save contract.

## Visual evidence

These 1440 × 900 captures come from the Godot Compatibility renderer. The gold circle marks the ground the attackers must control. Teal always represents the player’s side.

| Assault | Defence |
| --- | --- |
| ![The ram at the closed gate, with Torsten’s relief on the way](docs/v1.8.0/ram.png) | ![The defending company and Harland’s reserved command](docs/v1.8.0/defence.png) |
| ![Troops passing between the broken doors to reach the standard](docs/v1.8.0/breach.png) | ![Harland’s relief has arrived and remains independent](docs/v1.8.0/relief.png) |

Compare the [provisions screen](docs/v1.8.0/briefing.png) with the [withdrawal report](docs/v1.8.0/report.png). To regenerate the images, see [verification](README.md#verification).

## Reproduce the playtest

1. Start a fresh camp and save in a spare slot. Pick **one meal** and **Assault**. Call **Reserve**. Leave the wings on Advance. The escort should reach the doors at about 5 seconds and break them around 15 seconds. Save between strikes. Reload and check the gate health, remaining meals and relief timer.
2. Follow the infantry through the opening. Aim through the broken doors and then towards a tower to check the difference in sight lines. Try **Ctrl + right-click** on open ground inside the ring with companions selected. A tie clears the attackers’ capture time. They need a majority for four consecutive seconds.
3. Return to the original camp save and spend **two meals** on **Defend**. Select **Relief**, delegate and take command back. Harland retains this formation. His troops enter at 20 seconds while the braced gate still has 10 HP. An uninterrupted ram breaches it around 21 seconds.
4. Withdraw and check the report. Confirm the party returns to its previous positions and that any pending feudal muster is unchanged. Compare a regular meadow battle to check the return of normal reserve orders.

## Sample results

Four fresh-camp simulations used the same simple tactics. The companions defended the ring. Edwin moved towards the standard, closing with nearby enemies and making light attacks. The assault called its reserves immediately. Neither side used extra recruits.

| Role | One meal | Two meals |
| --- | --- | --- |
| Assault | Took the standard after a five-hit breach | Took the standard after a four-hit breach |
| Defence | Thornwatch fell | Thornwatch held |

These are individual runs. Contact timing, aim, equipment and morale affect the result. The simulations establish that both objectives can be won. They do not estimate win rates.

## Saves and limits

Format 23 reads versions 5–23. A v1.7.1 format 22 defence loaded, saved to another slot and reloaded with identical data apart from the format number. The sample included six party members, one paid soldier, an injury, active orders and a rotated camera. Keep the original file when migrating. Earlier formats were not individually retested for this release.

Thornwatch is one repeatable 20 vs 20 battle. It has a single gate, an automatic escorted ram, one capture point and one defending relief formation. The ram does not take damage. Crowded fighters can overlap the ram or one another. The gatehouse can obscure fighters at low camera angles. Orbit or tilt with the middle mouse button. Victory does not transfer ownership of land. Hardware GPU performance, long campaigns and standalone exports remain unverified.
