# Crown & Hearth • A life in the medieval world

**You play one person. You can live a full life without fighting a single battle.** If you do take up arms, you can serve in someone else's ranks, command an army or hand your banner to a trusted general and fight beside old friends.

**Playable now** — [v1.8.3 • Briarwood Pass](README.md). The [combat milestones](#the-combat-roadmap) cover personal combat through the [Siege of Thornwatch Gate](README.md#siege-of-thornwatch-gate). The versions below from v1.8.4 onward describe a proposed sequence. Playtest feedback may change the order.

## Current priority • Make the existing game easier to play

**Keep new content on hold, including cavalry.** Follow one party from its [first morning](README.md#your-first-morning) through work, trade, travel and a return to camp. Look for unclear choices, screens that lose the player’s place and actions whose consequences are hard to see. Fix those before expanding the world or combat.

The [v1.8.3 demo](HANDOFF-v1.8.3.md) connects the [v1.8.2 camp interface](HANDOFF-v1.8.2.md) to trade, the armoury, battle, recovery and production. It builds on the [v1.8.1 siege movement and visibility fixes](HANDOFF-v1.8.1.md).

### Proposed final v1.x milestones

**v1.8.4 — Playtesting and usability**

- Watch a new player try **Guided first day** without coaching. Can they place a storehouse, fulfil Bridge repairs, equip Edwin and return from a fight? Check whether they understand their losses and how to recover after defeat.
- In **Free play**, ask them to clear a blocked recipe, find the North Road and return to the same camp. Record where they hesitate, lose their place or miss a shortage. Improve navigation, notifications and feedback at those points, then repeat the tasks.
- Test the Linux and Windows builds on real hardware. Check text size, fullscreen, sound balance, combat visibility and pacing.

**v1.9.0 — Campaign readiness**

- Follow the same party across several seasons. Track income, food consumption, workshop output and skill gains. Check whether shortages leave players a practical way to recover.
- Revisit movement through crowded spaces, equipment clipping and battle performance. Run the [regression checks](README.md#verification) and verify that existing saves retain the party, camp, inventory and active orders after a save and reload.

**When to expand** — Resume new content once players can complete both playtest routes without coaching or repeatedly consulting the guide, the observed blockers have been fixed and retested, and the campaign and save checks pass.

## The world beyond v1.x

The long-term goal is a full medieval life simulation with hundreds of jobs and quests and a world of villages, towns, wilderness and distant places to explore. Ordinary work, relationships, discovery and local ambitions should each give players reasons to keep playing for years of game time.

Imagine apprenticing at a mill, finding a new grain supplier when the river floods, settling a dispute over water rights and eventually running the mill yourself. A travelling surveyor might spend the same season mapping a safer pass, finding a missing boundary stone and earning the trust of two villages. Either life could sustain a whole campaign.

Use these questions to judge future features.

- Can someone earn a living, master a trade, build a home and gain standing through peaceful work alone?
- Can a traveller discover new places and complete substantial quest lines without mandatory fights, military rank or a companion fighting on their behalf?
- When war reaches a region, can civilians take a safer road, negotiate passage, relocate or pursue different work?
- Can a soldier leave service and return to ordinary life with the same skills, possessions and relationships?

Keep existing farming, crafting, trading, travel and settlement play working throughout v1.x. Expand civilian careers, quests, exploration and broader politics after v1.x. Avoid making military service a prerequisite for civilian progression. Today's North Road patrol encounters are one example to revisit when designing peaceful travel.

## Proposed milestones beyond v1.x

| Version | Focus | What the player can do |
| --- | --- | --- |
| v2.0 | Peaceful exploration | Survey a safe route, discover landmarks and earn village standing without fighting. |
| v2.1 | Professions | Take an apprenticeship, earn wages, qualify for skilled work and master a trade. |
| v2.2 | Living economy | Compare regional prices, choose suppliers and run a business as demand changes. |
| v2.3 | Quests and consequences | Investigate disputes, take recurring jobs and see earlier choices change later offers. |
| v2.4 | Social relationships | Build friendships, make rivals and earn personal trust alongside community standing. |
| v2.5 | World expansion | Travel between villages and towns, explore wilderness and enter buildings. |
| v2.6 | Property and ownership | Rent or own a home, farm or workshop and hire workers. |
| v2.7 | Politics and governance | Join guilds, influence local laws and taxes, and negotiate between communities. |
| v2.8 | A changing world | Respond to shortages, migration and regional conflicts as other people pursue their own work. |
| v2.9 | Campaign integration | Move between a trade, public life and military service while keeping skills, possessions and relationships. |
| v3.0 | Medieval life sandbox | Sustain a campaign for years of game time through peaceful work, exploration, military service or a mix of all three. |

### The Surveyor • v2.0

Make a longer woodland path available from the first trip to [Northgate](README.md#visit-northgate). A newcomer must be able to reach Reeve Alda before accepting her commission. Keep the faster North Road, its patrols and the cart escort available. Time, hunger and fatigue still matter on both routes.

Accept **A safe road**, locate the missing boundary stone, map a woodland crossing and bring the findings to Alda to settle the dispute over the route. Record the surveyed trail permanently in the expedition journal. Surveying and defeating both patrols are alternative ways to finish the same job. Award its 28 silver and one increase in standing only once, even if the player later completes both routes.

**Playtest** — Start a fresh camp, reach Northgate, complete the survey, deliver four meals and recover the missing seal. Reach Honoured and return home without the protagonist or companions entering combat. Reload midway and after the reward to check the map, standing and payment.

### The Miller • v2.1

Start as a paid apprentice. Learn to mill wheat, arrange deliveries and find a replacement grain supplier when flooding disrupts the usual route. Resolve a water-rights dispute, take responsibility for the mill and earn the opportunity to operate independently.

Build on [existing farms, windmills and bakeries](README.md#farming-and-production). Use completed work and commissions to qualify for greater responsibility. Reuse the survey’s journal objectives and one-time rewards for future professions.

**Playtest** — Progress from apprentice to independent miller through civilian work alone. Check that a shortage can be resolved through trade and that a change of occupation preserves skills, stock and relationships.

### Ideas awaiting a decision

Cavalry, permanent armies, further siege systems and territorial conquest remain open military ideas. Family life, marriage, ageing and inheritance also need design decisions. None has a target release.

## The combat roadmap

The current game runs in real time with tactical pause. Encounters start paused. Edwin now fights under direct control. Companions fight according to their roles until given orders. The personal party has four to six members and can field up to six additional soldiers in two units. It faces groups of two, three or five, or Edwin can duel the Captain alone. At Briar Meadow, temporary formations bring each side up to 20, 50, 100 or 250 fighters including reserves. Keep the existing equipment, weapon timing, arrows, injuries, aid and experience as the starting point.

| Version | Focus | Playable goal |
| --- | --- | --- |
| v1.4.0 | Personal combat (implemented) | Fight a bandit directly. Move, aim, strike, block, dodge and manage stamina while the camera follows the protagonist. |
| v1.4.1 | Companion intelligence (implemented) | Fight alongside autonomous companions. Give quick orders to one person or the group and let them protect or rescue each other. |
| v1.4.2 | Skirmishes (implemented) | Face different enemy types and group sizes. Break enemy morale, pursue, retreat or accept surrender. |
| v1.5.0 | Military companies (implemented) | Recruit, equip and pay soldiers. Promote veterans, form units and assign officers. |
| v1.5.1 | Mercenary service (implemented) | Join a lord's battle as a soldier or captain. Receive orders, earn pay and trust, and gain responsibility for a detachment. |
| v1.6.0 | Large battles (implemented) | Fight among hundreds, command formations, bring in reinforcements or delegate the battle to a general. |
| v1.7.0 | Feudal military service (implemented) | Muster levies, answer a liege's summons and establish who commands allied forces in offensive and defensive battles. |
| v1.7.1 | Battlefield graphics restoration (implemented) | Find Edwin in a closer opening view, inspect the ranks and zoom out to command the host on a [landscaped meadow](HANDOFF-v1.7.1.md#visual-evidence). |
| v1.8.0 | Sieges (implemented) | Escort a ram to the gate of Thornwatch or defend the standard. Allocate provisions and time the battle around the defending relief force. |
| v1.8.1 | Siege movement and visibility (implemented) | Escort the ram in separate files and follow Edwin through the opening from a low camera angle. |

Revisit cavalry only after the interface and gameplay review and reliable infantry movement. Keep contracts, wages, vassalage, alliances and supplies in v1.x limited to what battles and military service require.

## Fighting as one person

The character created at the start remains the protagonist throughout the campaign. Use Edwin's existing customisable slot as the starting point. Keep the elevated, rotatable 3D camera, with a closer follow distance for duels and a wider view for commanding. Let players give orders while time runs. Tactical pause can remain optional. There are no turns.

### Proposed battle controls

| Input | Action |
| --- | --- |
| WASD and mouse | Move and aim |
| Left click or hold | Strike, charge a heavy attack or draw a bow |
| Right mouse button | Block |
| Space and Shift | Dodge and sprint respectively |
| Q and E | Bash or kick, and interact or revive respectively |
| Hold Tab | Give companion orders |
| Hold Ctrl and use number keys | Choose a formation and issue an order |
| Mouse wheel | Zoom |

The [current combat controls](README.md#try-personal-combat) use P for pause, a tap of Tab to select all companions, a hold of Tab for the [order wheel](README.md#give-companion-orders) and Ctrl + right-click for direct orders. At Briar Meadow, Ctrl + 1–4 selects a formation and the right panel issues orders. Camp controls stay separate. Test whether optional slow motion helps with complex orders while keeping full-speed play possible.

Weapon reach, timing, stamina and positioning should make a duel readable and being surrounded dangerous. A fighter who steps out of reach during a wind-up can avoid the hit. A shield raised in time can save a wounded fighter.

**First playtest for v1.4.0** — Start a duel with one bandit in Briarwood Pass. Win by reading an attack, stepping aside and countering. Repeat with a shield, then a bow. Check that the player can fight without pausing, retain injuries and experience, save and reload, and return to camp with the usual controls. Repeat with companions present to check camera visibility and target selection.

## Companions and command

In v1.4.1, Aldric guards Edwin, Hugo creates space for bow shots and Elsbeth tends the wounded. Players can change these roles and give individuals or groups eight orders from the wheel. The player stays in control of the protagonist.

[Skirmishes](README.md#try-a-skirmish) in v1.4.2 add scouts and wardens, group morale, surrender, pursuit and a company retreat. Survivors can escape with their gear. Injuries, equipment and roles carry into the next encounter.

[Military companies](README.md#raise-a-military-company) in v1.5.0 let the player pay and equip Oak and Hart, appoint companions or promoted soldiers as officers and command each unit independently.

[Mercenary service](README.md#serve-lord-harland) in v1.5.1 adds one-battle commissions at the pass. Hold Harland’s standard and win for pay and trust. At two trust he entrusts the Reed Guard to captains while retaining his own command.

[Large battles](README.md#fight-at-briar-meadow) in v1.6.0 add an independent field encounter, formation orders, morale, reserves and delegation. The local host stands down after each battle. Permanent armies, cavalry, sending troops without attending and a prisoner economy remain future work.

[Feudal service](README.md#answer-a-summons) in v1.7.0 lets Edwin swear to Harland and provision a west levy. He controls that wing on attack and takes command of the allied archers on defence. Harland retains overall command.

**First playtest for v1.7.1** — Answer the smallest summons. Compare the opening with the [reference captures](HANDOFF-v1.7.1.md#visual-evidence), orbit at camp zoom and follow the levy into battle. Check shadows, grass, clothing and command markers through the full zoom range. Repeat at 250 per side.

**First playtest for v1.8.1** — [Compare the two angles](HANDOFF-v1.8.1.md), check the wings beside the ram, then pause and orbit with Edwin between the towers. Repeat on defence.

**First playtest for v1.8.0** — Try [both sides at Thornwatch](HANDOFF-v1.8.0.md). Compare the breach with one and two meals, follow a formation through the gate and inspect the relief commander after handover.

**First playtest for v1.7.0** — Muster a levy, answer a summons and compare the player's authority over personal and allied formations when attacking and defending.

**First playtest for v1.6.0** — Establish a 20 vs 20 baseline using the performance checks below. Compare command responsiveness, crowding and casualty tracking with the camera close to Edwin and zoomed out before scaling up.

**First playtest for v1.5.1** — Join a lord’s battle as a hired soldier, follow an order and collect pay. Return with a company as its captain and check that commands apply only to the entrusted units.

**First playtest for v1.5.0** — Recruit and equip a small unit, pay its wages and appoint an officer. Fight beside it at Briarwood Pass, promote a veteran, then save and reload. Check that soldier assignments and pay survive independently of the personal roster.

### Who gives the orders?

Authority comes from the current contract, oath, appointed command and troops entrusted to the player. Track it separately from personal fighting skill. A veteran can enlist as a regular soldier. A vassal can lead a personal retinue while taking orders from a marshal.

| Situation | Player's authority |
| --- | --- |
| Hired as an individual | Follow a captain's orders and direct any personal companions allowed to join. |
| Hired as a company or summoned as a vassal | Command the contingent brought to battle and any units explicitly assigned by the lord. |
| Appointed to lead a wing | Direct the assigned formations while the army commander sets the overall objective. |
| Leading an independent attack or defending one's own force | Command the available army personally, delegate selected formations or appoint a general to run the battle. |
| Serving as marshal or ruler | Assign officers and generals across multiple forces. Choose where to serve personally. |

For example, a lord orders the player to hold the left flank and protect the archers. If the captain falls, the lord might entrust twelve survivors to the player. Holding the line could earn a permanent command. Abandoning it could cost trust. Capture, ransom and rescue give a defeat consequences beyond a lost battle.

### Leading and delegating

An army commander can lead from the front, direct troops from the rear, appoint a general and fight as an individual, or send troops without attending. A general can be a companion or a promoted ordinary soldier. Give officers distinct judgement. Aldric might preserve a defensive line, Sigrid pursue a retreating enemy and Hugo seek high ground for archers.

For a force of 220, give Aldric 120 infantry under two sergeants, Hugo 60 archers and Sigrid 40 riders. The player gives three officers objectives. Each officer maintains formation and assigns local tasks. Soldiers handle immediate movement, defence and attacks.

Offer orders to follow, hold, advance, charge, flank, form a shield wall, protect archers, retreat, rally or act independently. Show which officer is in command and what each formation is doing. Let the player resume command of delegated troops when entitled to do so.

## Battle outcomes and scale

Casualties, a fallen captain, encirclement, hunger, exhaustion and unpaid wages can break morale. A respected leader fighting nearby, a rally or arriving reinforcements can restore it. Allow formations to flee or surrender. Account for survivors, wounded, dead, prisoners and scattered troops after battle. Carry injuries, experience, equipment and losses back into the campaign.

Use existing farms, workshops, trade and seasons as sources of provisions, equipment, pay and supply pressure for armies. Preserve their value for civilians regardless of whether the player ever recruits a soldier.

### Engineering and performance tests

The one- to five-enemy encounters in [raid.gd](raid.gd) and exhaustive formation slot assignments in [company.gd](company.gd) suit small groups. Keep the personal roster separate from army formations. Share character identity, equipment and progression with the campaign.

- Move formations along shared routes and assign stable positions within ranks. Search nearby fighters using a spatial grid.
- Simulate nearby fighters in full detail. Test less frequent decisions and simpler animation at a distance, then group simulation for remote formations. Preserve casualties, morale and orders when changing detail.
- Benchmark the same battle from close up and zoomed out. Record hardware, frame times, simulation cost and behaviour at bottlenecks. Verify that moving the camera cannot change the outcome by itself.

| Test size | What to verify |
| --- | --- |
| 20 vs 20 | Readable attacks, spacing and formation movement |
| 50 vs 50 | Officers execute orders and units avoid crowding |
| 100 vs 100 | Morale, routs, reinforcement and command handover |
| 250 vs 250 | Sustained large battle with responsive personal controls |
| 500 vs 500 | Stretch performance experiment after measuring smaller battles |

See [field performance](HANDOVER.md#field-performance) for measured results. The 500 vs 500 experiment is available only through the benchmark. Group simulation of remote formations remains future work.
