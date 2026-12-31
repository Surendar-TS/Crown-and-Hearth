# Crown & Hearth v2.0.0 • A life of your own

Start alone at Briarwood Pass. Earn silver at a market stall, explore the North Road, build a home or take up arms. You can earn Northgate’s highest standing without fighting or recruiting anyone.

This single-player Godot prototype includes one camp, a continuous road and an outdoor village. The [medieval life roadmap](ROADMAP.md) covers future plans for professions, crime, family, property and rule. Tested with Godot 4.7.2 standard edition and the Compatibility renderer. The source includes all assets.

## Start playing

![Start alone, choose a group or follow the guided introduction](docs/v2.0.0/title.png)

**From source** — Extract the source ZIP. In Godot Project Manager, import `project.godot` from the Crown folder. Press F5. The scene looks empty in the editor because the game builds its world at runtime. **F11** toggles fullscreen. **F8** toggles sound.

**Start alone** begins with Edwin, one bed, two meals, six portions of berries and 32 silver. **Free play** adds Elsbeth, Aldric and Hugo. **Guided first day** leads the original group through construction, a trade order, equipment and a battle. [Follow the group walkthrough](PLAY.md) or choose **End walkthrough** in the top-right menu. The guide ends on reload.

**Customise Edwin** changes the protagonist’s appearance. **K** saves your world. **Load settlement** restores it. Use a separate slot when upgrading an older save.

## Your first day alone

![Edwin at Briarwood Pass with the first journey suggestion](docs/v2.0.0/alone.png)

**Visit Northgate.** Press **N → Enter village**. Safe passage is on from the start when you begin alone. With a group or older save, choose **N → Enable safe passage** before travelling. Movement still takes time, food and energy. Travel replaces orders and sets duties to Manual. Press Space if paused. Try 2× while walking.

**Open for business.** When you reach town, press **U → My stall** between 08:00 and 19:00. Review the three requests before paying 4 silver for the day. On day one, sell Merrin one prepared meal for 8. You now have **36 silver and one meal**. Bring timber for Odo and stone for Nell, or buy supplies in Market. Check your costs first.

![Northgate stall after selling a meal to Merrin](docs/v2.0.0/stall.png)

Each buyer takes one sale per day. A single item earns 3 silver above the base buying price. Three items sell for three times the base price. The balance shows sales less rent. It excludes what you spent sourcing the goods. Only delivered, unreserved goods count. Customers pay separately from Lina’s trading purse. The stall closes at 19:00. Rent and purchases reset at midnight, and requests repeat every four days. Check tomorrow’s requests when you reopen the tab.

**Work for the reeve.** Ask Alda about **A safe road** at the Guildhall. Ask Merrin for rumours at the Rowan Inn. Open **N** and use **Survey** on each uncharted smoke marker. Wait until the camp appears, then pick the next destination. Visit the lost strongbox for the seal, 12 silver and two meals. Safe passage keeps patrols neutral and their two guarded caches locked.

![Safe passage with both survey destinations](docs/v2.0.0/journal.png)

**Go home Honoured.** Return to Northgate and report the camps for 28 silver. Bring four meals for 18 silver and return the seal for 22. Buy extra meals from Lina if needed. Each job pays once, including if you later fight the patrols. **N → Walk home** returns you to the watchfire. Reassign duties with **J**.

You can stay alone or hire any of the three recruits. At Briarwood, choose **N → End safe passage** to risk ambushes or take Edric’s armed escort. You cannot enable passage during an escort or fight. Camp battles and military service are separate choices.

## Your first morning

![Four companions at Briarwood Pass with the camp guide and supply counts](docs/v1.8.3/start.png)

In free play, your four companions start together at Briarwood Pass. They can already work, eat and make deliveries. Try a storehouse to shorten hauling trips, or collapse **Camp guide** and take your own route.

1. Click **Gather timber**. Your selected people walk to a pine and bring their loads back. **View workers** shows where they are. When six timber reach storage, click **Mine stone**.
2. With six timber and four stone delivered, click **Choose a site**. Move the preview to open ground near the centre of the clearing. Click when it turns green. The builders start work. Press **X** to stop them and use **Resume building** to continue.
3. Look for the suggestion about beds. Open **Camp → Duties & rest** to see who needs food or sleep. Click a duty beside a name to change it. The starting tent sleeps one.
4. Try **Trade → Merchant orders** and accept *Bridge repairs* on day one. Close the market. The guide shows what is missing and links back to the order when the timber is ready. Deliver it before the merchant closes to collect 21 silver.

The guide is optional. Gathering and construction buttons give real orders to the selected people and can replace their previous orders. For separate crews, try the [manual building route](#build-your-first-storehouse).

| Open | What you can do |
| --- | --- |
| Camp | Build, improve a site, assign duties, manage production or check the season |
| Company | Spend skill points, read stories, check packs, equip gear or customise Edwin |
| Trade | Buy and sell, take orders or recruit companions |
| Travel | Explore the North Road, escort a cart or visit Northgate |
| Warfare | Start a duel, manage soldiers, take service or join a battle |
| Menu at top right | Save or load with **K** and find help with **H** |

Opening a menu pauses time while you choose. Esc dismisses the current layer. The clock runs in Build, Duties, Production and Packs unless you pause it yourself. Click the crest at top left to look at camp, or click **Focus** to find the selected people. The minimap is at bottom right. Click the formation beside the portraits to change pace or formation.

See the [demo screenshots and test notes](HANDOFF-v1.8.3.md).

## Siege of Thornwatch Gate

At Briarwood Pass, finish any escort and press **F4 → Sieges**. Choose **Assault** or **Defend**. Each side has 20 fighters including reserves. The battle opens paused. Give orders, then press **P** to start the 60-second clock. You can try both sides with the two meals in a new camp.

| Provisions | On assault | On defence |
| --- | --- | --- |
| 1 meal | The ram deals 20 damage per hit. Five hits break the gate. | The gate has 100 HP. Five hits break it. |
| 2 meals | The ram deals 30 damage per hit. Four hits break the gate. | The gate has 150 HP. It withstands seven hits and breaks on the eighth. |

**Assault.** Call your reserves early and leave at least one fighter within 4.3 metres of the ram. It advances and strikes automatically while escorted. Watch the gate meter. Once the doors split, follow your infantry through the opening and fight inside the gold ring. Use **Ctrl + right-click** on open ground inside the ring to send your companions ahead. Outnumber the defenders there for **four continuous seconds** to take the standard. Torsten brings the red relief force at 20 seconds.

**Defend.** Keep the attackers from capturing your standard until the horn, or break their entire assault force. A tie in the ring resets their progress. Try a shield wall at the opening and keep your archers back. With extra bracing, Harland arrives before the breach. Select **Ctrl + 4** to inspect his relief line. He retains command even if you hand over your other formations and take them back.

**Moving through the gate.** The attacking wings form up on either side of the ram. Walk beside its wheels or cross behind it. Once the gate breaks, the ram clears the opening. Try waiting for the breach before sending companions to the ring.

**Keeping Edwin in sight.** Drag the middle mouse button to orbit and tilt. If a tower blocks your view, a small window opens around the fighter. Rotate back and the stonework returns, even while paused. The wall still stops movement and shots. See the [camera and formation comparisons](HANDOFF-v1.8.1.md).

**Both sides.** Use **Ctrl + 1–3** for West, East and Bows. Advance stages the wings near the gate with archers behind them. After the breach they move towards the standard. **K** saves the siege. Meals are spent once on entry, including if you withdraw. Injuries and experience carry back to camp. No oath is required and a waiting levy stays mustered. See the [playtest and screenshots](HANDOFF-v1.8.0.md).

## See Briar Meadow

Answer a four-levy summons or lead a 20 vs 20 battle. Both open paused, close enough to see Edwin’s red cloak, the levy’s helmets and the worn track through the grass. A gold diamond above Edwin’s health bar marks him. During a summons, a diamond **inside** a formation label marks a line you command. The right panel keeps every line available even when labels would overlap the fighting.

**Scroll out** to find the archers behind you and the red host across the meadow. **Drag the middle mouse button** to orbit and tilt. Larger wings open with a wider view. Hover over an enemy for a full health bar. Nearby foes show smaller injury and attack indicators so you can see through a crowd. Loading an existing battle keeps the camera you saved. See the [before and after captures](HANDOFF-v1.7.1.md#visual-evidence).

## Answer a summons

Finish any escort and bring your party back to Briarwood Pass. Press **F4 → Feudal service**. You can keep playing without taking an oath. The **Briar Meadow** tab always offers independent battles, even with a summons waiting.

1. Choose **Swear to Lord Harland**. The first call is an attack. After you fight or refuse, the next call switches between attack and defence. Calls have no deadline.
2. Select **4 levies** and **Muster the west levy**. The roll stays ready if you close the panel or save. **Stand down** lets you change the size. Your levy fills the west wing within the total shown below.
3. **Answer summons** spends the listed meals once. Bring more food or choose a smaller levy if supplies run short. The battle starts paused. Your starting two meals cover one small attack and one small defence.
4. Select the levy with **Ctrl + 1**. Give a [formation order](#fight-at-briar-meadow) and press **P**. On defence try **Ctrl + 3** to order the archers to follow Edwin. A gold diamond marks each formation you can order and rally. Click another line to inspect its captain, orders and morale.
5. Break the red host or outnumber its standing fighters at the two-minute horn. Check the report for levy survivors and favour. The levy stands down. Your party and paid soldiers bring injuries and experience back to camp.

| Levies | Fighters per side, including reserves | Meals on departure |
| ---: | ---: | ---: |
| 4 | 20 | 1 |
| 12 | 50 | 2 |
| 28 | 100 | 4 |
| 72 | 250 | 10 |

| Call | Edwin commands | Harland commands |
| --- | --- | --- |
| Attack | Companions, paid units and Levy | East flanks, Bows advance and Reserve reinforces the attack |
| Defence | Companions, paid units, Levy and Bows | East starts in a shield wall. Harland calls Reserve |

**Try this opening on attack.** Press **Z** to brace the companions while the levy advances. After about three seconds, order the levy into a shield wall. Release the companions with **X** and join the fight as the red host counterattacks.

Harland commands the host throughout a summons. Only independent commanders can delegate the whole army. The usual companion and paid unit controls still work. **K** saves the battle, including the call and any incoming reserves.

Victory earns 1 favour up to 5. At 2 favour your levy starts with a 10-point morale bonus that fades in battle. A defeat leaves favour unchanged. **Refuse call** or retreat costs 1 favour down to zero. Withdrawing spends no extra meals. **Leave service** clears the muster and keeps your record and place in the call sequence. This oath earns no silver and leaves [mercenary trust](#serve-lord-harland) unchanged.

## Fight at Briar Meadow

Finish any escort and bring everyone back to Briarwood Pass. Press **F4** or click **Battles & sieges**. This independent battle is optional. It requires no contract, rank or paid troops. Start with **20 vs 20** to learn the controls. The other choices are 50, 100 and 250 per side, including reserves. Larger battles can run slowly, particularly with software rendering.

1. Choose **Lead the host**. You start paused. Your party and paid Oak and Hart soldiers fight alongside the local teal host against the red host. Local captains lead West, East, Bows and Reserve. The totals at the top left count those currently standing on the field.
2. Use **Ctrl + 1–4** or click a formation on the right. Try **Shield wall** on West, **Flank** on East and **Advance** on Bows. Press **P**. Orders also work in real time. Scroll out to watch the lines meet. Scroll in to fight as Edwin with the [usual controls](#try-personal-combat). Hold **Tab** to command companions. Ctrl + right-click on open ground assigns them defensive posts.
3. **Call reserves** once per battle. They take four seconds to arrive and lift morale. The percentage below each formation is morale. Losses, fallen officers and exhaustion reduce it. A nearby commander helps. **Rally** adds up to 25 morale to the selected fighting formation, with a shared 12-second cooldown. At zero, survivors scatter or surrender if enemies cut off both directions.
4. **Delegate** to your chosen general at any time, or start under their command. Click the name in the briefing to cycle through companions and paid, assigned veterans. Aldric opens with a shield wall, Hugo and Elsbeth screen the archers, and aggressive generals send a wing around the enemy. The general calls reserves automatically. You still control Edwin, companions and your paid units. **Resume command** takes the formations back. If the general falls you regain command automatically.
5. Break the opposing force or have more standing fighters when two minutes expire. A tie counts as a loss. Uncalled reserves enter automatically if their side is wiped out. **Retreat** asks for confirmation. **K** saves the battle, including incoming reserves, orders and arrows. The camp clock stays still during this encounter.

| Order | What the formation does |
| --- | --- |
| Advance / Charge | March in ranks towards the nearest enemy line, or rush ahead and pursue nearby targets |
| Hold / Shield wall | Keep position, or close ranks and brace shields where equipped |
| Follow / Guard bows | Escort Edwin, or screen your archers from the enemy |
| Flank / Fall back | Approach from the side, or withdraw towards the rear |
| Independent | Let the formation choose its own tactics |

The report counts standing and uncalled troops as safe. Down means wounded. Scattered troops fled and held troops surrendered. Local soldiers and prisoners leave after the fight. Your people return to their camp positions with their equipment, injuries and experience. As in raids, fallen company members recover with 20 HP. Only campaign fighters can receive first aid. Independent battles cost no camp meals. Neither field mode awards loot or contract pay.

## Serve Lord Harland

At Briarwood Pass, finish any escort and press **F3** or click **Mercenary service**. Harland offers a one-battle commission against a five-person warband. The briefing pauses time. Choosing a role musters your party on the road and starts the fight paused.

| Role | Who you command | Order | Pay on success |
| --- | --- | --- | --- |
| Soldier | Personal companions. Hired soldiers stay behind. | Hold the west standard | 12 silver |
| Captain | Personal companions, paid units and the Reed Guard once entrusted | Hold the east standard | 20 silver |

1. Choose **Serve as Soldier**. Press **P** to start. Use **WASD** to move Edwin inside the blue circle around the pennant. At the starting camera angle, head up and left. Watch the timer beside Harland’s name.
2. Stay inside for **2.5 uninterrupted seconds**. Leaving or falling resets an unfinished hold. Once the order changes to **Break the warband**, you can leave the circle. Defeat the enemy or break its morale. Accepting surrender, releasing survivors and pursuit all count as victories. You must finish the hold before the enemy breaks.
3. Check pay and trust in the report. A successful commission grants **1 trust**, up to 5. Missing the order, losing or withdrawing costs 1 trust, down to zero, and pays nothing. Harland keeps the loot. A service defeat costs no camp meals. Injuries and experience carry over. Your party returns to its camp positions.
4. To serve as captain, [recruit and pay a soldier](#raise-a-military-company) in **F2**, or earn **2 trust** as a soldier. Choose **Serve as Captain** in F3. Head up and right this time. Oak and Hart take orders on the left.
5. At **2 trust** Harland assigns his two Reed Guards to you on captain contracts, even if your own troops sit out. Use **Advance**, **Guard** or **Hold** below the minimap. Guard protects Edwin. Harland always fights independently. On other contracts the guards protect him. Falling below 2 trust removes this command on future contracts.

F3 shows lifetime commissions fulfilled and silver earned. **K** saves a battle in progress, including the timer, allied fighters and orders. Service is optional and leaves the group selected in the regular **V** briefing unchanged.

## Raise a military company

1. Press **F2** or click **Military company** at camp. Recruit Bram for 5 silver. He brings a short blade and joins Oak. Click **Hunting bow** and **Gambeson** to issue both from the starting rack. His blade goes back on the rack.
2. Click **Pay today**. Recruit Freya, assign her to **Hart** and pay her too. Two recruits and their first wages leave 18 of your starting 32 silver. Click the officer buttons to put Hugo in charge of Oak and Aldric in charge of Hart.
3. Close with **Esc**. Press **V**, choose **Scouts** and sound the horn. Set Oak to **Hold** and Hart to **Guard**. Press **P** to fight. Try switching Hart to **Advance** as the Scout closes in. You can give orders while paused or while fighting.
4. After victory, press **F2**, select Bram and click **Promote**. Cycle Oak’s officer to Bram. Close the roll, save with **K** and reload. Check the officer, paid status, equipment and HP.

| Unit order | What soldiers do |
| --- | --- |
| Advance | Close on the nearest enemy and fight. Each battle starts with this order. |
| Guard | Stay close to Edwin and intercept threats within 3.6 metres of him. |
| Hold | Stay in place, brace with a buckler if equipped and attack within reach. |

**Service.** The muster roll pauses time. Select a soldier by row or with **1–6**. Recruits cost 2 silver per day and veterans cost 3. Pay once for the current day. At midnight their pay expires without an automatic charge. Anyone already fighting finishes that battle. Paid members of Oak and Hart join camp raids and North Road ambushes. Reserve and unpaid soldiers sit out. Duels remain solo. Soldiers take no companion slots, jobs or beds. You can leave both units empty for the entire campaign.

**Equipment and recovery.** Issue gear from the shared rack. A replacement returns the old piece. Click worn armour or a buckler to return it. Bows free the buckler automatically. Craft more equipment in **L**. Soldiers keep injuries and can receive first aid from Edwin and companions. Anyone still down at the end returns with 20 HP. Use **Recover** in F2 to restore a wounded soldier to full health for one meal.

**Promotion and command.** Deployed soldiers earn 2 XP per hit and 10 for a victory. Promote at 10 XP for +3 damage and eligibility to lead their unit. The new wage applies at the next payment. Each unit may have one officer, either a companion or a veteran in that unit. A standing officer grants +2 damage to soldiers within four metres, including a veteran leading in person. Moving a veteran out of the unit clears their appointment. A companion officer still follows personal orders. Teal and gold diamonds mark Oak and Hart. The left panel shows the number standing and the officer. Tab and the order wheel control companions separately.

## Try a skirmish

Press **V** at Briarwood Pass. Choose **Scouts**, sound the horn, click the Scout’s row and press **P**. Watch enemy morale below the enemy list. Wounds and fallen fighters lower it. Losing the Captain costs another 25 points.

| Group | Morale | What to watch for |
| --- | --- | --- |
| Scouts · 2 | 60 | A fast knife fighter closes in while a Bowman shoots. Bringing either down breaks the pair. |
| Raiders · 3 | 90 | The Captain and Reaver bring a Cutthroat. Click the third raider button to swap in a Bowman. |
| Warband · 5 | 100 | A Captain, Reaver, Scout and Bowman fight alongside a Warden who blocks while closing in. |

At zero morale, survivors offer to surrender. Time stops until you decide. **K** lets you save the decision.

- **Accept surrender** to secure the field and take the survivors’ gear.
- **Let them go** to end the battle with only the fallen enemies’ loot.
- **Pursue** to give chase for eight seconds. Move Edwin and click a fleeing fighter’s row to direct companions. Enemies stop attacking and run from the nearest threat. Choose **End pursuit** to call everyone back early. Survivors escape with their gear.

Each option counts as a victory. The report shows how many fell, surrendered or escaped. The two North Road patrols keep their three-person lineups and use the same morale rules.

To leave a fight before the enemy breaks, click **Retreat** below the morale bar. Choose **Stay** or press **Esc** to return to tactical pause. **Confirm retreat** ends the battle as a loss. At camp you lose up to three meals. On the road you regroup at the watchfire, the patrol stays and an unfinished escort can be retried without payment for the abandoned leg. Injuries, earned experience, personal gear and combat roles carry over. **Fall back** on the order wheel only moves selected companions. Solo duels continue until one fighter falls.

## Give companion orders

Choose **V → Sound the horn**. While the fight is paused, click **Aldric** in the left panel. Hold **Tab**, move the pointer over **Protect me** and release Tab. Press **P** to fight. Move Edwin toward the raiders and watch Aldric intercept them. Elsbeth and Hugo keep making their own decisions.

Click a name or portrait to select one companion. Shift-click to change the group, or tap **Tab** for everyone except Edwin. Click **Orders** and then a sector if you prefer using the mouse. The wheel works in real time and during tactical pause. Right-click or press **Esc** to cancel. Duels are solo.

| Order | What your companions do |
| --- | --- |
| Follow me | Stay near Edwin and attack enemies within reach. |
| Protect me | Intercept threats within 3.6 metres of Edwin. |
| Defend area | Left-click the ground. Each defender takes a separate post, challenges enemies within three metres and returns when the area clears. |
| Attack | Left-click a raider or a row in the Raiders panel to focus pursuit. |
| Help wounded | Seek fallen allies even under fire. Helpers split up between casualties and keep looking for more. |
| Fall back | Move away from the nearest enemy and brace. |
| Hold here (Z) | Brace in place and fight within reach. |
| Fight freely (X) | Cancel orders and return to individual roles. |

Click the **role below a companion’s name** on the bottom strip to cycle it. A **Fighter** engages nearby enemies. A **Guard** prioritises threats to Edwin. A **Medic** moves to revive nearby allies when both ends of the rescue look safe. A **Marksman** with a bow steps back between shots when crowded. Roles persist across battles and leave equipment and camp duties unchanged.

In free combat, any available companion can rescue Edwin. Helpers consider him first and only one person tends each casualty. A move, attack or defensive order takes priority over an automatic rescue. Use **Help wounded** to send someone into danger, or **Ctrl + right-click** a specific casualty who still needs help.

## Try personal combat

Press **V → Duel captain** in Briarwood Pass. Press **P** to start. Edwin faces one bandit while the others sit out. Watch the gold bar under the Captain's health. When he winds up, face him and hold the right mouse button to block, or tap Space to step back. Move in and release a strike before he recovers. A duel carries injuries and experience back to camp. It awards no equipment and puts no meals at risk.

| During a fight | Controls |
| --- | --- |
| Move relative to the camera | WASD. Hold Shift to sprint. |
| Aim | Point at an enemy. The gold marker shows Edwin's facing. |
| Strike | Click the left mouse button. Hold until **Release!** for a heavy attack. |
| Shoot | Equip a bow in L before combat. Hold left to draw and release to fire. A quick click completes the draw automatically. At close range or with no arrows left, Edwin uses a knife. |
| Block | Hold right with a buckler. A frontal block halves damage before armour. Attacks from behind still hurt. |
| Dodge | Space plus a direction, or Space alone to backstep. Leave the weapon's reach before impact. |
| Bash | Q interrupts a nearby attack if it lands first. |
| Revive | Stand beside a fallen companion and press E. Stay still until the aid bar fills. |
| Camera | Middle drag to orbit and tilt, wheel to zoom. V centres on Edwin. |
| Pause, help, save | P toggles tactical pause. H opens combat help. K opens the ledger. |

Stamina fuels attacks, blocking, sprinting and dodging. Lower the shield and walk to recover. The right-hand bar shows weapon recovery or charge. Timing, facing and reach matter at impact. A committed attack must finish before you can dodge or block.

For a group fight choose **V → Sound the horn**. Edwin always stays under direct control. Select companions by portrait or number, or press **Tab** for all companions. Click a raider's row to focus attacks. **Ctrl + right-click** a fighter or ground to order an attack, rescue or move. If Edwin falls, have a standing companion help him. Camp controls return after the fight, including Space to resume.

## Seasonal farming and trade

Click the season below the stockpile or press **O** for the **Farmer’s almanac**. It pauses time, shows the growing calendar and lists what the travelling merchants will pay extra for each day. **Y** takes you to Production. **M** from the almanac opens workshop trade.

The year lasts eight days, with two days per season. Seasons change at midnight. A full year takes 6 minutes 24 seconds at 8×. The table shows tier I growing times except for winter vegetables, which require a tier II farm.

| Season | Wheat | Vegetables | First day in demand | Second day in demand |
| --- | --- | --- | --- | --- |
| Spring | 4 in 7 h | 3 in 5 h | Wheat | Planks |
| Summer | 6 in 5 h | 3 in 5 h | Flour | Meat |
| Autumn | 4 in 7 h | 5 in 4 h | Vegetables | Hides |
| Winter | Sowing waits | 3 in 7 h at tier II | Leather | Cut stone |

Each farm upgrade saves one game hour. Tier III winter vegetables take six hours. Finishing planting fixes both the growing time and the yield. A summer crop ripening in autumn still gives six wheat. The field marker shows the time left and the size of the harvest. Producers collect ripe crops even in winter. If frost arrives before planting finishes, blocked orders stay queued. The crew can take other jobs and resume planting when conditions permit.

### Sell your first harvest

1. On day one, press Space to pause at 09:00. Open **M** and buy **3 timber and 1 stone** for 18 silver. Accept **Spring seed** in Contracts. Close the market.
2. Select everyone and press R to run. Open **B → Workshops**, choose a farm and place it just inside the camp gate. Resume play. Once built, press **Y**, give Edwin the Producer duty and queue **Sow wheat** once. Leave **Mill flour** at zero. Aim to finish planting by 10:30 to allow for growth and harvest before the merchant leaves at 18:00.
3. When the wheat reaches storage, open **M → Contracts**. Deliver all four wheat for **19 silver**. Selling them individually at the roadside during spring’s first day would earn 12. The contract pays once and uses the same wheat as milling.
4. Open **M → Workshops** to trade any of the six ingredients, planks or cut stone. The gold diamond marks today’s premium item. Buying and selling prices for that item both rise by one silver. Tomorrow’s demand appears below the table.

**Shift-click Buy or Sell** for exactly five units. If either party lacks stock or silver, nothing changes. The Available column excludes ingredients reserved by producers already travelling or working. Unassigned batches and accepted contracts reserve nothing. The Northgate village shop keeps its own stock and prices.

## Farming and production

For a first spring harvest, grow vegetables and make stew. You only need **3 timber and 1 stone** delivered to camp.

1. Select a builder. Press **B**, choose **Workshops** and place a **Farm** in the clearing. Keep the road clear. Press R to rotate the preview.
2. Open **Production [Y]**. Choose **Fields & hunting**, **Food & milling** or **Leatherwork**. Missing workplaces and ingredients link to the corresponding building or recipe. Click a companion’s name to give them the **Producer** duty. Changing duties cancels that person’s current orders, so let the builder finish first or choose someone else. Click their name again to return them to Manual.
3. Click **+** once beside **Plant vegetables**. Switch to **Food & milling** and click **+** once beside **Vegetable stew**. The producer plants the field, waits five game hours, harvests three vegetables and cooks two at the watchfire. That makes three meals and leaves one vegetable. Use **8×** to watch the crop grow. Press Space to pause while planning.
4. For bread, add a **Windmill** and **Bakery**. Queue one **Sow wheat**, two **Mill flour** and two **Bake bread** batches. One spring harvest yields four wheat, enough for ten meals. With a single field, planting waits until the previous crop is harvested.

Use **+** and **−** for one batch or Shift-click for five. Each row holds up to 99 batches including work underway. A producer harvests ripe fields first, then cycles through orders and skips any that lack ingredients or a free workplace. Different people can work at different sites simultaneously. If a producer is interrupted, the unfinished batch stays on the list. To cancel it, stop the assigned worker with **X** and lower the quantity before another producer takes it. Sown crops remain in the ground until harvested or demolished.

| Workplace | Build cost in timber / stone | What happens |
| --- | --- | --- |
| Farm | 3 / 1 | In spring, one plot grows 4 wheat in 7 hours or 3 vegetables in 5 hours |
| Windmill | 5 / 3 | Grind 2 wheat into 2 flour |
| Bakery | 4 / 3 | Bake 2 flour into 5 meals |
| Hunting lodge | 5 / 2 | Check woodland snares for 2 meat and 1 hide. The first hunt is ready immediately. Snares reset after 6 hours |
| Watchfire | Already in camp | Cook 2 vegetables into 3 meals or roast 1 meat for 2 meals |
| Tannery | 3 / 2 | Tan 1 hide into 1 leather. Sew 2 leather into a gambeson for the shared rack in Gear [L] |

The crew shares ingredients across camp. Hunting uses a trip to a nearby pine. Fields show seedlings, mature crops and a countdown. The Production screen lists supplies, missing ingredients, crew progress and remaining batches. Meals go straight to the pantry. A Cooking specialist adds one meal when baking, stewing or roasting. Explicit meal orders can take the pantry above the Cook duty’s usual 12-meal threshold.

## Settlement foundations

Open **Build [B] → Camp works** to see processing targets, the next resource renewal, building improvements and salvage. Try upgrading a storehouse first.

1. Gather at least **9 timber and 6 stone**. A pine yields eight timber, so send someone to a second tree. Wait for the deliveries. Spend six timber and four stone on a storehouse. See [Build your first storehouse](#build-your-first-storehouse) for placement.
2. Set the **Planks** target to 3 and **Cut stone** to 2 with the − and + buttons in Build. Both default to four. Open **Duties & rest [J]** and assign a Sawyer and a Mason. Shift-click any duty to apply it to the entire selection. Direct orders still take priority.
3. The Sawyer turns one timber into one plank. The Mason turns one stone into one cut stone. They work at the original stockpile and stop taking new orders at the target. Lowering a target lets batches already assigned finish. A target of zero stops automatic refills. **Make 1** sends the selected worker with the lowest roster number for a single batch regardless of the target. Each completed batch gives Building experience.
4. Select builders, open **B**, browse to the storehouse with the arrows and click **Upgrade II**. Materials are charged once. The depot keeps working during the upgrade. After an interruption, click **Assign crew** or right-click the hammer marker. **View** centres the camera on that site.

Each upgrade price below is **planks / cut stone**. The effects show tiers I, II and III in order.

| Building | Tier II | Tier III | Benefit |
| --- | --- | --- | --- |
| Storehouse | 3 / 2 | 5 / 4 | Base batch time 4 → 3 → 2 seconds. Unloading here takes 0.55 → 0.35 → 0.15 seconds |
| Lantern post | 1 / 1 | 2 / 2 | Light radius 3.45 → 5 → 6.55 metres |
| Hearth cottage | 4 / 2 | 6 / 4 | 2 → 3 → 4 beds |
| Camp cot | 2 / 0 | 3 / 1 | Healing 3 → 5 → 7 HP per second |
| Marketplace | 3 / 1 | 4 / 3 | Closing time 21:00 → 22:00 → 23:00 |
| Farm | 2 / 1 | 3 / 2 | In spring, wheat 7 → 6 → 5 hours, vegetables 5 → 4 → 3 hours |
| Windmill | 3 / 2 | 5 / 3 | Milling takes 5 → 4 → 3 seconds |
| Bakery | 2 / 2 | 3 / 3 | Baking takes 5 → 4 → 3 seconds |
| Hunting lodge | 3 / 1 | 4 / 2 | Snares reset after 6 → 4 → 2 hours |
| Tannery | 2 / 1 | 3 / 2 | Tanning and sewing take 100% → 80% → 60% of their base time |

The best storehouse determines plank and cut stone processing speed across camp. Workshop upgrades apply to that site. Crop and snare timers already running keep their original deadlines. Worker skills modify processing times. Workers use delivered supplies when they complete a batch. If you spend the last raw material elsewhere before then, the batch yields nothing. Planks and cut stone pay for upgrades only.

**Demolish** shows the materials you will recover before you confirm. You get half the original and upgrade materials paid so far, rounded down per material. This also works on unfinished sites. Orders and reservations at that site end. The plot reopens, but move workers clear before rebuilding. Removing the marketplace restores roadside hours, which can end contracts early.

**Resource renewal** starts when a node empties. Pines return after 24 game hours and rocks after 36. Stumps and rubble keep their footprints. Workers on gathering duty can return when supplies renew.

## Meet the company

Select Edwin alone, right-click a pine with eight timber left and let him finish both loads. Leave his tool and hauling on Auto. At the starting values he earns 48 Forestry XP, reaching rank 2 and level 2. You can speed up time during the walk. Press **P** or open **Company → Records & stories** outside combat. The Company menu shows available skill points.

1. **Skills** shows what this person has practised. Hover a skill to see how to train it. Click Forestry to specialise for +20% chopping speed. Each character can have one combat and one trade specialisation. Reaching rank 2 unlocks the choice. Switching among unlocked skills is free. Use **J** to assign work separately.
2. **Attributes** offers a permanent point at each new level. Click Train and then Confirm on Strength to add 1 melee damage and speed up physical work. Finesse improves arrow damage, foraging and cooking. Resolve helps preserve morale and shortens revivals. You can invest four points per attribute. There is no respec.
3. **Story** shows a personal request, its requirements and two possible benefits. A green **!** marks a companion with a story ready.
4. **History** shows the companion’s background, victories, times downed and twelve most recent milestones. A 5-silver bonus raises morale by up to 12 and loyalty by up to 6 once per person per day. Bonuses are optional.
5. Browse with the portraits, number keys or left and right arrow keys. Click the small arrows beside the model to turn it. P or Esc returns you to the field with your original selection and pause state. Use **K** to save.

Everyone starts at level 1. Every 40 XP across the nine skills grants a level up to 10. Each skill has five ranks at 20, 40, 80, 130 and 200 XP. A companion’s trait grants +2 XP for a particular skill. Actual work, hits, successful crafting and revivals count. Hauling and giving orders earn no XP. A missed arrow earns nothing.

High morale (80+) speeds up work. Low morale (below 35) slows it. Keep everyone fed, rested and healthy. Loyalty changes over time with morale. At 70+ loyalty a character learns faster. Below 30 they learn slower. Nobody deserts. For exact modifiers, the source map, save migration and the next development session, read [HANDOVER.md](HANDOVER.md).

## Companion stories

Have Edwin chop four timber from a pine. That gives him enough Forestry XP for **The millwright’s mark**. Let the clock reach the next full hour outside battle, then click **Edwin has a story**. You can also press **P**, select Edwin and open **Story**. The shortcut opens the first waiting story in roster order.

Each companion has one story. Click **Choose** to preview a reply, then **Confirm** to keep its benefit permanently. Changing companions, switching pages or leaving Records cancels an unconfirmed reply. Waiting stories never expire. Nothing interrupts your orders, and you can read the ending again even after the entry drops out of History.

| Companion | What opens the story | First reply | Second reply |
| --- | --- | --- | --- |
| Edwin | Rank 1 in Forestry or Building | +15% chopping speed | +15% building speed |
| Elsbeth | Rank 1 in Foraging or Cooking | +15% cooking speed | Revive allies with 10 extra HP |
| Aldric | Win a battle | +5 percentage points of protection | +2 melee damage |
| Hugo | Rank 1 in Archery | +2 arrow damage | Start each battle with 10 arrows |
| Rowan | Company completes an escort leg, or Rowan reaches Forestry rank 1 | +15% chopping speed | +15% foraging speed |
| Ansel | Rank 1 in Mining | +15% mining speed | +15% building speed |
| Sigrid | Revive an ally or win a battle after joining | Revive allies 0.4 seconds faster | +5 percentage points of protection |

Rank 1 takes 20 XP. The benefit applies only to that companion and stacks with training, specialisation and forge patterns. Speed bonuses add to base work speed. Protection applies even without armour. Rowan counts a trip completed before she joined.

## Visit Northgate

Press **U** and choose **March to village** to send the whole company through the gate to the square. This switches everyone to Manual and replaces existing orders. Press Space if already paused. For a paid journey, take Edric’s escort contract in **N** first. The cart stops at the gate. Continue into town with **U**.

Without safe passage, patrols pause the game on contact. Select the Reaver in the enemy list, press P and fight beside your companions. After each victory choose **North Road** and **Enter village** to resume an independent march. On an escort choose **Guard cart**. If you lose, rest in camp before trying again.

Once you or a travelling companion reach town, press **U** or click a service label over a resident. The village panel pauses the clock. Use the tabs to change speakers and the question below each portrait to hear their story. **View square** centres the camera. Close with Esc or U to let time pass. The villagers walk to work in the morning, gather at the inn after work and go home at night.

| Place | Hours | What to do |
| --- | --- | --- |
| Guildhall | 07:00–20:00 | Ask Reeve Alda about a job, accept it, then report back. Each job pays once. Earlier patrol victories and an opened strongbox count. |
| Rowan Inn | 06:00–23:00 | Ask Merrin about the missing seal to add a waypoint to N. Spend 6 silver on a meal and rest for everyone currently in town, restoring hunger, energy and up to 35 HP each. |
| Forge | 07:00–19:00 | Buy a permanent pattern from Torsten. Tempered edges add 4 melee damage. Steel arrowheads add 4 ranged damage. Reinforced seams add 8 percentage points of protection to gambesons and mail. These bonuses cover matching equipment across the company, including future recruits. Inspect totals in L. |
| Market | 08:00–19:00 | Buy or sell timber, stone, meals, bows, gambesons and mail. Lina has a separate purse and stock that reset at midnight. Trade uses your camp storage. M still opens the travelling market. |
| My stall | 08:00–19:00 | Rent a counter and sell to Merrin, Odo and Nell. See [your first day alone](#your-first-day-alone). |

**Recruitment.** You can hire all three of Rowan, Ansel and Sigrid after a solo start, or any two after a group start. The personal party limit is six. Soldiers have a separate roster. Sigrid is a sword guard in mail with a buckler. She costs 32 silver before discounts and only joins at the inn. Confirming a tavern hire places the recruit beside the inn. There are no dismissals in this build. Leave a place open for Sigrid if you want her.

**Reputation.** Map both camps or clear both patrols for 28 silver, deliver four prepared meals for 18 and recover the seal for 22. Follow any order. Every completed job raises your standing and takes 2 silver off the price of each inn hire and forge pattern. Known unlocks better buying prices, Trusted adds 1 silver per item sold and Honoured gives the best purchase prices. After visiting, you can check job progress in U from the road, even when the guildhall is closed.

**Scope.** Northgate has six residents and four speakers. Services use dialogue panels in the outdoor village. The village runs on the camp clock. Rest at the inn is instant. Buildings are scenery with navigation footprints. You can build and harvest in the pass. Return with N and **March home** or take Edric’s return contract.

## Your first expedition

This walkthrough covers the armed escort. End safe passage at Briarwood first. For peaceful exploration, see [your first day alone](#your-first-day-alone).

1. Press **N** to open the expedition journal. Time stops while you read it. Choose **Accept and march** to meet Edric and escort his cart north. For an independent expedition, use **Scout north** or move your scouts by hand.
2. Journal march orders select the whole company, cancel current work and set duties to Manual. Escort orders also select Box formation and walking speed. If the game was already paused, press **Space**. Use **WASD** or click the minimap to pan away. **Follow party** tracks your selected group.
3. Keep a companion alongside the green diamond. Edric waits when you leave him behind. **Regroup** or **Guard cart** sends the company back to him and continues the journey. If you leave the road for treasure, use **N** and **Continue escort** to resume.
4. Contact with a patrol pauses the fight. Select the Reaver in the enemy list to focus attacks, then press **P**. Use **Z** to brace companions and Ctrl + right-click a fallen ally to give aid. When the cart is in danger, keep the enemy away from it. Eight seconds of uncontested looting costs you the cargo. A lost fight sends you back to camp. Rest and retry the unpaid leg from **N**.
5. After victory, **Guard cart** resumes the escort. Choose **Resume** instead to take a detour. Victory puts equipment on the shared rack. Approach each chest to collect its silver and two meals. A **March** button appears beside each known site in the journal. Look for a third cache off the western side of the road between the two camps.
6. Reaching Northgate earns **34 silver**. Open **N** again for a return contract worth **26 silver**. The return ends at the roadside pickup point. **March home** takes you to the watchfire. Reassign camp duties with **J**.

The northern woods share a continuous map with Briarwood. Scouting uncovers terrain permanently. Camera movement alone reveals nothing. Moving patrols drop out of sight at distance. Cleared bands stay defeated. Each cache and escort leg pays once per settlement. There are two patrols, two camps and one road. Building and gathering are confined to the original pass. The escort cart follows the road and has no collision or individual health bar. Its cargo can be lost to plunder. Time, hunger and injuries persist during travel. Camp inventories and the market remain accessible outside combat.

## Hire both travelling recruits on the first day

1. Press **M** to meet Marta. Open **Contracts** and accept Bridge repairs. You start with 32 silver. The market pauses the clock. Close it with M or Esc.
2. With the original four selected, right-click a pine. Wait for them to bring eight timber to the rack. Only delivered goods count.
3. Before 18:00, press M, open Contracts again and click **Deliver**. Five timber earns 21 silver. Now you have 53 silver.
4. Under **Recruit**, hire Rowan and Ansel. Click once to see the fee and again to confirm. Rowan, a bow user in a gambeson, costs 24 silver. Ansel, an axeman with a buckler and mail, costs 28. Both are permanent hires with a single fee. You have one silver left.
5. Click **View roadside stop** to find the recruits. They join in hiring order. Use 5 and 6 to select them, unless those keys already recall groups. Tab selects everyone. Use J to give them duties and L to change their equipment. They have the same needs as the original company. Allow for six beds and extra meals.

## Travelling merchants

M opens the market from anywhere outside a raid. You can also click the silver coin over the trading spot. Open Trade to see the closing hour. A gold diamond marks active orders. Trading starts at 08:00 and normally ends at 18:00. Marta the provisioner and Oswin the ironmonger alternate days. Their wares, prices and supply orders differ. You can inspect a closed market, then leave the panel to let time advance.

**Trade** and **Workshops** buy or sell one unit per click, or five with Shift. Purchases cost silver and depend on the trader's stock. Sales use the trader's finite purse. Timber and stone go into the shared stockpile, meals into the pantry and equipment onto the shared rack. To sell a companion's spare gear, return it to the rack in L. You can also sell loot after a victory. A new visit brings fresh goods and 100 silver in merchant funds.

**Contracts** include two merchant requests and one seasonal order each day. Each pays the listed reward once on full delivery. The order draws supplies from the same storage as trade. Accepting an order reserves no goods. Unfinished orders expire at closing with no penalty. Buyer rewards are independent of the trader's purse. During raids, trade stops and game time still counts toward deadlines.

**Marketplace** costs five timber and two stone. Select builders, press B, click View camp clearing and choose the Marketplace at the bottom of the list. Rotate with R before placement. A finished stall moves trading into camp, increases the price you receive by one silver per item and reduces many purchase prices. It also keeps the market open until 21:00 at tier I, 22:00 at tier II and 23:00 at tier III. Only one stall can be built.

## Try the armoury and archery

In a new camp, Hugo carries a hunting bow and has an axe and buckler in his pack. Aldric wears mail. Edwin and Aldric carry swords and Elsbeth has a short blade. All three melee fighters have bucklers. The rack holds a spare bow and a gambeson.

1. Press **L** to open Gear. The world pauses. Click a portrait or use 1–6. The arrows beside the preview rotate the character.
2. Select Elsbeth, choose **Hunting bow** and click **Take & equip**. Repeat with **Gambeson**. She now joins Hugo as a second archer. Her short blade and buckler stay in her pack.
3. Close with L or Esc. Press **V**. Choose Raiders and click the third raider button to change Cutthroat to Bowman. Choose Sound the horn.
4. Click the Reaver row to focus companion attacks. Press P and move Edwin into the fight. Watch the arrows fly and the quiver marks beneath the health bars empty. Pause and select your two archers if you want to redirect their shots while the melee fighters hold the line.
5. Accept surrender or down all three to recover three items. Open L after the encounter to issue them. A defeat awards no loot.

## Equipment and crafting

Pack counts include worn items. Gear has its own inventory separate from the four resource spaces in I. Choose an item to see its actions and crafting costs. **Buy missing supplies** opens the market when available. Return to see the same companion and item. **Take & equip** transfers a rack item to the selected companion and equips it. **Equip** switches to a piece already in their pack. **Return to rack** returns a spare, shield or armour piece to the shared rack. Switch weapons before returning the current one. Equipping a bow automatically stows a buckler. Switching back to melee equips an owned buckler.

**Craft** spends delivered materials immediately, adds one piece to the rack and updates the stockpile. The highlighted companion gets Smithing XP. The price shown includes their Smithing discounts. The table below gives base costs and weapon values. Crafting uses camp stock without another building or a worker queue. Crafting, gear transfers and the creator are unavailable during a raid. Gear changes apply to the field model and carry over when editing Edwin.

| Item | Timber | Stone | Effect |
| --- | ---: | ---: | --- |
| Arming sword | 3 | 2 | 20 damage every 1.55 s |
| War axe | 2 | 2 | 24 damage every 1.85 s |
| Short blade | 1 | 1 | 16 damage every 1.18 s |
| Hunting bow | 3 | 0 | 27 damage every 2.05 s, up to 7.5 m |
| Buckler | 2 | 1 | Halves incoming damage while braced |
| Gambeson | 2 | 0 | Reduces damage by 15% |
| Mail shirt | 3 | 4 | Reduces damage by 30% |

Armour applies after shield protection. Archers start each battle with eight arrows, or ten for Hugo if he chose to fill his quiver. They switch to a backup knife within 1.45 metres or when their quiver empties. The bow needs both hands. Z lets archers hold their ground without a shield bonus. Shots require a clear path on the navigation grid. Arrows aim at the target's position when released, so moving targets can evade them. Shots only damage the intended target.

On victory the rack receives one item per fallen or surrendered enemy. The Captain gives a mail shirt, the Reaver a war axe, the Warden a buckler, the Bowman a hunting bow and the Scout or Cutthroat a short blade. The result screen lists the recovered gear. The creator's sidearm and clothing remain cosmetic. Combat damage and protection follow Gear.

## Defend Briarwood Pass

Press **V** and choose **Sound the horn** to start a repeatable raid. The practice raid is available when everyone is in the pass and there is no active escort. Northern patrols engage on contact unless safe passage is active. Starting the fight wakes sleepers, cancels current orders and leaves all standing duties, packs, delivered supplies and construction progress intact. The company fights from its current position. The game pauses for your opening orders.

1. Click an enemy row to direct companions. Press P to fight and P again to pause. Try ½× for a slower battle.
2. Watch the little gold bars under the health bars. They fill as a fighter prepares to strike. Moving clear before impact can avoid damage. Keep your company close so the front fighter has support. V centres the camera on Edwin.
3. Press Z to brace the selected fighters. They hold position and attack enemies within reach. A buckler halves incoming damage while braced. Ctrl + right-click the ground to move companions or an enemy to pursue, or press X to stop and return to automatic defence. Idle melee fighters engage enemies within three metres. Archers can engage from farther away. Hold Shift as well to queue ground movement. Attack, brace and aid orders replace the selected fighters' current actions.
4. If someone falls, select a standing companion and Ctrl + right-click the red cross or fallen body. The nearest selected helper moves in and starts with a three-second revival to 35 HP. First aid ranks and invested Resolve reduce this time. First aid specialists restore 50 HP. Elsbeth’s bandages can add 10 HP to either amount. Cover the helper. A fighter below 50 HP moves 20% slower and deals 20% less damage.
5. Break enemy morale or bring down every attacker. The raiders win if everyone falls or the stockpile loot timer fills. The timer fills in eight seconds and recedes when the raiders leave the supplies. Losing costs up to three meals. Fallen companions get back up at 20 HP after the battle. There is no permanent death.

Choose **Manage recovery**, click Sleep for an injured companion and press Space. A basic bed restores three HP per second even when rest is already full. Companions with standing duties seek a bed between tasks when injured below 50 HP. You can build extra beds before another raid. A rematch keeps current HP and stock.

Injuries, food and rest persist between camp and combat. Camp tools, building and the creator reopen after combat. You can use K during the battle.

## First evening in camp

1. Press Space to pause, then J to open Duties & rest. Give Edwin the Woodcutter duty, Elsbeth Miner, Aldric Forager and Hugo Cook. Press J to close and Space to resume. Click the crest to look at camp.
2. Press B to build. A Hearth cottage costs 8 timber and 4 stone and sleeps two. A Camp cot costs 2 timber. Those plus the starting tent give the original four a bed each. The storehouse objective is optional. The original rack already accepts deliveries.
3. Select a builder or a group and place each building on clear ground. The party works together. Companions resume their duties after direct orders. For a dedicated builder, choose Builder in J. Builders seek unfinished sites.
4. Try 8× to watch night fall. Use J to give someone a meal or send them to a free bed. The gold and blue-green bars under each portrait show food and rest. Both turn red below 20%.
5. Press K to save. On a later launch, press K again and choose Load for that slot.

## Food, sleep and duties

A day takes 6 minutes 24 seconds at 1×. At 8× it takes 48 seconds. The simulation stops for Space, the controls guide, the creator, the almanac, the market, armoury, muster roll, service briefing, records, road journal, village services and save ledger. The Duties, Build, Production and Packs panels allow time to pass unless paused.

Right-click a berry marker to gather one portion per worker. Each patch holds six portions and regrows eight game hours after it empties. Foragers repeat the job. Berries go straight to the shared pantry. Right-click the watchfire or use Cook with selected in J. Each batch costs two portions and makes three meals, or four with a Cooking specialisation. Cooks pause production at 12 or more meals. A hungry companion automatically eats at 35% food when a meal is available. Each meal restores up to 65 points.

Right-click the tent, cottage or cot to sleep there. Sleep in J finds a free bed. Beds are reserved while travelling and released on waking or cancellation. Workers with standing duties seek a bed below 24% rest between tasks. Manual companions sleep on request. Low food or rest slows movement by 20%. There is no starvation damage. Indoor sleepers disappear into the shelter. Cot sleepers lie on the cot. The number on a bed marker counts reservations.

Changing a duty replaces current orders. Woodcutters and miners start with automatic tools and hauling. You can change these in Packs. X clears duties and orders for selected companions. They keep their packs.

## Saving a settlement

K opens three local slots under the Godot user data folder in files named briarwood_1.dat through briarwood_3.dat. Confirm before overwriting or loading. Saves include the leader look, camera, groups, time, pause, jobs and queues, needs, deliveries, depleted resources, buildings and work in progress. Menus and unplaced previews are transient. The title screen lets you load a camp or start fresh. There is no autosave. The reader accepts formats 5–24. Format 24 adds the starting roster size, safe passage, stall rent and daily sales. Earlier saves keep their original group and patrol behaviour. Format 23 added the siege role, spent provisions, ram travel and swing, gate health, timed relief, capture progress and report. Format 22 saves the oath, service record, pending muster, active call and levy report. Older companies start free of any oath. Format 21 added the temporary field, formation states, command, reserves, return positions and camera. Format 20 introduced service trust, earnings, the current contract, progress, return positions and the lord’s troops. Older companies begin with a clean service record. Format 19 introduced the military roster, wages, equipment, assignments, officers and active deployment. Older saves start with no soldiers. Format 18 introduced the selected group, surrender offers, pursuits and battle reports. Older camp raids use the original three enemies. Format 17 introduced combat roles, active orders and defensive posts. The wheel and unconfirmed targets close on load. Older slots receive default roles. Older battles switch Edwin to direct control while keeping committed attacks. Format 16 introduced stamina, dodge movement, aim, attacks and duels. Opening the ledger releases held controls. The restored date determines the season. Existing v1.3.2 fields retain their deadlines and original yields. Older merchants gain workshop stock and a third order. Saves from before v1.3.2 start with empty production stores and queues. New saves keep crops, snare timers, ingredients, batches and producer assignments. Camps from before v1.3.1 start with basic buildings, empty processed stores and fresh renewal timers on depleted nodes. New saves preserve tier progress, processing orders, targets, stocks and renewal deadlines. Versions before v1.1 keep their world and start with fresh level 1 records. Existing v1.1 records carry over and count toward stories at the next full hour outside combat. The new save format preserves waiting stories and permanent replies. Use a different slot for the first v2.0.0 save to keep the original intact. Pre-armoury saves retain the original melee kits. Pre-market camps start with 32 silver. Saves record personal experience, attributes, focus choices, morale, loyalty, history, daily bonuses and arrow ownership as well as village jobs, reputation, rumours, local goods, upgrades, explored ground, caches, patrol victories, escort progress and field battles. New saves also preserve recruits in order, silver, trader stock and purse, contract progress and the marketplace. They include combatants, HP, targeting, movement, attack timing, first aid, plunder, gear, loot, ammunition and arrows in flight.

## Build your first storehouse

1. Click Edwin's portrait, then Shift-click Elsbeth. Right-click the log marker on a pine. They automatically equip axes.
2. Select Aldric and Hugo the same way. Right-click the stone marker on a boulder. Press R to run or select 2× for faster travel.
3. Let both teams work. They carry materials back to camp when their packs fill or the resource runs out. Click the timber or stone count to centre the camera on the rack. The top bar counts only delivered supplies.
4. When you have 6 timber and 4 stone in storage, press Tab, then B. Click **View camp clearing** and **Place** next to Storehouse. Move the preview over clear ground near the centre of the view. Press R to rotate. A green preview means you can left-click to place it. Red means the site is too close to an obstacle, road, map edge, companion or destination.
5. The selected companions walk to the site and build together. You can stop and later right-click the hammer icon to finish. Costs are deducted just once at placement. A finished storehouse accepts deliveries and shortens local hauling trips.

The lantern post costs 2 timber and 1 stone. It lights a small area around the post. Right-click or press Escape to cancel a preview before committing supplies. Use Demolish in Build → Camp works to preview salvage after placement.

## Packs and supplies

Press I to inspect the company packs. The four squares beside each name show actual cargo. Each pine yields 8 timber and each rock yields 6 stone. Tools do not consume pack space. Auto equips the right tool for each job. Fixing the tool to Axe or Pick restricts the companion to compatible gathering orders. Building automatically equips a hammer.

Switch delivery to Manual to keep gathered items in a pack. T sends selected carriers to the original stockpile. You can also right-click the rack or a finished storehouse. All depots share the same materials. Automatic haulers use the nearest depot and return to an unfinished resource until it is depleted. Stop cancels existing orders and keeps cargo. Minimap orders are always movement commands.

## Controls

These are the company controls. During combat use the [personal combat bindings](#try-personal-combat) above.

| Action | Input |
| --- | --- |
| Open or close the controls guide | H or F1 |
| Select one | Left-click a companion or portrait |
| Select several | Drag a rectangle with the left button |
| Add or toggle | Shift + drag to add, Shift + click to toggle |
| Select all or clear | Tab or Esc |
| Assign and recall groups | Ctrl + 1–9 to assign, then 1–9 to recall. Unassigned keys 1–6 select individual characters |
| Move to the ground or map | Right-click |
| Queue movement, gathering or delivery | Shift + right-click |
| Company records, skills, attributes, stories and history | P outside combat. In the creator, P opens outfits |
| Northgate services, quests and travel | U outside combat |
| North Road journal and escort | N outside combat |
| Farmer’s almanac | O or click the season at top left |
| Trade, contracts and recruitment | M outside combat. Shift-click Buy or Sell for five |
| Battles, feudal service and sieges | F4 at the pass. Ctrl + 1–4 selects a formation |
| Mercenary service | F3 at the pass. Command the Reed Guard below the minimap when entrusted |
| Military company | F2 outside combat. Click unit orders on the left during battle |
| Equipment, transfers and crafting | L outside combat |
| Start a raid / focus the current fight | V |
| Give battle orders | Hold Tab or click Orders. Tap Tab to select all companions |
| Change a combat role | Click the role beside a companion’s name in battle |
| Focus companion attacks | Ctrl + right-click a raider or left-click a row in Raiders |
| Brace / release | Z / X |
| Give aid | E nearby, or Ctrl + right-click a downed ally with a standing fighter selected |
| Production crew, ingredients and batch orders | Y outside combat. Shift-click + or − for five |
| Duties, meals and sleep / local saves | J / K |
| Forage, cook or rest | Right-click a berry patch, watchfire or bed |
| Packs / manual unloading | I / T |
| Process materials, upgrade or demolish | B, then use Camp works |
| Assign a duty to all selected | Shift-click a duty in J |
| Build / rotate preview / cancel | B / R / Esc |
| Switch between walking and running | R or the formation menu beside the portraits |
| Cancel orders for selected characters | X or Stop |
| Change formation for the next order | G or Box, Line, Column |
| Pan | WASD or left-click the minimap |
| Orbit and tilt | Middle mouse drag, or Q and E to orbit |
| Zoom | Mouse wheel |
| Focus | F, double-click a portrait, or click the crest to view camp |
| Toggle tactical pause | Space at camp, P in battle |
| Game speed | ½×, 1×, 2× and 8× buttons or minus and plus |
| Edit Edwin's appearance and return | C or Company → Character, then Company to return |

The dotted lines show the current route and links between queued destinations. A formation assigns destination slots. Characters can break ranks to navigate. Map bounds are marked by dashed lines. Foreground trees hide their crowns when they obstruct companions.

## Character workshop

Press C and use Body, Hair, Attire or Gear. P opens the four reference outfits. Drag to rotate, scroll to zoom and use 1–3 for full, portrait or overhead views. R randomizes the look. Switching hairstyles uncovers the head. Choosing a cloak colour adds a short cloak if neither cap nor cloak was visible.

**C** returns to the main menu before you start. In a running game, **To camp** applies the appearance to Edwin and keeps existing orders. **Save default look** or S writes a single appearance slot to user://character.json for the next launch. This is shared with the earlier workshop. Save replaces the previous appearance. Use K in Company mode for a full settlement save. Loading a settlement restores its leader without overwriting the separate character file.

## Technical notes

- seasons.gd and seasons.gdshader handle the calendar, planting rules and landscape. almanac.gd draws the seasonal guide.
- production.gd manages fields, snares, station reservations, queues and outputs. production_panel.gd draws the order screen and production_art.gd builds the five workshop meshes.
- labour.gd coordinates work, inventory transfers and construction. craft.gd creates tools, baskets, a storage rack, building stages and lights. Gathering nodes and buildings use the same obstacles as navigation. Depleted nodes leave a stump or rubble behind.

- demo.tscn opens the title over the character workshop. workshop.gd switches between the game and creator. The layout uses 1440 by 900 design coordinates, scaled to the window.
- figure.gd and builder.gd generate the meshes in centimetres. marcher.gd generates a 13-bone Skeleton3D with vertex weights and procedural idle, walking and running motion.
- road.gd defines scenery and obstacle footprints. trails.gd manages a 25 cm A* grid with diagonal corner checks. company.gd manages destination assignment, queues, crowd movement and the tactical camera. company_hud.gd renders portraits, the map and the controls.
- fealty.gd tracks the oath, calls, muster costs, authority and favour.
- siege.gd directs the ram, checks the wall and breach, assigns relief and resolves control of the standard. siege_view.gd builds Thornwatch and animates the siege equipment.
- field_battle.gd manages formations, fixed simulation steps and spatial queries. field_view.gd batches troop meshes at three levels of detail. meadow.gd builds the ground, track, plants, fences and woodland. field_panel.gd draws the briefing and command panel. field_save.gd checks saved field data.
- service.gd tracks Harland’s commissions, troops, orders, trust and pay. service_panel.gd draws the briefing and battlefield objective.
- military.gd handles soldier records, wages, unit orders and deployment. military_panel.gd draws the muster roll and unit controls.
- personal.gd handles direct input, stamina, directional attacks, defence and dodges.
- raid.gd resolves attacks after a wind-up with a final distance and line-of-sight check. Companions may briefly overlap when another member blocks the only exit. Some clothing combinations may clip during movement.
- Cinzel and EB Garamond include their SIL Open Font Licenses in fonts/.

## Verification

After importing, run these commands from the project folder with the Godot executable on your PATH. The twenty-four graphical tests need a graphical display.

```
godot --headless --script res://tests/life.gd
godot --headless --script res://tests/routes.gd
godot --headless --script res://tests/resources.gd
godot --headless --script res://tests/settlement.gd
godot --headless --script res://tests/siege.gd
godot --headless --script res://tests/siege_spacing.gd
godot --headless --script res://tests/fealty.gd
godot --headless --script res://tests/field.gd
godot --headless --script res://tests/service.gd
godot --headless --script res://tests/military.gd
godot --headless --script res://tests/skirmishes.gd
godot --headless --script res://tests/raid.gd
godot --headless --script res://tests/companions.gd
godot --headless --script res://tests/personal.gd
godot --headless --script res://tests/armoury.gd
godot --headless --script res://tests/market.gd
godot --headless --script res://tests/expedition.gd
godot --headless --script res://tests/village.gd
godot --headless --script res://tests/progression.gd
godot --headless --script res://tests/stories.gd
godot --headless --script res://tests/foundations.gd
godot --headless --script res://tests/production.gd
godot --headless --script res://tests/seasons.gd
godot --resolution 1440x900 --script res://tests/life_controls.gd
godot --resolution 1440x900 --script res://tests/demo.gd
godot --resolution 1440x900 --script res://tests/seasons_controls.gd
godot --resolution 1440x900 --script res://tests/production_controls.gd
godot --resolution 1440x900 --script res://tests/foundations_controls.gd
godot --resolution 1440x900 --script res://tests/stories_controls.gd
godot --resolution 1440x900 --script res://tests/progression_controls.gd
godot --resolution 1440x900 --script res://tests/village_controls.gd
godot --resolution 1440x900 --script res://tests/expedition_controls.gd
godot --resolution 1440x900 --script res://tests/market_controls.gd
godot --resolution 1440x900 --script res://tests/gear_controls.gd
godot --resolution 1440x900 --script res://tests/siege_controls.gd
godot --resolution 1440x900 --script res://tests/fealty_controls.gd
godot --resolution 1440x900 --script res://tests/field_controls.gd
godot --resolution 1440x900 --script res://tests/service_controls.gd
godot --resolution 1440x900 --script res://tests/military_controls.gd
godot --resolution 1440x900 --script res://tests/skirmishes_controls.gd
godot --resolution 1440x900 --script res://tests/raid_controls.gd
godot --resolution 1440x900 --script res://tests/companions_controls.gd
godot --resolution 1440x900 --script res://tests/personal_controls.gd
godot --resolution 1440x900 --script res://tests/camp_controls.gd
godot --resolution 1440x900 --script res://tests/camp_ui.gd
godot --resolution 1440x900 --script res://tests/work_controls.gd
godot --resolution 1440x900 --script res://tests/controls.gd
```

For siege screenshots, run the graphical siege check with `THORNWATCH_CAPTURES` set to an existing empty directory. It writes nine PNGs, including both openings, the breach and two paused views from the gate.

For [field performance and camera parity](HANDOVER.md#field-performance), run both modes separately. Append `-- --stretch` for the experimental 500 vs 500 case.

```sh
godot --headless --script res://tests/field_benchmark.gd
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/field_benchmark.gd
```

To reproduce the eight [graphics comparisons](HANDOFF-v1.7.1.md#visual-evidence), supply an unused output folder. The script writes PNGs and leaves your campaign slots alone.

```sh
godot --resolution 1440x900 --audio-driver Dummy --script res://tests/meadow_captures.gd -- "$PWD/../meadow-review"
```
