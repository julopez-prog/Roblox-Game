# Field guide · Studio checks

[Current test record](Guide.json) · [Research wheel](Screens/StudyGuide.jpg) · [Military base](Screens/Base8.jpg) · [Movement](Screens/Move8.jpg)

* The five interactive runs cover Dominion, Sandbox and an Island save. A second series of five starts ran the rule tests on the final build. The server used an isolated Studio DataStore and uncached reads. Check `preferences` for the before and after save, and `finalSuites` for the five loads of revision 7.
* In a local test copy, run [the terrain sweep](harbour-sweep6.luau) and expect 1,212,500 tiles across 1,000 seeds. Run [match rules](harbour-rules6.luau), [campaign features](features.luau), [siege checks](siege-rules.luau) and [the island regression tests](../../E2/StudioChecks.luau) in Studio. Keep trial attributes unset in the release.
* The [two-client harness](harbour-twoClient.luau) uses the [test server](harbour-twoServer.luau) in an offline copy. The default test is 60 × 60. To repeat on a smaller board set both Size values and the expected village count to 15 and 5, 20 and 6, or 25 and 12. Each client checks auto-collection, moves a Guard and upgrades the mine. The second side concedes. The clients check a protected loss and a 40-point win.
* Run `uv run --with zstandard --with pillow python Cloudwatch/QA/Ridge/verify.py` from the repository with FFmpeg installed. It decodes the saved place and checks scripts against source files and Studio fingerprints. Earlier records below describe older builds.

## E5 · Defense and reconstruction

## Twelve villages and Sky Harbor

- [Test record](Harbour.json) lists five Studio runs on the connected test place, one two-player local Studio test, an uncached save probe and 1,000 generation checks. The campaign fixture starts at the end of Island 2. Each server test uses a separate test scope from production. Keep `Trial` and `TestSeed` unset for normal use.
- In an isolated copy, run [the terrain sweep](harbour-sweep6.luau) in Edit and read the attributes on ServerStorage.BiomeCheck. The earlier release tested 4,536,000 cells. The [rules exercise](harbour-rules6.luau) runs on the test server and keeps fixtures in memory.
- For the multiplayer exercise use the offline Studio place. Temporarily install [the server harness](harbour-twoServer.luau) and [the client harness](harbour-twoClient.luau) as Script and LocalScript under ServerScriptService and StarterPlayerScripts respectively. Drive StudioTestService with ExecuteMultiplayerTestAsync(2, "Cloudmarch QA") from plugin context. Remove both before saving. The test pairs two simulated clients, moves both guards, checks automatic collection and upgrades both mines and verifies the win and protected loss. The [rating probe](harbour-save.luau) separately checks duplicate-safe settlement against test DataStores.
- [Source and place verifier](verify.py) decodes the saved binary before comparing scripts, model archives and historical evidence. Archived E5 and earlier sessions are retained separately from the new test runs. The local Figma import is exercised by Interface/check.cjs against a mock document.


[Recorded saves, visible controls and checks](E5.json) · [Server rules](siege-rules.luau) · [Studio fixtures](siege-fixtures.luau) · [Uncached readback](siege-readback.luau) · [Client observations](field-ui.luau)

The expansion guide sets the E5 gate on page 144. Pages 74–80 describe the attack sequence. Pages 91–92 describe the local repair route. The following five Studio Play sessions exercise the E5 requirements on one saved build. Later campaign and mythical scenarios from page 147 remain outside E5.

| Session | Save | Evidence |
| --- | --- | --- |
| 1 | A | Four soldiers held the gate and [one guarded the ward](Screens/WardDuty.jpg). Removing the override restored five. The ram left [3 HP](Screens/FirstHit.jpg) before [breaking through](Screens/GateBreach.jpg). |
| 2 | A | [Reloaded the breach](Screens/BreachReload.jpg), switched the [replay perspective](Screens/RaidLog.jpg), defended the ward and [rebuilt the gate](Screens/GateFixed.jpg). The bridge still needed its own repair. |
| 3 | B | Armed the [snare, bell and vane](Screens/Tripwire.jpg). Confirmed all three fired once against a patrol. [Twin towers](Screens/Battery.jpg) selected their targets independently. |
| 4 | C | Upgraded to stone, [fused the towers](Screens/Prism.jpg), armed the lift net and committed [one shield](Screens/BlueShield.jpg) during an air attack. |
| 5 | D | Starting with [no treasury or building supplies](Screens/NoStores.jpg), salvaged wood, gathered stone and [restored the mine trail](Screens/TrailFixed.jpg). Both external routes stayed closed. |

### Reference checks

The [server suite](siege-rules.luau) replays the accepted request ID after each valid action. The timber wall falls after two hits of 5 and the upgraded stone wall after three. In the two-turn comparison against the heavy ram, two sentries reduced its health from 28 to 16. The prism reduced it to 18. Against three light troops, the pair left 2 gate HP while the prism allowed a breach. A separate run took the grid down before a charged shot.

The repair test also starts with 4 wood, spends 2 on the bay and adds 6. The preview must identify a shortage of 2 before rebuilding. The next island retains the bay, the broken gate and the exact stock. Salvage stages the remaining timber. Completing the repair leaves both stored and staged wood at zero.

### Reproduction

Use an isolated Studio setup session in a connected test place. Run the server fixture to generate a fresh prefix and seed the `Cloudmarch_E2_Checks` store. It refuses existing keys. A has a ward and five ready field soldiers. B and C have advanced research. D has a Palace, no army or Storehouse and both routes closed. P is a spare practice copy. These advanced fixtures start after the charter and opening tutorials.

Set the E2Server Trial attribute to that prefix plus the letter in the table and TestSeed to 9. Start a new Play session per row with the same Studio test account. Follow the steps in E5.json through the player interface. @ entries mark captures. End opens a review during a siege. Pressing Resolve turn submits the order. Check the visible revision against the cache-disabled readback. Compare the end of A's first session with its next start. Stop Play and clear test attributes before saving. The released file has no test keys enabled.

Run `uv run --with zstandard --with pillow python Cloudwatch/QA/Ridge/verify.py` with FFmpeg and ffprobe available. This compares the saved binary with the Luau sources and model data. The verifier distinguishes the historical build records below from the E5 sessions.

### Debugging and limits

- The first recovery test stalled at 8 wood against a cost of 10. Rebuilding now spends stored timber plus overflow waiting at home, charging exactly 10.
- Switching to the attacker replay exposed a missing actor ID in a snapshot. Snapshots now contain the ID and the display uses stable row order. The two views filter the same event sequence.
- A repaired gate still showed an earlier breach message. Crew completion now carries its own receipt and world turn. The UI and rule checks verify the new text.
- [Twenty impacts](siege-impact.luau) left zero temporary descendants after settling. [Wall profiling](siege-walls.luau) compared 100 clones with 100 separate mesh allocations. The single Studio sample records build time, frame intervals and client memory deltas. Other activity and garbage collection affect the deltas. This sample describes a single desktop run.
- Play used Studio mouse input and a desktop viewport. The [audio probe](siege-audio.luau) sampled March, Sky and Tension in the patrol and air sessions. Each player started once per session and playback positions agreed at every sampled time. During the air raid Tension rose from 0 to 0.23. This checks player state and file decoding. No physical speaker or headphone test was performed. The Figma importer check ran against a local mock. There was no public release or production player save access.

## E4 · Armies and treatment

The expansion guide on page 144 defines this milestone. Pages 67–73 cover recruitment and combat, pages 81–86 cover casualty handling, and pages 128 and 142 describe the ward deadline and the repair handoff. The five sessions below exercise E4 on the same build. The siege, mythical ally and campaign routes in the broader test plan on page 147 belong to later milestones.

[Session evidence](E4.json) · [Field rules](field-rules.luau) · [Test saves](field-fixtures.luau) · [Client observations](field-ui.luau) · [Server readback](field-readback.luau)

| Play session | Save | What happened | Revision |
| --- | --- | --- | --- |
| 1 | A | Built a base and outpost, refunded a Warrior, [booked a Rider](Screens/Booked.jpg) and [deployed](Screens/Arrival.jpg) with zero movement. | 1 → 8 |
| 2 | A | Rejoined with 146 gold and Rider #2. The [forecast](Screens/Forecast4.jpg) matched the [exchange](Screens/Strike.jpg). Each side took 5 damage. The next attack sent the Rider to hospital. | 8 → 13 |
| 3 | B | Started with a [shut ward](Screens/Shut.jpg), no wood and a full Palace. Salvaged two wood and [repaired](Screens/LastCall.jpg) for admission on [turn 14](Screens/Admitted.jpg). | 1 → 5 |
| 4 | C | Repeated the same emergency with [no repair](Screens/Deadline.jpg). The [service record](Screens/Expiry4.jpg) shows the loss on turn 14, two turns after the wound. | 1 → 4 |
| 5 | B | [Rejoined](Screens/Rejoined.jpg) after the repair, discharged to [reserve](Screens/Reserve4.jpg) on turn 16 and [redeployed](Screens/Deployed.jpg) Rider #2 with 4 XP. | 5 → 9 |

The corrected build waits for an occupied dock to clear before landing Dawn. The regression sends a Rider into the destination after departure, clears the landing, and checks that Dawn arrives with zero movement. The combat suite checks all six forecasts. For the sample force of 20 it reconciles 12 fit, 5 recovering and 3 lost, then verifies identity and capacity with 0, 3 or 8 replacements.

### Repeat in Studio

Use a connected Studio test place with DataStore access. Run the fixture script in the server context of a separate setup session. It writes three fresh keys in `Cloudmarch_E2_Checks`, with an Iris charter and late research already available. It rejects occupied keys. In Edit mode set the E2Server Trial attribute to the printed prefix followed by the letter in the table and TestSeed to 9. Start a fresh Play session for each row using the same test account. The steps array names the visible controls in order. An @ entry names a screenshot. Open Orders → Field army to start.

Compare the server readback at entry and exit. It disables the DataStore cache. Receipt revisions refer to the state before the order. The accepted state advances by one. Check the same records across sessions 1–2 and 3–5. Stop Play and clear test attributes before saving. Run `uv run --with zstandard --with pillow python Cloudwatch/QA/Ridge/verify.py` from the repository with FFmpeg and ffprobe installed.

### Scope

The source checks compare all 24 active scripts in the local file with the connected Studio place. The five runs use Studio mouse input and a desktop viewport. They do not measure physical phones or use production player saves. The client probe checks for clipped labels and active music layers. The audio decoder checks file integrity. The Figma importer test runs locally against a mock document. Older QA sections below contain their original build evidence.

## Mira on Islands 1 and 2

[Mira evidence](Mira.json) follows one campaign across five Studio Play sessions in the dedicated Cloudmarch_E2_Checks store. Each session ends with a cache-disabled read, including the final handoff to Island 3. Each subsequent start checks the saved revision and compares the visible target with the previous session. All test attributes were cleared before saving the release.

| Session | Verified handoff | Revision |
| --- | --- | --- |
| 1 | Beacon and Forestry lead to the turn-two woodcutter site | 3 |
| 2 | Worker, timber, gold cart and food lead to End turn | 8 |
| 3 | Palace defense, first victory and second beacon lead to the base | 21 |
| 4 | Military base and archer lead to End turn | 23 |
| 5 | Ranged strikes and the second victory lead to Island 3 free play | 36 |

The [client probe](mira-client.luau) reads the highlighted target, arrow visibility and guidance text. The interaction list records the 76 targets clicked in these sessions. The number of actions varies with the battle. The phase identifies the lesson type and can repeat, for example when an enemy comes within range again. [Early turn](Screens/MiraWrongTap.jpg) and [Orders](Mira.json) checks left the save revision unchanged. [Shield](Screens/MiraShield.jpg) and [archer training](Screens/MiraTraining.jpg) show later instructions.

Run [mira-campaigns](mira-campaigns.luau) in the Studio server to test the planner with 100 deterministic seeds. This exercise uses the ordinary order rules in memory. [mira-migration](mira-migration.luau) checks the old terrain signature and two invalid variants. Run `uv run --with zstandard --with pillow python Cloudwatch/QA/Ridge/verify.py` at the repository root to check the binary, interaction evidence and archived tests.

## E3 regional build

The [test record](E3-Region.json) contains five consecutive Studio playtests and one extra readback. The Studio fixture starts with a charter, enough materials and the technologies needed to exercise the systems in isolation. The fixture lives only in a dedicated Studio QA store. No live account is required to reproduce the server-side rule tests. Play in an API-enabled Studio test place for persistence checks.

| Session | Exercise | Observed result |
| --- | --- | --- |
| 21 | Send six, break bridge, end turn | 4 available, 6 waiting |
| 22 | Rejoin, repair, deposit and upgrade | 10 available, cart empty, same turn, 1 bank gold |
| 23 | Restore gate, move Dawn | 10 spent exactly once |
| 24 | Reach ruins and start powered mill | 3 gold from ruins, 3 wood from mill |
| 25 | Automate, interrupt second load, divert | Second cart scheduled for turn 8 |
| 26 | Reopen and inspect treasury, zoom both ways | Revision 22 and cart 2 persist |

Each of the five sessions ran field-tests, features, guidance, route, [regional rules](regions.luau) and [terrain checks](regional-seeds.luau). The last suite tests 500 seeds at both 64 and 128. Use [regional-readback](regional-readback.luau) on the Studio server with the matching trial attribute and [regional-visual](regional-visual.luau) on its client. Test attributes are cleared in the saved place. The visual probe checks the current currency spelling, model names, material counts and music transport. Audio samples establish playback at the checked moments. No physical mobile-device performance test was run.

Rebuild the model sheet with Blender in background mode using E2/Ridge/passage.py. Repack with E2/Ridge/pack.py and rebuild Interface/build.py with NumPy. Run node Cloudwatch/Interface/check.cjs for the local Figma import mock. Run verify.py for source parity against the saved place, art, audio, release assertions and prior regression records. The previous sessions below document their respective builds.

## E2 close and E3 opening

[E2](E2-Prospecting.json) covers sessions 1–5 on the E2 commit. Sessions 1 and 2 fund Forestry and cancel a Storehouse. Sessions 3–5 force high rolls in an isolated Studio trial. The first two miss, the third awards one Mythos. [E3](E3-Passage.json) covers sessions 6–14 on the same isolated key. Each start checks the saved revision and each exit reads DataStore with the cache disabled. No live player save was used.

6. Build Storehouse and charter Iris.
7. Harvest four timber at home, send six and close the bridge.
8. Rejoin and advance a turn. The shipment remains stranded.

After these sessions the route HUD was adjusted to hide battlefield zoom and retain focus on the chart. Sessions 9–14 used the final UI.

9. Reload at four, repair for two stone and see ten.
10. Reopen Stores and return. Cargo remains empty.
11. Send the single surplus wood in Iris.
12. Simulate another raid.
13. Book a port detour.
14. Verify the reservation survives restart and sample March and Sky playback before, during and after the map.

[Rule tests](route.luau) cover port arrival, retrying receipts, storage pressure and repair. Tests in studio.json and its device and long audio measurements are historical. The latest source checks and binary hash are selected by current.json.

# Cloudmarch • Field guide verification

[Play the place](../../Cloudwatch.rbxl) · [13 connected runs](studio.json) · [Binary audit](binary.json) · [Map sweep](sweep.json) · [Controls](../../README.md) · [Look development](../../LookDev/M2.md)

Saved to the connected Cloudmarch place as **version 46** and to the standalone Cloudwatch.rbxl. The place was saved in Studio. It was not published to players. The earlier [version 41 report](studio-v41.json) covers the previous field trades release.

## Connected Studio playtests

The runs used the same isolated test campaign in Cloudmarch_E2_Checks with seed 9. A separate server-side [readback](readback.luau) bypassed the cache after each run and validated the record. The next run's first client revision matched the last readback in all 12 transitions. No test used public player records. Trial attributes were removed before saving. The records below cover an iterative debugging pass. Runs 5–8 included the updated deployment text and the correction that removed a duplicate Storehouse option. Runs 9–13 used the final scripts, including the singular harvest receipt fix.

| Run | Loaded → saved | Observed in play |
|---|---|---|
| 1 | 0 → 2 | [Early end](Screens/MissTurn.jpg), [wrong move](Screens/MissBeacon.jpg) and [wrong study](Screens/MissResearch.jpg) stayed on target. Forestry pending. |
| 2 | 2 → 5 | Finished research. Rejected [wrong plot](Screens/MissBuild.jpg). Built and [hired](Screens/Hired.jpg). |
| 3 | 5 → 9 | Restored worker, cut timber, blocked [wrong claim](Screens/MissCart.jpg), collected [gold](Screens/InstantGold.jpg) and food. [Tasks](Screens/TaskBoard.jpg) led to the Palace and [storage requirement](Screens/NeedStore.jpg). |
| 4 | 9 → 13 | Reopened [queue](Screens/QueueOpen.jpg), checked [cancellation refund](Screens/Refund.jpg), finished the Storehouse, gathered wood and gold, started Mining. |
| 5 | 13 → 18 | Built a quarry via Tasks, hired, walked and collected stone immediately. |
| 6 | 18 → 21 | Claimed mine gold and built a military base. Checked [archer stats](Screens/Archer.jpg) and trained immediately. |
| 7 | 21 → 23 | Trained a second recruit. Confirmed [0 of 3 slots free](Screens/ArmyLimit.jpg). |
| 8 | 23 → 27 | Stone 5 → 8 and [wood 4 → 8](Screens/WoodNow.jpg) on turn 5. Claimed gold and placed an [outpost](Screens/Outpost.jpg). |
| 9 | 27 → 29 | [Two of five slots free](Screens/PostSlots.jpg) with a blocked physical exit. Shield and end turn. |
| 10 | 29 → 31 | Continued the defense. Shield consumed two wood and the pit reached 8. |
| 11 | 31 → 33 | Kept all 14 Palace HP. Pit reached 12 and wood fell to 2. |
| 12 | 33 → 35 | Defended through turn 8 and [won](Screens/Hold12.jpg) with one crown. |
| 13 | 35 → 36 | Loaded the victory, advanced to [Ember Steps](Screens/SecondIsland.jpg), retained the Storehouse and both studies. Local work crews reset. |

Every run included the 327-order [field suite](field-tests.luau), the [legacy suite](features.luau), avatar absence, world visuals, and server and client error checks. Runs 5–13 also exercised 30 additional [claim and blocker checks](guidance.luau), including replay protection, a legacy cart, reserved refunds, full roster, blocked exit, storage cap and insufficient currency. DataStore access was verified with Studio. A test campaign cannot establish availability for all live clients.

## Other checks

- [Panel checks](panels.luau) ran against the final local client. A Palace with 8/8 wood and 8 stone showed the shortage of 4 wood and offered the Storehouse. With the Storehouse already queued it showed the remaining crew time and suppressed the duplicate plan.
- [Layout checks](layout.luau) changed the UI layout reference size in a local Studio playtest. The blocked Palace, Tasks and Queue had zero visible clipped labels at 390 × 790, 720 × 390, 1024 × 760 and 1366 × 768. These are simulated dimensions. No physical phone or controller was tested.
- The [audio and frame probe](probe.luau) monitored the local Studio playhead for 105 seconds in two runs. The undisturbed pass sampled 6,301 frames at 60 FPS mean and 17.9 ms p95, with two loops and no recorded audio stalls, stops or missing scenes. The stress pass included deliberate removal of terrain and camera replacement and counted one missing frame. [Recovery](recover.luau) restored both with zero measured camera drift. All 71 local AudioPlayers reported ready in the stress pass. These checks measure playback state, not perceived sound quality.
- The terrain sweep used 1,000 distinct seeds, 4,000 defended runs, 20,000 plot checks and 100 duplicate scenarios. No fallback worlds or passive wins. Ten progression simulations finished 50 islands. The local Figma mock checked 12 frames and 182 editable labels. The Blender 5.3.1 background render saved [FirstLight.png](../../LookDev/FirstLight.png) from 44 scene objects and 104 materials.
- The saved file contained 63 script records. The binary audit found 44 matching source files directly, including every redesigned script. It also checked older baseline fingerprints, atlas geometry and all bundled Ogg files. Twenty final module fingerprints matched the local place, connected place and exported sources.

## Reproduce the automated checks

Run from the repository root with Node, the locked dependencies, Python, FFmpeg and ffprobe available.

```powershell
npm ci
node Cloudwatch/QA/Ridge/check.mjs
node Cloudwatch/QA/Ridge/progress.mjs
node Cloudwatch/QA/Redesign/input.mjs
node Cloudwatch/Interface/check.cjs
uv run --with zstandard --with pillow python Cloudwatch/QA/Ridge/verify.py
```

The Python check inspects the saved place, compares code and mesh data, decodes the audio files and checks the recorded play sessions. It does not launch Studio. The standalone file uses session storage. Connected Studio saves and public player saves have different scopes. Local Studio sound files still require Roblox asset IDs for public deployment.
