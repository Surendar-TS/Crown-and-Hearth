# Crown & Hearth | v2.0.0 project handoff

**Current milestone** — [A life of your own](README.md#your-first-day-alone)<br>
**Entry point** — `project.godot` → `demo.tscn` → `workshop.tscn` → `workshop.gd`<br>
**Tested runtime** — Godot 4.7.2 standard edition, GDScript, Compatibility renderer<br>
**State** — Playable single-player prototype. Save format 24 accepts versions 5–24.

**Next build** — [v2.1 • A key to the door](ROADMAP.md#next-build--v21). Build a week in Northgate around a rented room, mill work, shop stock and a promise to a customer. Keep solo and peaceful routes open. The [combat archive](COMBAT.md) preserves earlier design work.

## What changed in v2.0.0

- **Start alone** creates a fresh one-person company using the creator’s current style. Free play and Guided first day retain four founders. `workshop.new_company` builds the matching base roster before restoring hires, kits and jobs. Loading an older slot defaults to four. In solo field command, general 0 means the player leads and no delegation is available.
- **Safe passage** defaults on for a solo start. Toggle it in N. Ending protection requires returning to the pass. Escorted trips and patrol battles exclude passage. Patrols still move, camps can be charted and guarded caches stay locked. Survey uses the existing charted flags. Both camps or both victories satisfy Alda’s first job. The same quest state grants 28 silver and one standing once.
- **My stall** uses Lina’s market hours and Northgate presence. It appears as a fifth tab backed by the market speaker. The 4-silver rent and three sale quantities reset with village stock at midnight. Each buyer takes zero, one or three goods. The displayed sales total derives from the day, customer and quantity. Base prices come from `market.BUY`. Sales use `market.available` and `market.change` to protect reservations and track exports. This is a daily rental with shared stores. There are no persistent shop premises or autonomous shoppers yet.
- **Scope** remains one protagonist, one pass, one road and one outdoor village. The [roadmap](ROADMAP.md) separates the playable features from future systems.

## Start here in a new session

This folder contains the editable game, player guide, this handoff, scripts, assets, font licences and tests. Everything needed to continue development is in the repository root. The old conversation, earlier archives, screenshots and video are optional. Player saves live outside the project.

1. Clone the repository to a writable directory. Keep the directory structure and filename case. In Godot Project Manager import `project.godot`. Wait for the first asset import and press **F5**. The mostly empty editor scene is expected. The world is created at runtime.
2. Read [README.md](README.md) for the player guide, controls, recipes, quest walkthroughs, 47 regression checks and a field benchmark. Read the sections below before changing saves, the roster or simulation timing.
3. Play the short check below. Run the relevant tests before and after making changes. Choose **Start alone** for [peaceful travel and trade](README.md#your-first-day-alone), **Guided first day** for the [demo route](PLAY.md) or **Free play** for the checks below. **Load settlement** and **K** both open the local saves.
4. Keep a clean copy of the source and a separate backup of any important saves. The repository includes desktop export presets. Keep binaries, the editor cache and personal saves out of the source release. See the [packaging notes](HANDOFF-v1.8.3.md#desktop-packaging).

From a terminal with Godot on PATH, run from the directory containing `project.godot`.

```sh
godot --version
godot --headless --import
godot
```

The project declares Godot 4.4 features. Use 4.7.2 to reproduce this release. Other versions have not been verified. No .NET toolchain is required.

### Five-minute orientation

- **First morning** — Follow [the camp guide](README.md#your-first-morning) to build storage and fulfil a merchant order. Check that the guide can be collapsed and that you can find your way back to the party.
- **Field** — Free play starts at Briarwood Pass at 09:00 with four people, 32 silver, six berry portions, two meals and one bed. Click a portrait, right-click to give an order, Shift to queue, Tab for everyone and Space to pause. Try WASD, Q/E, the mouse wheel and F to centre. H opens help.
- **Progression** — Select Edwin alone, right-click a fresh pine and allow two automatic hauling trips. Use 2× if desired. Eight timber should give him 48 Forestry XP. Press P. He should be level 2, Forestry rank 2, with one unspent point. Choose Forestry, open Attributes and confirm Strength. His starting sword should now show 21 damage. Check History. A bonus costs 5 silver and locks for that person until midnight.
- **Stories** — Let the next full hour pass after Edwin earns Forestry rank 1. Click Edwin has a story. Pick one reply and switch profiles to cancel. Return to Edwin, choose a benefit and confirm. Look for the entry in History and hover the skill to check its new speed. Save and reload to verify the outcome.
- **Camp** — Select a miner for a rock. Press B with builders selected. Place the storehouse off the road for six delivered timber and four stone. Stop and resume partway through. Look at each worker’s own Building XP. I opens packs and J sets duties. L opens the armoury. The highlighted crafter earns Smithing XP.
- **Seasons** — O opens the almanac. M from there opens workshop trade. Try the [day-one wheat order](README.md#sell-your-first-harvest). The merchant leaves at 18:00 without a marketplace.
- **Production** — Open Workshops in B. Build a farm with three timber and one stone. Press Y, assign a producer and queue vegetables and stew. Look for three more meals and one spare vegetable after harvest.
- **Service** — Follow the [F3 walkthrough](README.md#serve-lord-harland). Save during the hold and test withdrawal. After two successes, command the Reed Guard as captain and check that Harland remains independent.
- **Military companies** — Follow the [F2 walkthrough](README.md#raise-a-military-company). Check both units, companion and veteran officers, mid-battle saves and the next midnight.
- **Sieges** — F4 → Sieges. [Assault and defend Thornwatch](README.md#siege-of-thornwatch-gate). Save between ram strikes and again after the breach. Confirm the relief commander, capture meter and remaining meals after reload.
- **Feudal service** — F4 → Feudal service. Swear to Harland, muster four levies and answer. Inspect the allied bows and try to order them. Repeat on defence. Verify the meal cost, levy report and favour after each call.
- **Large battles** — Press F4, choose 20 vs 20, lead the host and issue orders with Ctrl + 1–4. Call reserves, hand over command and save before they arrive. Reload, reclaim command, fight or withdraw and verify the report and camp positions. Repeat at 100 vs 100.
- **Skirmishes** — Press V, select Scouts, sound the horn, focus the Scout and press P. Save at surrender. Accept it, reload and pursue instead. Start a Warband fight and confirm Retreat. Compare reports, injuries, personal equipment and roles.
- **Combat** — V opens the briefing. Choose Duel captain and press P. Move with WASD, aim with the mouse, hold right to block, press Space to dodge and click left to counter. In a raid, click the Reaver row to focus companions. Z braces them and Ctrl + right-click orders aid. Edwin can press E beside a fallen companion. P pauses combat and opens Records outside battle.
- **Companions** — Sound the horn, select Aldric and hold Tab. Move over Protect me and release. Tap Tab for everyone, click Orders → Defend area and pick ground. Check the separate posts after a reload and press X to return to autonomous roles.
- **Persistence** — Save to a spare slot with K. Reload it and check the company, training, resources and clock. Switch to the creator with C and return to Company. Edwin’s appearance may change, but his record and equipment must survive.
- **Longer check** — Start fresh, take the N escort, defend Edric twice and continue to the village with U. Claim the patrol job, hire Sigrid if a slot is free and inspect her profile. Return using N. The player guide has exact recovery steps and trading hours.

## Creative direction and scope

The long-term goal is a full medieval life simulation in which one protagonist can live an entire life without combat. Prioritise civilian livelihoods, relationships and ownership. Let one person pursue these without followers, military service or delegated fights. Preserve existing civilian play, company management and the connection between camp life, travel and battle. Keep the setting grounded, with danger from people and scarcity. There is no magic.

The player controls Edwin directly during combat. Keep the high, rotatable camera, optional tactical pause, personal equipment, companion orders and camp controls. See [personal combat](README.md#try-personal-combat) for bindings.

The art is original, faceted low-poly 3D. The hair uses stepped shapes. Bodies are articulated skinned meshes with the slimmer v0.2 proportions. Preserve readable silhouettes at tactical distance, muted cloth colours, warm daylight, dark forest greens and brass accents. The creator is a close-up view of the same character language. The stepped look comes from mesh geometry. Avoid large changes to scale, rig proportions or the camera without checking both modes.

### What shipped in each milestone

| Version | Playable work carried forward |
| --- | --- |
| 0.1 | Modular character creator with body, face, hair, attire, equipment appearance and a local appearance slot |
| 0.2 | Revised proportions, reference outfits and group camera study |
| 0.3 | Four rigged companions, tactical camera, group selection, formations, queued orders, obstacle navigation and the campsite |
| 0.4 | Tools, wood and stone gathering, physical packs, hauling, stockpile, collaborative construction, storehouse and lantern |
| 0.5 | Three settlement saves, daylight, needs, five work duties plus Manual, berry patches, porridge, beds, cottage and cot |
| 0.6 | Repeatable camp raid, focus fire, brace, plunder, injuries, revivals, victory and defeat |
| 0.7 | Personal kits, shared rack, armour, crafting, bows, projectiles, loot and optional enemy bowman |
| 0.8 | Alternating travelling merchants, silver, daily contracts, two possible travelling hires and market stall |
| 0.9 | Continuous North Road, scouting and fog, two patrols, three caches, Edric’s outbound and return escort |
| 1.0 | Northgate village, six residents, four speakers, schedules, quests, reputation, forge patterns, local trade, inn and Sigrid |
| 1.1 | Seven individual backgrounds and traits, nine learnable skills, levels, permanent attributes, two focus slots, morale, loyalty, milestones, Records UI and saved arrow ownership |
| 1.2 | Seven companion stories, fourteen replies with lasting effects, a field shortcut, a fourth Records page and saved decisions |
| 1.3.1 | Renewable timber and stone, planks and cut stone, new duties, production targets, building upgrades, demolition and salvage |
| 1.3.2 | Wheat and vegetables, windmills, bakeries, hunting lodges, tanneries, automatic harvests, shared ingredients and production queues |
| 1.3.3 | Four seasons, changing terrain and growing rules, farmer’s almanac, workshop trade, bulk purchases and seasonal contracts |
| 1.4.0 | Direct personal combat, duels, stamina, blocking, dodging, bashing, manual archery, first aid and camera follow |
| 1.4.1 | Four persistent combat roles, eight wheel orders, coordinated rescues, defensive posts and bow spacing |
| 1.4.2 | Three camp groups, enemy morale, surrender, timed pursuit, escape, company retreat and outcome reports |
| 1.5.0 | Separate military muster, rack equipment, paid service, veterans, officers and two commandable units |
| 1.5.1 | Mercenary service as soldier or captain, a timed flank order, pay, trust and command of Harland’s Reed Guard |
| 1.6.0 | Briar Meadow, two infantry wings, archers, reserves, formation morale and orders, delegation to a companion or paid veteran |
| 1.7.0 | Optional oath, provisioned levies, attack and defence summons, limited formation command and favour |
| 1.7.1 | Irregular meadow terrain, opening camera based on wing width, command labels and three levels of detail for the local ranks |
| 1.8.0 | Thornwatch assault and defence, provisions, ram, wall navigation, relief, timed capture and siege reports |
| 1.8.1 | Separate staging lanes, ram clearance, close formation spacing and camera cutaways |
| 1.8.2 | Shared navigation, camp guidance, simpler duty assignment, separate building and upgrade tabs and a tabbed guide |
| 1.8.3 | Title, guided first day, contextual production and equipment, shared battle strip and desktop exports |
| 2.0.0 | Solo start, safe passage, surveying for Alda, daily stall rental, three customers and saved sales |

## Interface

`camp_ui.gd` owns the shared navigation and the first layer of input outside combat. Its menus clear underlying hit regions and temporarily suspend the clock. The actual pause setting stays with the company. `company_hud.gd` draws the selected panel and the dedicated battle interface. Use the same action IDs for test clicks and on-screen controls. The guide uses current stocks, tasks, sites and contracts, with no separately saved objective. See [the interface handoff](HANDOFF-v1.8.2.md).

## Thornwatch Gate

The field reuses its original indices, reserve slots, command tick and party simulation. `siege.gd` mirrors the engagement along Z. Side zero always starts south. The defender’s fourth formation has a fixed arrival at 20 seconds. Harland directs friendly relief and Torsten directs enemy relief. Both remain independent of the player's general, personal orders and pending oath. The assault reserve follows meadow rules.

`field_battle.gd` checks positions and clips sight lines against the wall band. The gate opens a 540 cm lane. The formation anchors may cross masonry, so check actual fighter positions after applying crowd avoidance. Movement through the breach uses waypoints at both faces. The ram advances at 125 cm/s with a nearby escort and strikes every two seconds at the gate. The controller checks control of the standard every 50 ms. A tie resets the four-second hold.

`siege_view.gd` builds the gatehouse and equipment. The view reads the saved ram and gate state. The camera looks slightly ahead on approach, then centres as Edwin reaches the gate. The map and the siege controller are released on exit. Keep the camp camera and formation camera separate.

**v1.8.1 movement.** Siege deployment places the wings ahead of the party and the bows behind them. The moving exclusion zone extends 120 cm to each side and 205 cm fore and aft. The AI uses corner waypoints and limits steps into neighbouring fighters. The ram nudges fighters aside over its approach. The zone disappears on breach. Old format 23 saves may place a fighter inside the ram. Preserve the saved positions at load and clear them on the next 50 ms field tick. Keep this dynamic obstacle out of static wall validation.

**v1.8.1 camera.** On a field tick or camera change, `siege_view.gd` checks chest-height rays against the fort and equipment. `siege_cutaway.gdshader` cuts a local window through nearer surfaces. The 40 view-space entries match the siege roster cap. Revisit that limit before expanding sieges. Enemies behind closed doors do not trigger cutaways. Camera tests compare the paused field snapshot before and after orbit.

## Meadow rendering

The [visual comparison](HANDOFF-v1.7.1.md#visual-evidence) shows both summons. Fresh meadow battles use the widest deployed fighter’s horizontal offset plus a margin to choose an opening size between 1180 and 4600. The wheel still reaches 500–5500. Only the fresh-entry path may set the camera.

`meadow.gd` uses the builder’s local seeded generator. Static meshes are shared between fields, while each field owns its scene nodes. Keep fences and tree trunks outside `EDGE`. No decorative object joins navigation. The party, soldiers and creator still use the original character rigs.

`field_view.gd` selects a uniform from the actor index. The same index staggers detail changes as the projected height changes. Each level keeps the shader’s vertex alpha masks for legs, weapon and guard, plus instance data for gait, attack, hit and block. The renderer needs white instance colours and nonempty culling bounds even for batches with zero visible instances. Check the very first frame after a zoom change. A second frame can hide a missing batch. All three levels cast shadows.

## Feudal military service

Use [the summons walkthrough](README.md#answer-a-summons) to compare both roles. F4 shares the camp gate with F3. Swearing creates a standing invitation. Every completed or refused call advances the sequence. Closing the panel or leaving service preserves the next call. F3 trust and pay are separate.

`fealty.gd` stores the host size in `muster`, with zero for no levy. A pending muster can coexist with a raid, commission or independent battle. Only `serving` activates the feudal rules. Spend meals once on entry. Read levy survivors before clearing the field. Defeat leaves favour unchanged. Harland remains off the field and uses the formation AI to direct his troops.

Keep `field_battle.commands` as the authority check for the HUD, actions and automatic tactics. Edwin may inspect every allied line. Only his levy and, on defence, the bows accept orders or rallies. Harland calls the reserve and retains overall command. `field_save.counts` allocates the chosen levy to West and adjusts East for the actual number of paid and personal fighters. The total per side and all combat indices stay stable. Apply the oath before restoring the field so troop offsets and command rights agree.

## Large battles

Read the [field guide](README.md#fight-at-briar-meadow) for controls. F4 uses the same camp and escort gate as service. It cannot start under contract. The campaign clock, jobs and travel simulation stop while the temporary map is active. Beginning combat cancels personal work as in raids. Restore the camp map, navigation and camera on every exit. The local troops never enter the hire list, equipment rack or payroll.

The first indices belong to the personal party and paid soldiers. `raid.first_guest` ends this group and limits aid. Local allies fill the remaining indices below `raid.first_foe`. The red host occupies the upper half. Waiting reserves have indices from the start. Only a waiting reserve can enter. Keep these indices stable for arrows, formation captains, targeting, saved states and general selection.

`field_battle.gd` updates formation objectives every 0.2 seconds. A shared anchor carries each line's rank offsets. A 160 cm spatial grid supports avoidance, attacks and picking. Local troops step at 20 Hz and check targets more often near Edwin. The party and paid units retain the regular raid tick, personal weapon timings and career hooks. The camera only changes rendering and manual aiming. MultiMesh batches use per-instance gait, windup, shield and hit values. Close, intermediate and distant meshes share the same actor state.

## Seasonal farming and trade

The [seasonal guide](README.md#seasonal-farming-and-trade) covers timings and prices. The day counter is zero-based internally. The same midnight changes both the visitor and the season. Each season spans two days. The eight daily premiums and bulk contracts follow the demand array in `market.gd`. Keep this rotation aligned with the year. The almanac pauses the world. Its buttons switch to live Production or the paused Workshops tab at the travelling market.

Sowing checks eligibility at dispatch and completion. An unfinished wheat batch that crosses into winter retains its order. Set `harvest_size` and the deadline only at planting, then clear both after harvest. Winter delays new wheat until spring and permits vegetables on tier II and III farms. Check for a standing crop before applying seasonal restrictions. The growing timer and harvest size survive upgrades, season changes and reloads.

Market IDs 0–9 remain shared with Northgate. IDs 10–15 address production stock and 16–17 address refined stock. New trade and contracts are exclusive to travelling merchants. When selling or delivering, use `market.available` to protect ingredients reserved by active and travelling workers. Subtract a batch only at successful completion. Bulk trades check the full quantity, balance and purse before any transfer. Order 2 is the daily demand contract. Its payout uses the same one-time state and closing rules as the two original requests.

## Farming and production

The [player guide](README.md#farming-and-production) lists costs, yields and timing. The Workshops tab adds recipes 5–9 to B. Y opens a live production panel. Clicking a name toggles Producer duty (8) through the same assignment path as Jobs. Recipes use task IDs 9–17, in the order of `production.gd`’s JOBS array. Keep the row order stable across saves.

A completed workplace registers its tasks in both Production and Labour. Keep the watchfire at its original position. Snares use a lodge job reference and route the worker to a nearby pine. Each production station takes one production task at a time. Active and queued worker tasks reserve inputs and batches. Dispatch scans ripe plots first and then cycles through available orders from the saved cursor. An order is spent only when the worker succeeds. Interruption releases the reservation and leaves the order available. Demolishing an occupied station drops its assignments and any standing crop. The shared orders and unspent ingredients remain.

A farm stores crop −1 for empty, 0 for wheat or 1 for vegetables. Planting consumes the order. The same task becomes a free harvest once the field matures. Field maturity and lodge resets use absolute simulation deadlines. Upgrading a facility keeps the existing service until the tier changes. A windmill’s sail angle comes from the game clock.

## Settlement foundations

Follow the [player walkthrough](README.md#settlement-foundations) to upgrade the storehouse. The left half of B is drawn by `works_panel.gd`. Jobs and Build stay live. Use Space to pause. `labour.gd` handles the work, upgrade costs, salvage and services. `settlement.gd` dispatches Sawyers (role 6) and Masons (7). Shift-click sets a duty for the selection. Production tasks 7 and 8 share the original rack position with drop-off task 3. Resolve by kind and position. Exclude production tasks from world markers. Count active and queued batches before assigning work. At completion check delivered stock again, spend one unit and award 6 base Building XP.

A site keeps the completed tier while an upgrade is underway. Tier 0 means the first structure is unfinished. Progress below 1 means work remains. Restore with `apply_tier` to reconstruct the existing service without finishing an upgrade. During play update the bed or depot in place to keep reservations. The best storehouse speeds up processing. Other effects belong to the individual site. See the player guide for costs and effects.

Demolition requires a separate confirmation. It removes current and queued jobs for that footprint, preserves unrelated orders and releases the associated service. Navigation counts overlapping clearance margins so removing a site leaves adjacent obstacles intact. Salvage returns half of each paid material, rounded down, including unfinished work. Subtract raw refunds from spent. Do not reverse processing when returning upgraded materials.

## Companion stories

[README.md](README.md#companion-stories) lists each requirement and reward. [stories.gd](../../stories.gd) holds the dialogue, requirements and effect names by stable profile ID. Keep both profile and reply order stable. Each reply stores its label, effect key and ending. Progression checks eligibility in `hourly` outside combat. The clock starts at 09:00, so the first possible unlock is 10:00. No panel opens automatically. Simultaneous unlocks share the field counter. Records opens at Skills with P, and the Stories shortcut opens the first waiting story.

`career.action("answer", index)` requires an open Story page and a waiting request. A second click on the same reply commits it and logs the decision. The story survives the twelve-entry history limit. Work bonuses add 0.15 to the matching multiplier. Damage and aid use personal career modifiers. Armoury computes protection and quiver size. Raid sets arrows on spawn and restores the saved remaining count on reload. The HUD uses the same capacities. See `tests/stories.gd` for checks of all fourteen effects.

## Progression rules and balancing

These are the current prototype tuning choices. The primary rules live in [progression.gd](../../progression.gd). [record_book.gd](../../record_book.gd) draws the four pages. The HUD displays level badges and an unspent point count. Opening P with one field selection inspects that person. With a group it remembers the last person viewed. Browsing does not change field orders or selection. Portraits, 1–6 and left/right keys select a record. The two buttons on the model turn it. Esc and P close the book. In the creator P still opens the outfit gallery.

### Identity

Roster positions are zero-based and follow hire order. Profile IDs are permanent. The founding IDs are 0 alone or 0–3 together. Recruits always use **4 + market hire ID**, even in the second slot. A solo founder can hire all three. A group can hire two. No dismissals yet.

| ID | Companion | Origin | Strength / Finesse / Resolve | Trait and +2 XP skill |
| --- | --- | --- | --- | --- |
| 0 | Edwin | Millwright’s son | 3 / 2 / 4 | Resourceful · Building |
| 1 | Elsbeth | Hedgerow healer | 2 / 4 / 3 | Eagle-eyed · Foraging |
| 2 | Aldric | Garrison veteran | 4 / 2 / 3 | Steadfast · Melee |
| 3 | Hugo | Keeper’s apprentice | 2 / 4 / 3 | Patient · Archery |
| 4 | Rowan | Woodland scout | 2 / 4 / 3 | Sure-footed · Forestry |
| 5 | Ansel | Quarry foreman | 4 / 2 / 3 | Industrious · Mining |
| 6 | Sigrid | Northgate guard | 3 / 2 / 4 | Protector · First aid |

### What earns XP

Only successful actions count. Orders, walking, hauling, missed swings and failed crafts grant no experience. Combat credit belongs to the attacker, first aid credit to the helper and crafting credit to the person highlighted in L. Trade focus and standing duty are independent.

| Skill index | Credited event | Base XP | Attribute | Effect when focused |
| --- | --- | ---: | --- | --- |
| 0 Melee | Land a melee hit, including a backup knife | 6 | Strength | +3 melee damage |
| 1 Archery | Arrow hits its intended enemy | 9 | Finesse | +3 arrow damage |
| 2 First aid | Complete a revival | 18 | Resolve | Revive to 50 HP instead of 35 |
| 3 Forestry | Harvest one timber | 6 | Strength | +20% base work speed |
| 4 Mining | Harvest one stone | 6 | Strength | +20% base work speed |
| 5 Building | Contribute one second of base recipe work | 5 | Strength | +20% base work speed |
| 6 Foraging | Collect a berry portion | 8 | Finesse | +20% base work speed |
| 7 Cooking | Finish watchfire porridge | 12 | Finesse | Four meals instead of three |
| 8 Smithing | Craft one rack item | 15 | Finesse | Save another timber, minimum cost one |

- Production grants 8 base XP per successful step. Planting, harvesting and hunting use Foraging. Milling, baking, stew and roast use Cooking. Tanning and sewing use Smithing. Cooking focus adds one portion to each meal batch. Smithing focus speeds tannery work.
- Each award adds **1** if the linked attribute is at least 4 and **2** if the trait matches. Loyalty at least 70 adds 1. Loyalty below 30 subtracts 1. Hugo’s opening arrow gives 9 + 1 + 2 = 12 XP on impact.
- Skill ranks 0–5 start at **0, 20, 40, 80, 130, 200** XP. Each skill caps at 200. Total XP is the sum of the nine values. Level is `min(10, 1 + floor(total / 40))`. Skills keep improving after level 10. A single mastered skill brings a beginner to level 6.
- One point per level after the first, nine points maximum. Available points equal level minus one minus all investments. Each attribute accepts four investments. The second click confirms a permanent choice. Switching profiles or pages cancels the pending choice. No respec is implemented.
- Rank 2 unlocks a specialisation. One combat skill (0–2) and one trade (3–8) may be active together. A new choice in a category replaces the old one at no cost. Bonuses apply only to the matching action.
- Work speed uses an additive multiplier of `1 + 0.02 × attribute + 0.06 × rank + morale modifier + speed focus + story bonus`. Cooking gains rank speed but its focus grants food. Construction credits the actual change in site progress times the recipe duration. The fractional remainder stays with each builder across interruptions, sites and saves.
- Smithing is instant. Rank 1 saves one timber on recipes costing three. Rank 3 also saves one stone if the base cost is at least two stone. Rank 5 extends the timber discount to recipes costing two timber. Focus can reduce timber by one more. The displayed price and actual deduction use the same function.
- Invested Strength or Finesse adds one damage per point to melee or arrows respectively. Base attributes affect learning and work. The attack period is multiplied by `1 − 0.02 × matching rank`. First aid takes `3 − 0.2 × rank − 0.1 × invested Resolve − story bonus` seconds. Forge patterns stack with personal bonuses. Injury penalties apply in combat after calculating full damage.

### Morale, loyalty and history

Everyone starts with 65 morale and 55 loyalty. Both stay within 0–100. Morale of 80 or above adds 0.10 to the work multiplier. Below 35 it subtracts 0.15. Loyalty affects learning. Personal companions draw no wages. Military pay is separate. There are no desertion rolls.

Every simulated hour, sleeping gives +5 morale. Otherwise a healthy companion gets +1. Count one need for each of food below 25, rest below 25 and HP below 50. With any need, lose `max(1, 5 × needs − Resolve)` morale. After that calculation, morale of at least 80 gives +1 loyalty, while morale below 35 costs 2 loyalty.

| Event | Morale | Loyalty |
| --- | ---: | ---: |
| Eat a meal | +4 | 0 |
| Inn rest for each local companion | +8 | +1 |
| Gain a skill rank | +3 | +1 |
| Victory / defeat | +8 / −12 | +2 / −3 |
| Still down at the end of a battle | −8 extra | 0 |
| Revive someone / be revived | +6 / +8 | +2 / +4 |
| Pay 5 silver in History, once per person per day | +12 | +6 |

History keeps the newest 12 milestones with camp timestamps, six per page. It records joining, ranks, levels, training, focus, bonuses, story decisions, rescues and battle outcomes. Victory and times-downed totals are separate. A revived casualty still counts as having fallen. The short biography is fixed per identity. Frequent focus changes can push old events out of the rolling log.

## Source map

All paths below are relative to this folder. Scripts are loaded directly with `preload`. Most game content and UI are generated from code, so use the script names when looking for a feature in the editor.

| File | Responsibility and useful starting points |
| --- | --- |
| `demo.tscn`, `title.gd`, `feedback.gd` | Opening menu with live character, slot selection and procedural ambient and action sounds. The base workshop scene still opens at camp for tests. |
| `project.godot`, `workshop.tscn`, `workshop.gd` | Entry scene, shared camera, lighting, creator/field switch and replacement of the entire company on load |
| `interface.gd` | Creator UI, input routing, style changes, preset gallery and appearance file |
| `builder.gd`, `figure.gd`, `studies.gd`, `ground.gd` | Mesh primitives, character parts and palette, reference looks and workshop display ground |
| `marcher.gd` | One moving actor, 13-bone skeleton, weights, poses, locomotion, hand equipment, bow arm, health, needs and order state |
| `company.gd` | Simulation owner. Start with `begin`, `_physics_process`, `step`, `input_event`, `action`, `order` and `plan` |
| `camp_ui.gd` | Camp navigation, guidance, supply strip, selection, duty picker and help pages |
| `company_hud.gd` | Drawn controls, hit regions, camera overlays, minimap, portraits, shared outfit viewport and panels |
| `progression.gd`, `stories.gd`, `record_book.gd` | Stories, profiles, learning, modifiers, history, validation and Records display. Look for `career` in the other scripts |
| `road.gd`, `trails.gd` | Pass scenery, camp positions, obstacle footprints and A* grid. The grid script is distinct from the expedition system |
| `labour.gd`, `craft.gd` | Order queues, approaches, extraction, hauling, costs, placement, staged construction, prop geometry, tools, arrows and lights |
| `works_panel.gd` | Material targets, tier benefits, site selection, upgrades and demolition |
| `production.gd`, `production_panel.gd`, `production_art.gd` | Recipes, station registration, dispatch, progress, ingredient storage, batch controls and workshop geometry |
| `settlement.gd` | Camp clock, meals, rest, beds, foraging, cooking and idle duty dispatch |
| `armoury.gd` | Personal kits, equipment transfers, shared rack, effective damage and protection, smithing prices, crafting and spoils |
| `siege.gd`, `siege_view.gd` | Gate, ram, escort, relief, capture, siege validation and fortification meshes |
| `fealty.gd`, `field_battle.gd`, `field_panel.gd`, `field_save.gd`, `field_view.gd`, `meadow.gd` | Oath and summons, formation authority, host simulation, briefing, saves and batched rendering |
| `service.gd`, `service_panel.gd` | Commission eligibility, objectives, temporary allies, command authority, payment, validation and service UI |
| `military.gd`, `military_panel.gd` | Enlistment, pay, unit membership, command, deployment, military save validation and HUD |
| `personal.gd` | Roster slot zero, camera-relative movement, mouse aim, defence, stamina, attack timing and player pose |
| `raid.gd` | Camp and field encounters, combat AI, attacks, shots, aid, loot timer, result and combat restore |
| `skirmish.gd` | Enemy types and lineups, morale, surrender and retreat choices, pursuit and loot |
| `companions.gd` | Role defaults by profile ID, companion decisions, post assignment and rescue coordination |
| `orders.gd` | Battle roster, order wheel, tap and hold input and target selection |
| `seasons.gd`, `seasons.gdshader`, `almanac.gd` | Calendar, planting eligibility, growing time, yield, seasonal landscape and illustrated guide |
| `market.gd` | Travelling stock, contracts, silver, hire order, recruit setup and material trade accounting |
| `expedition.gd`, `northland.gd` | Road journal, fog, travel, patrols, escort, caches and northern meshes |
| `village.gd`, `borough.gd` | Northgate access, NPC schedules, dialogue, quests, trading, reputation, inn, forge and village geometry |
| `snapshots.gd` | Slot paths, validation, capture, restoration and migration |
| `tests/*.gd` | Standalone SceneTree scripts using the real game scene. The controls tests inject input through the viewport |

`valley.png` supplies the workshop backdrop. Cinzel and EB Garamond ship under the SIL Open Font License. Keep both licence text files in `fonts/`. Preserve the source assets, `.import` sidecars and `.gd.uid` files. Godot regenerates the `.godot/` directory locally.

### Data flow and invariants

**Time and input.** Company owns simulation time. One game hour takes 16 simulated seconds, one day 384 seconds. Speeds are ½×, 1×, 2× and 8×. The physics loop subdivides fast speeds and exits when a fight or event pauses. The creator, help, ledger, briefing, armoury, muster roll, service briefing, market, expedition journal, village, almanac and Records stop simulation. Packs, Build, Jobs and Production allow it to run. Use the simulation clock for gameplay and wall time only for presentation. `step` advances directly, even from tests while paused. Test the modal gate through `_physics_process`.

**UI.** The design space is 1440 × 900, scaled with aspect kept. The default window is 1296 × 810. Input routes through Interface and Company. The HUD registers action strings against rectangles during drawing. A new modal should block world input and time, preserve the underlying pause state and clear drag/rotation state. After opening a panel in a test wait for a process frame and a rendered frame before clicking. Records shares the outfit viewport with Gear.

**Roster.** Keep `members`, `TITLES`, `styles`, `gear.kits`, `career.records`, portraits and combat indices aligned. Initialise the settlement clock before creating records because joining writes a timestamp. `market.enlist` is used by both hiring interfaces and by restoration. Store lasting identity outside the replaceable Edwin rig. Rebuilding a model must preserve orders, HP, personal kit, goods and career.

**Movement.** World units are centimetres. Map Vector2 coordinates mean world X and Z. The navigable bounds are X −1900 to 1900, Z −7700 to 1900. Use `nav.bound` and the same physical footprints for art, placement and pathfinding. The 25 cm A* grid prevents diagonal corner cutting. Formation slots are destinations. The group can split to navigate obstacles. Each marcher pairs every `targets` entry with a `jobs` entry, including null for plain movement. The active task is `current`. Replace orders through `work.cancel` to clear reservations and routes correctly.

**Work.** Task IDs 0–8 are wood, stone, build, drop, forage, cook, rest, saw and cut. A pack holds four units. A pine yields eight, a rock six. Only delivered stock is spendable. Each resource follows this conservation rule.

```text
initial supply + renewed = remaining nodes + carried goods + stock + spent + exports − imports
```

Deduct construction materials once at placement. Preserve site progress across Stop. A finished storehouse adds a depot, a lantern adds light, a cottage adds two beds, a cot adds one and a marketplace improves trade. Camps have one starting tent bed. Reservations include current and queued sleepers. A patch regrows eight game hours after depletion. Pines take 24 hours and rocks take 36. Only depleted nodes need timer checks. Automatic work resumes between direct orders. A duty may trigger rest below 24 energy or 50 HP. Manual characters need explicit sleep orders.

**Military companies.** Keep soldier enlistment order and names stable. A unit is Oak (0), Hart (1) or reserve (−1). An officer is absent (−1), a companion profile (1–6) or a soldier (7 + enlistment index). A veteran must belong to the unit they lead. The officer bonus checks the live actor’s health and distance. Issued gear leaves the shared rack and soldiers do not use personal bags. The [player guide](README.md#raise-a-military-company) lists costs, XP, bonuses and orders.

**Mercenary service.** F3 contracts are optional group fights at Briarwood Pass. Keep contract role separate from personal skill and military promotion. Soldier service skips the paid muster. Captain service requires a paid unit or 2 trust. Only captains with 2 or more trust may order the two guards. Under Harland they screen him, then advance if he falls. Never apply the guard buttons to Harland. Combat uses the Warband lineup without changing the regular raid choice.

Advance the 2.5-second hold only in the fighting phase. Leaving the 145 cm radius or falling interrupts the hold until it is complete. Resolve the commission in `raid.finish` exactly once, including after pursuit. A victory with the hold completed pays 12 or 20 silver and grants 1 trust. Other outcomes pay nothing and cost 1 trust. Clamp trust to 0–5. Combat XP, injuries and victory effects still apply. Skip loot and stockpile losses. Restore camp positions, remove temporary allies and clear the contract after settlement.

**Combat.** Personal roster indices come first, followed by deployed soldiers in enlistment order, Harland and his guards during service, then the enemy band. `raid.first_guest` marks the end of paid troops and `raid.first_foe` the end of all allies. Duels skip the military muster. Only Edwin participates in duels. His health and experience carry over. Other companions sit out and receive no victory or morale changes. During group combat keep slot zero out of companion orders. Always use `raid.first_foe`. Entering combat clears orders and preserves duties. Combatants can interrupt wind-ups. A melee hit checks range and line of sight again at impact. Bows have eight arrows per fight (ten with Hugo’s quiver choice) and a knife at close range or when empty. Shots store owner, target, original aim, travel time and damage separately from the mesh. A target moving more than 55 cm from aim evades the shot. The owner earns XP on impact. Never award again while restoring a shot. Blocking halves incoming damage before armour. Edwin needs a buckler, a frontal attack and at least 12 stamina. Companions use their existing brace behaviour. Below 50 HP movement and outgoing damage are reduced by 20%. A lost fight can cost three meals. Unrevived companions get back up at 20 HP. Sleep heals three HP per second.

**Skirmishes.** Keep the group IDs and lineup order stable. North Road contact overrides the camp selection for that encounter. Morale starts at 60, 90 or 100. Each fraction of total HP lost and each fraction of the band down costs up to 65 points, plus 25 for losing the Captain. Derive this from current health on each check. Resolve a wipe or looting before testing morale. During an offer or retreat confirmation, freeze the entire simulation and release held controls. In pursuit, survivors use saved posts as escape destinations and make no new attacks. Remaining enemies escape after eight seconds or when pursuit ends early. Only `raid.finish` settles a fight. It applies career, loot and road effects once and keeps the saved report. Escaped enemies keep their loot. A voluntary retreat follows the loss path.

**Companion decisions.** Match roles to `career.records[i].id` and keep the saved enum order stable. The wheel sends Attack and Hold here through the existing lock and brace commands. Follow, Protect, Defend, Fall back and Help wounded use `states[i].order`. Fight freely clears both paths. Fall back ends in a brace. Damage that downs a helper or a new command releases the casualty. Check for an existing helper before assigning anyone else, including Edwin. Free medics check for danger near themselves and the casualty before setting out. Help wounded accepts the risk and stays active after revival.

**Equipment and economy.** Personal bag counts include worn items. The rack contains unassigned gear. Creator clothing and sidearms are cosmetic. Gameplay damage and defence come from the kit, personal progression and village patterns at use time. Never bake modifiers into base items. Crafting increases `work.spent`. Victory loot goes to the rack once. Marta and Oswin alternate daily with a fresh purse of 100 silver. Orders use 0 available, 1 accepted, 2 paid and 3 expired. The travelling market opens 08:00–18:00, extended to 21:00, 22:00 or 23:00 by the stall. The village market has its own stock and 120-silver purse. Both draw from the same camp inventory.

**Travel and town.** N and U march orders replace work and switch duties to Manual. Edric stops at waypoint 3, the gate. Waypoint 7 is the village. The 144 × 170 shroud stores one byte per 50 cm cell. The field, minimap and journal share discovery. Camera travel alone reveals nothing. Patrol visibility is separate. Patrols follow the clock until Raid takes over. Protect the cart from eight seconds of uncontested looting. Each cache and each escort leg pays once. The escort pays 34 silver north and 26 back. A party member in town grants local service access. Inn rest applies only to those present. Quest rewards are 28, 18 and 22 silver. Completed quests raise reputation, reducing tavern fees and pattern prices. Check README for hours and individual rewards.

## Save contract and compatibility

Use **K** for three local settlement slots. Overwriting and loading require confirmation. There is no autosave. Use Godot’s **Project → Open User Data Folder** to find `user://briarwood_1.dat`, `briarwood_2.dat` and `briarwood_3.dat`. The creator’s S key writes `user://character.json` independently. A settlement stores its own leader style. Loading a camp leaves the separate appearance file intact. Changing the project name changes the default user-data location.

**Backup before migration.** Copy the slot files with the game closed. Open the original in v2.0.0 and write the result to another slot. Check the party, camp and jobs after reloading. An older game may reject a v2.0.0 slot. To roll back, use the previous build with the untouched backup. Moving only the project folder to another computer carries no saved playthrough.

| Save version | Restore behaviour in v2.0.0 |
| --- | --- |
| 5 | Camp, leader, clock, needs, tasks and building state. No active raid |
| 6 | Adds battle state. Pre-7 characters receive the original melee loadouts and starter rack |
| 7 | Includes gear, loot and projectiles. Pre-8 camps receive default market state and 32 silver |
| 8 | Includes hires, market and material trade. Older travel state starts unexplored |
| 9 | Includes expedition and battle context. Preserve the southern edge of the old 144 × 132 fog mask by adding 38 rows at the north |
| 10 | Includes village progress, patterns, rumour, local stock and possible Sigrid hire |
| 11 | Adds records in roster order and shooter index for new arrows. Versions 5–10 get level 1 records and a dated entry marking the start of recordkeeping. There is no retroactive XP. An old arrow can still hit but gives no credit without a known owner |
| 12 | Adds integer `story` to each career. −2 means locked, −1 waiting, 0 or 1 the confirmed reply. Older saves start locked and use existing achievements at the next hourly check outside battle. Version 11 retains all career data |
| 13 | Adds site tier, per-node regrowth deadlines, refined stock, refill goals and renewal totals. Earlier saves default to tier I for finished buildings and zero for unfinished sites. Empty nodes start a full timer at the restored clock. Initial goals are four each |
| 14 | Adds six ingredient counts, nine order counts, dispatch cursor, site crop and deadline. Older saves start with empty production queues and ingredients. Register workplaces before resolving unit tasks |
| 15 | Stores planted yields, 18 merchant stock counts and three orders. The calendar follows the saved clock. Format 14 keeps its original four wheat or three vegetables and deadlines. Older markets retain their original stock and orders and receive the visitor’s additional workshop goods and one new request |
| 16 | Adds duel state and player stamina, regeneration delay, facing, dodge direction and time, heavy attack and bash flags. Old raids preserve committed attacks and retire automatic pursuit for Edwin. Opening K clears held inputs. |
| 17 | Adds `battle.roles` by profile ID and `order` and `post` per combatant. Older slots receive role defaults and free behaviour alongside any previous target locks, guard, movement and aid. The wheel and unconfirmed targets are transient. |
| 18 | Adds `battle.skirmish` with the camp group, battle phase, remaining pursuit time and outcome summary. Combatant and arrow indices use the actual lineup. Format 17 and earlier default to Raiders for group fights. Retreat confirmation is transient. A pending surrender remains paused on reload. |
| 19 | Adds `military` with soldier records, officer IDs, battle report, muster day, unit orders and deployed actors. Earlier slots start with no soldiers. Rebuild deployment from paid dates and assignments on the **muster day**, even if the clock has crossed midnight. |
| 20 | Adds `service` with trust, commissions fulfilled, earnings, active role, hold timer, standard position, camp positions, guard order and three temporary actors during service. Earlier slots start with no contract or trust. |
| 21 | Optional `battle.field` stores the active meadow, home positions, camera, troop values, timing, formations, general and reserve arrivals. Rebuild rank offsets and the spatial grid on load. Earlier saves have no field. |
| 22 | Adds `fealty` with oath, muster, active duty, calls answered, victories, refusals, favour and report. Versions 5–21 start unsworn. Existing meadow battles remain independent. |
| 23 | Adds optional `battle.field.siege` and `battle.siege_report`. Validate provisions, gate damage, timing, relief side and actor positions. Restore siege state before field deployment. Earlier slots have no siege. |
| 24 | Adds `founders` (1 or 4), `trail.passage`, `village.renting` and `village.sales`. Earlier saves retain four founders, standard patrol behaviour and an unrented stall. |

**Storage.** `snapshots.gd` captures value data, serialises it with Godot’s Variant format and prepends a 32-byte SHA-256 checksum for corruption detection. The writer flushes a temporary file before renaming it. Read checks include length, checksum, version, required collections, hire uniqueness, roster sizes, paired jobs, valid profile IDs, XP and point limits, focus category and unlocks, log structure, story state and arrow owner bounds. Treat these as local game files. The checksum does not authenticate a sender.

**Load sequence.** Workshop queues the old company for deletion and constructs a fresh company and map with the saved founder count. Restore world values, pantry, resource depletion and sites with their obstacles. Recreate hires in order. Install career records or initialise older ones. Restore unit fields and resolve task references by kind and map position. Apply gear, expedition, village, military, service and oath state before spawning an active battle. Rebuild meshes from values. Tests that retain references must bind them again after loading.

**Career payload.** Each record stores `id`, `story`, nine `skills`, three `spent` values, two `focus` indices (−1 means empty), `morale`, `loyalty`, `paid` (zero-based market day or −1), `work` (fractional build credit), `wins`, `downs` and `log` rows of timestamp and text. Levels, points, traits and effective stats are derived. Open panels, pending training and story confirmations, notifications and unplaced previews are transient.

**Compatibility hazards.** Resource quantities depend on original map order. Keep northern decorations out of the labour array. Stable positions matter for existing queued work. Do not reorder IDs for recipes, skills, gear or recruits without explicit conversion. If changing the schema, bump the format, keep readers through 23, update validation and test earlier versions with copies. Reordering initialisation can break hire identities, a field battle’s cargo target or the first timestamp.

### Field performance

See [v1.7.1 measurements](HANDOFF-v1.7.1.md#performance) for the comparison with v1.7.0. The older v1.6.0 results below used a different host.

Reproduce with [the two benchmark commands](README.md#verification). One Linux cloud run used Godot 4.7.2 Compatibility, an AMD EPYC 9V45 host with a two-CPU quota and Mesa 25.0.7 llvmpipe on a virtual X display. The same script calls reserves, moves Edwin, hands over command and resumes it when available. It compares formation orders, morale, strength and phases every two simulated seconds, plus final reports and party health. All five headless pairs matched through resolution. The graphical pairs matched through 6.5 simulated seconds.

Values are mean / 95th percentile milliseconds. Headless costs cover each 1/60 s simulation step over a complete battle. Graphical costs cover 30 consecutive 1440 × 900 frames around first contact, one simulation step per frame. Camera sizes are 1050 close and 5000 wide.

| Per side | Simulation close | Simulation wide | Frame close | Frame wide |
| --- | --- | --- | --- | --- |
| 20 | 0.16 / 0.41 | 0.15 / 0.39 | 182 / 208 | 167 / 194 |
| 50 | 0.32 / 0.97 | 0.31 / 0.94 | 214 / 242 | 164 / 175 |
| 100 | 0.54 / 1.93 | 0.51 / 1.91 | 286 / 319 | 173 / 183 |
| 250 | 1.49 / 5.46 | 1.46 / 5.40 | 353 / 414 | 206 / 233 |
| 500 experimental | 3.07 / 11.18 | 3.10 / 11.56 | — | — |

Software rendering was too slow for fluid personal combat at every size. Skipping offscreen instances and reducing distant geometry lowered average 250-per-side frame times from 805 to 353 ms close and 700 to 206 ms wide in this environment. Verify sustained responsiveness on a hardware GPU before raising the playable cap. Check crowding where the wings converge and where reserves cross archers. The open meadow has no narrow gates. Chokepoint navigation, remote group simulation and hardware GPU performance remain untested.

## Verification and release

**v2.0.0** passed the life, village, expedition, market, settlement, stories and field simulations on Linux. The life_controls, village_controls and demo scripts passed with the Compatibility renderer, software graphics and dummy audio. A format 23 slot written by v1.8.3 with Ansel hired loaded and saved as format 24. This was a targeted run. The full historical save matrix, extended economy balance, sound and Windows remain unverified.

**v1.8.3** connects the title, creator, first day, workshop and title reload in `tests/demo.gd`. See the [demo checks and limitations](HANDOFF-v1.8.3.md). Save format 23 is unchanged. Walkthrough progress is local to the running session.

**v1.8.2** passed 22 simulation and 22 graphical checks on Linux with Godot 4.7.2 Compatibility. Both manual and guided gathering reached a finished storehouse. A v1.8.1 save with two workers and an accepted trade order matched after loading and saving again. See the [camp comparisons and remaining usability questions](HANDOFF-v1.8.2.md).

**v1.8.1** passed the siege simulation, spacing and graphical control checks under Godot 4.7.2 Compatibility. Both attacking wings crossed the breach in all four provision and role combinations. A v1.8.0 assault saved with overlapping troops loaded unchanged, cleared the ram on the next field tick and continued through a second save and reload. See the [playtest results and comparisons](HANDOFF-v1.8.1.md).

**v1.8.0** adds a headless siege simulation and a graphical control check. Both passed on Linux with Godot 4.7.2 Compatibility, alongside the existing field, fealty, skirmish, personal, companion, raid, military and service checks. A six-person v1.7.1 defence migrated through format 23 with its orders, paid soldier, health, command rights and camera intact. See the [siege playtest](HANDOFF-v1.8.0.md) for sample outcomes and limitations.

**v1.7.1** passed all 20 simulation and 20 graphical control checks on Linux with Godot 4.7.2 Compatibility. The two field control checks cover the opening camera, wheel input, eight orbit angles, both zoom directions, stable uniforms, first-frame visibility, picking, four and six party members, paid orders, delegation, reserves and the return to camp. A format 22 defence created on v1.7.0 matched in full after loading, saving and loading again. The camp PNG matched byte for byte. See the [eight comparisons and measurements](HANDOFF-v1.7.1.md) for the capture procedure, performance limits and parity checks.

**v1.7.0** passed 20 simulation and 20 graphical checks on Linux with Godot 4.7.2 and the Compatibility renderer. The headless field benchmark matched both camera distances through 250 per side. A format 21 save from v1.6.0 kept its paid deployment, general, Hold order and incoming reserves through a format 22 round trip. The new tests cover provision shortages, a pending muster, restricted orders, both summons, the full twelve campaign fighters, favour, release and independent command.

Scripted playthroughs of both calls finished at all four sizes. The smallest attack was sensitive to timing. A fresh party lost with a direct advance but won with the companions braced and a switch to shield wall after three seconds. Levy losses were high even in victories. These are sample runs. Check balance with human players before adjusting the costs or adding lasting casualties.

**v1.6.0** passed 19 simulation and 19 graphical checks plus the benchmark above. New coverage includes four and six party members, a veteran general, reserve arrival across a reload, an arrow in flight, control handover, a fallen commander, rout and surrender, a 250-per-side save, withdrawal, camp restoration and a subsequent duel. A format 20 save made on v1.5.1 during a captain commission retained its hold progress, paid deployment and Oak order through a format 21 round trip.

**v1.5.1** passed all 18 simulation and 18 graphical scripts on Linux with Godot 4.7.2, Compatibility and a virtual X display. Service checks include a pause mid-order, a household arrow in flight, a surrender reload, an interrupted hold, pay without duplication, defeat, retreat, lost trust and detachment authority with and without a personal unit. A v1.5.0 Warband save migrated through format 20 with a soldier’s arrow, target and Hold order intact.

**v1.5.0** passed all 17 simulation and 17 graphical scripts on Linux with Godot 4.7.2, Compatibility and a virtual X display. The military tests cover equipment exchanges, daily pay, a save across midnight during arrow flight, a fallen officer, aid, promotion, both unit controls, a full party with six soldiers and a North Road retreat. A v1.4.2 Warband save retained its focus order and arrow ownership through a format 19 round trip. The full six-soldier force still faces at most five enemies. Difficulty and long-term wage balance need playtesting.

**v1.4.2** passed all 16 simulation and 16 graphical scripts on Linux with Godot 4.7.2 and the Compatibility renderer. A v1.4.1 raid saved with an arrow in flight retained roles, orders, targets and the shot through a format 18 round trip. The new checks cover a saved surrender offer, pursuit and escape, four- and six-person controls, the fifth enemy’s shot, retreat costs and escort cancellation.

**v1.4.1.** All 15 simulation and 15 graphical scripts passed on Linux with Godot 4.7.2 and the Compatibility renderer. A raid saved with v1.4.0 retained its focus attack and gained role defaults, then loaded again from format 17. The six-person checks cover rescues and movement to defensive posts through a save and reload. The v1.4.0 combat tests cover duel and raid input, stamina, camera follow, timing, shield defence, aid and saves during a swing, dodge and arrow flight. A v1.3.3 slot captured mid-swing loaded in v1.4.0, awarded hit XP and round-tripped into format 16.

**Earlier releases.** All **thirteen simulation scripts and thirteen graphical scripts passed** on Linux in Godot 4.7.2 with the Compatibility renderer for graphics. The seasonal test advanced across the full year and checked planting, harvests, winter restrictions, spring recovery, saved yields, bulk trades, stock reservations, daily premium orders and expiry. A real v1.3.2 save with both crop types and active production reloaded in format 15 and completed its pending orders. A fresh camp bought building supplies, built a farm, grew four wheat and delivered Spring seed for 19 silver before closing. The production check ran two plots and two hunts through all nine recipes, producing 21 meals, a spare vegetable and one gambeson. It also covered both upgrades on every workshop, interrupted milling and reloads. A v1.3.1 camp retained a tier II storehouse, supplies, careers and time through a version 14 round trip. A fresh camp gathered two pines and one rock, processed three planks and two cut stone, upgraded a storehouse to tier II and kept the faster batch time after reloading. The v1.3.1 migration check used a real v1.2 save with a felled tree, completed cot, pending sleep order and confirmed story. The migrated camp passed a version 13 round trip. The v1.2 migration check used a six-person save created in v1.1 during a raid. The new build loaded the battle, preserved the roster and XP, resolved Edwin’s story after victory and reloaded the resulting version 12 save. Earlier v1.1 migration checks loaded one sample from each version 5 through 10, opened Records and wrote and read a version 11 slot. Cases included a v0.9 ambush, a v1.0 Sigrid hire and an in-flight arrow without an owner. Historical fixtures are outside the project. Coverage is limited to those samples.

[README.md](README.md#verification) lists all commands. Use a debug-capable Godot editor binary so GDScript assertions run. The graphical scripts require a display at 1440 × 900. The `--audio-driver Dummy` flag is fine for these tests. Example focused checks after import follow.

```sh
godot --headless --script res://tests/siege.gd
godot --headless --script res://tests/siege_spacing.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/siege_controls.gd
godot --headless --script res://tests/fealty.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/fealty_controls.gd
godot --headless --script res://tests/field.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/field_controls.gd
```

| Area | Simulation script | Graphical script | Regression to watch |
| --- | --- | --- | --- |
| Solo life | life | life_controls | One founder, real travel, no ambush, Honoured, rent, stock, saved sales, midnight and optional recruitment |
| Demo | — | demo | Same party, real deliveries, gear, fight, report, recipe navigation and slot reload |
| Movement | routes | controls | All 34 destinations reachable, navigation clear, leader editing and groups |
| Materials | resources | work_controls | Conservation, tool restrictions, interruptible placement and hauling |
| Camp | settlement | camp_controls | Needs, beds, clock, corrupt slot rejection, overwrite and load |
| Personal combat | personal | personal_controls | Movement, charge, dodge, block, bash, shots, aid, duel results and combat saves |
| Sieges | siege, siege_spacing | siege_controls | Provisions, ram clearance, both wings, breach timing, cutaways, relief, command, capture, saves and camp return |
| Feudal service | fealty | fealty_controls | Oath, muster size, meal shortage, both calls, command rights, reserves, report, reload and release |
| Large battles | field | field_controls | Roster boundaries, camera, veteran general, aid limits, orders, arrival, casualties and camp return |
| Mercenary service | service | service_controls | Soldier and captain access, time on post, combat saves, command limits, pay, trust changes, failed orders and return to camp |
| Military companies | military | military_controls | Paid and reserve soldiers, officer range, rack exchanges, revival, overnight deployment, road battle, promotion and saves |
| Skirmishes | skirmishes | skirmishes_controls | Group sizes, morale, surrender, pursuit, escape, loot, withdrawal, escort and reloads |
| Companions | companions | companions_controls | Role identity, conflicting rescues, order changes, posts, targeting, duel isolation and reloads |
| Battle | raid | raid_controls | Wind-up replay, aid, brace, plunder and defeat |
| Gear | armoury | gear_controls | Rack ownership, arrow evasion, cover, hit after reload and loot |
| Market | market | market_controls | Daily resets, delivered goods, hiring order and six-person targeting |
| Road | expedition | expedition_controls | Fog, both legs, field reload, cargo loss, retry and single payouts |
| Village | village | village_controls | Rumours, dialogue, quests, schedules, patterns and inn healing capped at 100 |
| Careers | progression | progression_controls | Cancelled work, personal XP, shared building credit, save parity, shooter, revivals, six records, bonuses, caps, confirmation and modal pause |
| Stories | stories | stories_controls | Hourly and battle gates, shortcut, confirmation, four and six portraits, perks, history rollover, migration and saved ammunition |
| Foundations | foundations | foundations_controls | Automatic limits, renewal, interrupted upgrades, salvage, rebuilding, group assignment and service cleanup |
| Production | production | production_controls | Growth, snares, workshop tiers, meals, armour, reservations, interruption, reloading, six crew and combat lock |
| Seasons | seasons | seasons_controls | Almanac, eight-day cycle, crops across seasons, bulk trades, daily contracts, paid state and reservation protection |

Expect PASS output or `failures: 0` from routes. Check for script errors as well as exit status. An assertion can leave the engine running. Use a timeout in automation. Tests use separate slot prefixes. For new save tests, follow the unique prefix and cleanup pattern in `tests/market.gd`. The route run recorded 128 close pair observations below 44 cm over 20,551 simulation steps with zero failed routes. This is a remaining movement issue.

### Extending the prototype

- **Add a skill** by updating the indexed rules, practice triggers, trait mapping, focus effects, UI layout, validation and legacy array migration together. Award at the successful state change. Test cancellation and reload on both sides of that change.
- **Add a recruit** by appending a stable hire ID, profile, look, fee, kit and eligibility rules. Check both markets, restoration and the record screen. Expanding past six also requires revisiting formation assignment, UI widths, hotkeys, tests and battle indexing.
- **Add a camp item or building** by appending a recipe, mesh and obstacle footprint. Account for costs, completion, restoration and HUD markers. Check approaches with several workers, interrupted work and saved queues.
- **Add a personal event** by using the simulation clock and stable profile ID. Record permanent outcomes explicitly. The rolling history is unsuitable for tracking one-time rewards because entries expire. Keep encounters from interrupting combat or a pending save dialogue.

### Known limits and next decisions

This is a finite sandbox with a flat map, one pass, one road and one outdoor village. There are no interiors, multiplayer, permanent death, dismissals or building relocation. Armoury crafting, trade and inn effects are immediate. Workshop orders take time. Hunting uses snares. There are no roaming animals. Seasons follow a fixed calendar. Workshop goods can be traded with travelling merchants. Northgate has its own narrower catalogue. Camp supplies are shared remotely. Only wood, stone and berries renew in place. Stumps and rubble keep their footprints. Berries regrow. Cart movement follows the road without vehicle collision. Soldiers appear in group fights only. Two units share a six-soldier cap. Mercenary service has one lord, one warband encounter and two flank positions. Contracts last one battle. Harland and his guards recover between commissions. Feudal calls alternate on one open meadow without a deadline. Levies stand down after battle. There are no permanent levy rosters or land grants. Thornwatch is a repeatable 20-a-side siege with one breach and no persistent occupation. Casualties among local troops and prisoners are reported for that battle only. Duels have one enemy, patrols have three and camp groups have two, three or five. Skirmish morale applies to the whole enemy group. The field uses separate morale for each formation. Prisoners and escaped fighters have no persistent roster. There is no friendly fire. Characters can briefly overlap in bottlenecks. Some equipment and clothing combinations clip during motion. Audio covers wind, clicks, work and combat. Sound balance, long campaigns, other operating systems and play on real graphics hardware remain unverified.

For a regression check, compare a generalist against a specialist through one camp day, a raid and a return trip. Record how often points are earned, whether spending is understandable and whether shortages change the chosen duties. Compare both replies to a story by reloading a spare slot. Check whether the effects feel distinct. Movement and equipment clipping also remain open for work.

### Milestone completion

For every completed milestone, follow [AGENTS.md](../../AGENTS.md). Verify the work, commit and push the milestone branch, open a PR against the default branch and share the PR link.

### Packaging checklist

1. Update `config/version` in `project.godot`, README and this handoff. Keep save schema changes explicit.
2. Run the simulation and control tests. Check solo, four- and six-person layouts. Verify representative old slots before claiming compatibility.
3. From the repository root, package the committed source with `git archive --format=zip --prefix=Crown/ -o ../Crown-Hearth-v2.0.0.zip HEAD` using the intended new filename. Exclude local saves, scratch files, logs and exports. Retain README.md, HANDOVER.md, ROADMAP.md, the fonts and their licences.
4. Extract to a clean directory, import, launch with F5, test a new camp and a save round trip. Keep the previous release and original saves intact.

### Suggested message for a new chat

> Continue Crown & Hearth from v2.0.0. Read AGENTS.md, ROADMAP.md, HANDOVER.md and the solo walkthrough in README.md. Build the first part of v2.1 around a home and work in Northgate. Keep combat and companions optional, preserve existing saves and retain the low-poly art.
