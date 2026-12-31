# Tribes of Cloudmarch · Field guide

[Open Cloudwatch](Cloudwatch.rbxl) · [Studio checks](QA/Ridge/README.md) · [Local Figma kit](Interface/README.md) · [Blender source](E2/Ridge/Frontier.blend)

[M2 rendering specification](LookDev/M2.md) · [Blender light rig](LookDev/FirstLight.blend) · [Studio test record](QA/Ridge/E5.json)

## Mist and automatic collection

Unexplored squares in Dominion and Sandbox use grey mist that fades over land and sea. The client draws a four-sample scattering approximation with noise, dither and drifting wisps. A layered effect takes over if Roblox cannot allocate the image. Hidden structures and units stay out of the streamed scene.

* **Dominion and Sandbox** collect production automatically on entry, at turn changes and when you make space by spending. Each village holds 60 gold, 12 wood, 12 stone, 8 diamonds and 18 food. Red means full. Producers can hold up to four turns of surplus. The optional Dominion lesson keeps the first claims interactive until you skip or end the first turn.
* **Tasks** lists affordable upgrades and unlocked construction first, followed by research, training and other ready orders. Learn Tools, then Masonry, to unlock most level 3 upgrades and one extra farm and outpost per village. Choose a placement card, then tap a gold square.
* **Campaign** keeps manual collection on the two teaching islands. From Island 3, free worker actions on eligible deposits resolve at turn end, followed by automatic gold carts and farm collection. Paid hunts and orders requiring travel stay manual. Older currency balances convert to gold once when a save is upgraded.

* **Upgrade** stays on every owned structure. A locked upgrade opens the same 30-study research wheel you use on the islands. Learn Drill to raise a military base to level 2 (Pikeman, Rider, Warden) and Engineering for level 3 (Falconer, Seraph). Guard and Archer need only the base. In matches, learn Tools to expand storage. A higher-level Study reduces gold costs.
* **Auto** sits below Tasks. Collection and research start enabled. Automatic research leaves at least 4 gold and spends no diamonds or Mythos. Guided islands keep their manual objectives through Island 2. Campaign preferences persist with the save. Match toggles apply to your side in that match.
* **Right-drag** pans the battlefield. Tap a blue square to move or a crossed blue target to strike. A new recruit can move and attack once each, in either order. On later turns, choose one. Only adjacent troops can attack structures. Destroy a palace and then occupy it to take the village. Repair captured support buildings for 3 gold. Look in Journal for combat reports.

[Studio results](QA/Ridge/Guide.json) · [Mist preview](QA/Ridge/Screens/GreyEdge.jpg) · [Task cards](Interface/Tasks.svg)

## World sizes

After Island 2 open **New game**, choose **Dominion** or **Sandbox** and tap **Size** to cycle through the maps. In PvP, both players must select the same size in the same server. Sandbox also matches all custom rules. **Continue** resumes the saved island.

| Map | Grid | Villages |
|---|---|---|
| Tiny (default) | 15 × 15 | 5 |
| Small | 20 × 20 | 6 |
| Medium | 25 × 25 | 12 |
| Large | 60 × 60 | 12 |

Each village starts with a Palace, twelve structures and a clear 3 × 3 troop area. Tap the map icon to travel. Only Dominion PvP affects league rating.

[Sky Harbor controls, motion and rankings](LookDev/SkyHarbor.md) · [World generation and balance](LookDev/TwelveVillages.md) · [Studio evidence](QA/Ridge/Harbour.json)

## E5 · The east gate

Connect Iris and open **Orders → East gate**. The gate, ward and field army share the regional battlefield. A siege uses the same turns, supplies, soldiers and hospital as the rest of the campaign. Finish Mira’s lessons or pause her guide from Tasks before starting.

1. Use **Fortify** to choose defenses. Timber has 8 HP. Six stone raises the gate to 14 HP. Two sentries fire for 3 damage each. A powered prism trades those independent shots for a 10-point burst every second turn.
2. Arm traps before inviting a raid. A cable stops the lead ground unit, a bell signals a crossing, a net interrupts a low sortie and a vane breaks formation. Each armed device fires once. Dawn can search either approach from the Palace and disarm a discovered snare.
3. Choose **Defend gate** and pick the ram, patrol or air raid. In **Garrison**, assign individual soldiers to the ward. Everyone else who is ready and nearby holds the gate. Return a guard to the group before resolving to change that order.
4. **Review siege** shows the pending formation. Shield the gate or ward for 2 wood if needed. **Resolve turn** commits the orders and advances the whole campaign. Each raid lasts up to three turns. Replay shows the latest assault from either side.
5. A breach cuts the bridge and the mine trail. **Repairs** works with no money or Storehouse. Use the ward side path, recover two timber from rubble or gather loose stone to patch the trail. Renewable timber and stone take two turns. A full gate costs 10 wood including timber waiting in cargo. Restore the Iris bridge separately from Trade routes.

[Gate and tower sheet](E2/Ridge/Bastion.png) · [Blender scene](E2/Ridge/Bastion.blend) · [Local Figma frames](Interface/README.md) · [Siege tests](QA/Ridge/E5.json)

## E4 · Armies and treatment

Open **Orders → Field army** once you have connected Iris. If Mira is still teaching the opening islands, finish both lessons or choose **Tasks → Pause guide**. In **Orders → Trade routes**, use the Storehouse and Iris charter if the field army is missing.

The permanent field roster uses the Iris road and spends your village resources. The home defense force and Mira’s instant training remain available for island battles. Field soldiers keep their ID and experience when the next island starts.

![Rider training and reservations](QA/Ridge/Screens/Booked.jpg)

1. Build the field base for 3 gold and raise an outpost for 2. It holds 20 spaces. Each of two expansions adds ten. The active and booked counts include the space cost of each class.
2. Open **Recruit** and inspect the class. A booking takes one world turn. Cancel on the booking turn for a full refund. Open **Roster**, select the trained unit and choose an open exit. A new deployment can act from the following turn.
3. Use **Move** for a single patrol. **Group up** adds a soldier to the formation. Switch to **Hold formation** in Move to preview all endpoints. If any member cannot move, the group stays put. A solo move detaches the leading soldier.
4. **Face patrol** starts a regional encounter. Check **Forecast** for cover, possible return fire and final health. Leaving the preview costs nothing. The first victory awards a Guard in reserve. Check **Outpost → Air & rail** for late-game projects.
5. Open **Hospital** to see patients and their deadlines. A defeated soldier immediately frees army space. Medical care preserves the ID and experience. A recovered soldier enters reserve until you book space and choose a deployment exit. A permanent loss stays in the roster.

![Saved on the last rescue turn](QA/Ridge/Screens/Admitted.jpg)

There is one Palace bed. A ward raises total beds to four, then six. A damaged ward keeps its patients but stops new admissions to the damaged beds. **Salvage** provides two wood next turn. **Repair bay** takes two wood and one turn. Finish before the deadline. Discharges and repairs happen before admissions and expiry. Field Medicine costs 6 gold and changes future wounds to a 70% survival roll and newly admitted patients to one turn in treatment.

[Blender models](E2/Ridge/FieldService.blend) · [Model sheet](E2/Ridge/FieldService.png) · [Local interface assets](Interface/README.md) · [Studio evidence](QA/Ridge/E4.json)

## E3 · Linked maps and trade

![Iris and Saffron in the Studio playtest](QA/Ridge/Screens/Road21.jpg)

Finish both guided islands or choose **Tasks → Pause guide**. In **Orders → Trade routes**, build a Storehouse for 4 gold and 6 wood, end the turn and connect Iris. The crossing shares a turn with Saffron. Incoming cargo becomes spendable only when it arrives. Set the Iris crew to timber, stone, farming or gold. Feed the village to add a resident. Open **Economy** for the treasury, production lines, delivery receipts and automatic dispatch.

* **Road and port.** Send timber, then use Simulate raid before it arrives. The cart waits for a bridge repair costing 2 stone. A port detour adds two turns to a delayed trip. The same cart keeps its shipment number. The east gate can consume 10 delivered wood for a one-time repair.
* **Exploration.** Move Dawn from the crossing. Roads cost 1 movement and trails cost 2. Explore north of home for ruins and south of Iris for the light. Grey tiles show the last observation. The server sends a limited view of a seeded 64 × 64 region.
* **Banking.** The bank accepts gold, diamonds and Mythos. Iris spends local funds before drawing on the treasury. Wood, stone and food are physical shipments.
* **Production.** Connect the mill, quarry and forge after unlocking their technologies. Allow room for outputs and switch on power. Check the pause reason in Machines if a line stops.
* **Scope.** Iris is a second economic settlement with a dedicated crew and local stores. Military play remains on the home battlefield. Simulate raid exercises a route disruption. The connected Studio build uses an isolated test store for QA. The downloaded place runs in session mode.

[Studio report](QA/Ridge/E3-Region.json) · [Bank](QA/Ridge/Screens/Diamonds26.jpg) · [Local Figma layouts](Interface/README.md) · [Blender models](E2/Ridge/PassageModels.blend)

### Visual rules for subsequent maps

Use the [battlefield](QA/Ridge/Screens/After21.jpg) and [regional crossing](QA/Ridge/Screens/Unloaded22.jpg) as the paired references. Build maps in CloudmarchWorld with the shared RangeStage camera, ocean, light and surface pass. Keep raised tile edges, alpine silhouettes, broken cloud banks and different ground cover across elevation bands. Use baked face variation and modeled details on roofs, fields, foundations and yards. Reserve ViewportFrames for isolated portraits and previews. Map-sized opaque previews and rows of white spheres fail the release check.

The currency is **Diamonds**. Keep legacy spelling confined to the read-time conversion, its regression test and historical records. The local Figma importer and runtime HUD use the same currency labels. Music blends the existing Sky and March tracks. Latch, Impact and Bloom provide transaction and action feedback.

![Mira explains an early End turn](QA/Ridge/Screens/MissTurn.jpg)

## Choose a next action

**Tasks** sits immediately below **Orders**. For Islands 1 and 2, **Resume lesson** goes straight to the next marked target. **Pause guide** opens free play. Use **Tasks → Resume Mira** to turn the lesson back on from the latest confirmed order. During free play, **Work queue** shows pending jobs. Scroll through affordable construction and upgrades, research, training and other actions. A task opens the relevant choice. A free claim pays immediately.

Follow one gold arrow. A wrong tap keeps your current order, turn and supplies intact. Mira explains the mistake and repeats the next action. **Back** returns to the previous choice. For settings during a lesson, open **Menu → Pause guide**.

* **Island 1** teaches the beacon, Forestry, woodcutters, hiring, harvesting and the gold and food claims. Follow the arrow through combat and Palace defense, then select **Next island** and confirm.
* **Island 2** adds a military base, archer training and ranged attacks. When a wounded ally can heal, Mira directs you to food and healing. Orders adapt to the troops, supplies and opponents in your save.
* **Island 3** begins free play. In a connected game you can rejoin after an order. If you left a confirmation open, the lesson restarts at the target for that order. Local session play lasts until you stop the test.

![Mira continues on turn three](QA/Ridge/Screens/MiraTurn3.jpg)
![Island 2 military training](QA/Ridge/Screens/MiraTraining.jpg)

**Work queue** lists unoccupied construction crews, jobs and remaining turns. Select a job to see the refund. Confirm cancellation to release the crew. A completed stage stays built. Research and worker deliveries have their own timers. If the Palace needs more wood than the starting limit of 8, build a Storehouse for 4 gold and 6 wood, end the turn and refill. Wood capacity becomes 24, stone becomes 20.

## First two turns

1. Open **Cloudwatch.rbxl** and press **F5**. Select the starting warrior and move to the beacon for 4 gold. Take it by turn 5, or by turn 4 on Ember Steps, to prevent siege fire. Hold through turn 8 or defeat both rivals.
2. Tap the marked forest. In free play you can also open **Orders → Research**. Pick **Forestry** on the gold ring, confirm 2 gold and end the turn.
3. Select the trees again. Choose **Build here** at the suggested foundation. In free play use **Next plot** to change it. Spend 2 gold to place the woodcutters. Hire the lumberjack for another 2 gold.
4. Select a worker and move up to two cardinal steps once per turn. If they already stand on timber, they can cut immediately. Work and movement have separate allowances and refresh at turn end. A worker can collect again next turn on an unspent deposit.
5. Tap the gold cart to claim up to 4 gold now, or 8 with Dispatch. Claim again if more is waiting. A cart and a free worker harvest use no construction crew. Tap the steak bubble on a farm to move its food into stores immediately. The worker and stock indicators show which claims are available. Pan by dragging and zoom with pinch or +/−.

![One study at a time](QA/Ridge/Screens/MissResearch.jpg)

## Field trades

| Research | Worksite | Specialist | First yield |
|---|---|---|---|
| Forestry | Woodcutters | Lumberjack | 4 wood |
| Mining | Quarry | Stonecutter | 3 stone |
| Geology | Diamond mine | Diamond miner | 1 diamond |
| Hunting | Hunting lodge | Hunter | Spend 2 gold for 1 citizen and 5 food |
| Prospecting | Gold works | Prospector | 4 gold |

Raw deposits yield up to three times, subject to storage. A hunt clears a herd in one action. Research Forestry to build a lumber hut on cleared woodland. The starting gold mine and farm keep producing while held. The farm stores up to 15 food. Each citizen uses one food at settlement. Four surplus food adds a citizen. Trade two food for two gold at the market, or spend two food treating a wounded soldier.

## Defense

**Orders → Defense** opens the army and defenses. A military base costs 3 gold and brings the living troop limit to three. Each troop takes one slot. Tap a portrait for free slots, health, range and damage. A full roster needs outpost capacity. When an exit is blocked, move the unit standing on an open edge next to the base. Train immediately for 4 gold. When gold is short, the confirmation offers 1 diamond instead. Drill unlocks the second base level. Engineering unlocks the third.

Each friendly army outpost adds two spaces. A friendly soldier on the post or on any of its eight neighboring squares gets +3 damage against visible targets with a clear shot. It heals up to 4 HP at turn end. Bonuses do not stack. Take back a lost post to restore the benefit. Select a post for the living roster.

Choose **Walls**, select a tile and select an edge. The adjacent tile shares that edge. The three levels cost 2, 3 and 4 gold and give 4, 8 and 12 HP. Walls block movement and sight. Enemies batter through them. Blue marks friendly structures, red marks captured or wrecked sites. Defeat the raiders and reclaim the site to resume production.

Research carries between islands. Worksites, workers, defenses and wild deposits belong to the current battlefield. Restarting a defense creates a new battlefield. Confirmed investments on the old battlefield are spent. Palace supplies and permanent construction travel with you.

![Army slot limit](QA/Ridge/Screens/ArmyLimit.jpg)

## Saves and sound

The standalone file displays **Session**. Its progress lasts until Stop. Use the cloud-connected Cloudmarch place in Studio with DataStore access for cross-session saves. One campaign key replaces split saves. An existing Saffron village takes priority over the old Reach save. Legacy data stays intact. Queued work can settle for up to eight hourly shifts away. No offline enemy turns.

The original music, effects and ambience are bundled in [Audio](Audio). If a Studio update removes them, run [SetupCloudwatch.ps1](SetupCloudwatch.ps1) on Windows while Studio is open. **Menu → Sound** switches the three groups independently. Public Roblox playback still needs authorized audio asset IDs.

![New buildings, ruins and grass from Blender](E2/Ridge/Frontier.png)

---

## Earlier milestones

The following notes describe the controls and builds at their original milestones.

## Tribes of Cloudmarch · E1

[Open Cloudwatch.rbxl](Cloudwatch.rbxl) · [E1 playtest record](QA/E1/README.md) · [Control sheet](E1/Saffron.svg) · [Blender source](E1/Saffron.blend) · [Terrain](E1/Saffron-Highlands.blend)

![Sunward village at the start of turn four in Studio](QA/E1/E1-03.jpg)

## First settlement

Select **Play (F5)**. The Edit preview preserves the original cloud ring and Phoenix. In Play, Saffron opens on a river valley. Tap buildings or labels, drag to pan and use the wheel, pinch or zoom buttons. **Home** centers the view. **Menu → Classic R4** opens the earlier game for this play session. Restart Play to return to E1.

1. Tap **Palace → Hire → Hire for 4**. Select the **Grove**, confirm **Gather** and end turn one.
2. Select **Crew → Collect** and end turn two. Keep the lumberjack idle.
3. Choose **Build → Storehouse → Confirm**, then **Worker → Grove → Gather** and end turn three. The other project upgrades the mine. **East gate** previews stand and retreat. These forecasts do not start combat.
4. Reopen the connected Cloudmarch experience and choose **Resume**. The storehouse has room for 24 wood. **History** reopens receipts without applying them again.

### Saves and sound

The cloud-connected Studio place uses a separate Studio DataStore. The local file has no universe ID and displays **Session only**. Each confirmed order persists before the server acknowledges it. Save failures prompt a reload. A player record retains 64 recent receipts, 36 history entries and a monotonic revision. Older retries fail the revision check.

Local audio uses the bundled original Ogg files through CloudAudio. If Studio updates, run [SetupCloudwatch.ps1](SetupCloudwatch.ps1) with the new Studio version open to restore the local audio folder. Menu → Sound toggles music, ambience and effects. Public game audio needs authorized Roblox asset IDs. This build is a Studio save.

### Sources

[Settlement](E1/Settlement.luau) owns gold, wood, crew, carryover and construction. [E1Server](E1/E1Server.server.luau) validates each request again inside UpdateAsync. [E1Client](E1/E1Client.luau) and [SaffronView](E1/SaffronView.luau) bind Figma controls and Blender models to these receipts. See [the build notes](E1/README.md).

## Classic R4 reference



[Open the Studio place](Cloudwatch.rbxl) · [Studio test record](QA/R4-Verification.md) · [Figma prototype](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=21-2204) · [Blender project](R4/Cloudmarch-R4.blend)

![Sunward at Saffron, captured in Studio](R4/DesktopR4Title.jpg)

### Playing the Classic R4 option

1. Open **Cloudwatch.rbxl** from this folder. Saffron, the Phoenix and an electric Rider stand above the clouds in Edit mode. Press **F5** to start a player session. Studio's **Run** command skips the player.
2. Select **Menu → Main menu → Classic R4** and choose **New Game**. The name below the diorama cycles through four previews. You always command Sunward against Rainvale, Nightfin and Rosethorn.
3. Select the Warrior to the right of Saffron. Pick the blue destination one tile east. Five newly discovered tiles raise your score from 545 to 570. Drag empty space to pan. Use **Map** to change scale.
4. Open **Tech Tree** and research Riding for five gold. Use **Next Turn** to let your rivals act. Tap Saffron to train a Rider when you can afford it and the city tile is free. Tap an enemy in range to check the forecast before choosing whether to attack.
5. **Menu → Settings** controls motion, music, ambience and effects independently. **Resume Game** returns to the current server's match. Stopping Studio resets it.

## Local audio

The authoring installation already has the sounds. On another Windows machine, extract the complete kit, open the place and run `.\SetupCloudwatch.ps1` in PowerShell from this folder with Studio open. Start a fresh Play session. Run the installer again after Studio updates if needed. It checks the Ogg copies under the running Studio version's content/sounds/CloudmarchR4 and refuses to overwrite any different file.

Music, district loops and effects use local Studio paths. Public playback needs authorized Roblox audio asset IDs, updated routing and a test in the intended experience. No publish or audio upload is included.

## Source and scope

- [Studio opening](R4/StudioFront.jpg) uses persistent pieces. Play builds the [angled board](R4/DesktopR4.jpg) from the Blender triangles in [Atlas](R4/Atlas.luau). If runtime mesh allocation fails, the client uses simplified parts. The old naval previews are archived in ServerStorage.
- [Focus studies](R4/Studies-Focus.png), [Map studies](R4/Studies-Map.png), [troops](R4/Forces.png) and [buildings](R4/Works.png) document the art pass. [Figma frame IDs](R4/Figma.json) identify the 36 editable interface screens. See [tokens](R4/Tokens.luau) for live colors.
- [The supplied 100-page guide](Guide/Tribes-of-Cloudmarch.pdf) and [master prompt](Guide/Cloudmarch-Master-Prompt.md) describe the original baseline and roadmap. The R4 test record supersedes the older v2 verification. Mythology is a preview. Home guardians cannot fight. Field allies and their quest economy belong to R5.
- Edit this place directly in Studio. The older root build script produces a separate place. Use this folder's **CloudClient** and **CloudAudio**, plus **R4/Atlas**, **R4/Highlands** and **R4/Tokens**. Realm, RealmTests, CloudServer, CloudKit and Vista are in the repository root. Run the checks in the [test record](QA/R4-Verification.md) after saving.
