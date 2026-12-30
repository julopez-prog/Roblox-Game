# Tribes of Cloudmarch

AI master prompt and production specification • Edition 02

Begin on page 3. Use the numbered pages in Tribes-of-Cloudmarch.pdf for visual references. The full kit includes the Figures directory.

<a id="p1"></a>

## 01 · Tribes of Cloudmarch

*Edition 2*

A master AI prompt and production specification for a turn-based Roblox campaign. Four modern civilizations live beside mythical guardians. Each must earn the right to call one creature into battle.

<a id="p2"></a>

## 02 · Reading the field guide

*Reader’s guide*

Use page 3 as the starting instruction. Choose the first unfinished milestone on pages 95-96, attach the relevant chapters and finish with the review on page 100. The chapter titles below are links.

- [03 · Master instructions](#p3)
- [09 · Identity and pillars](#p9)
- [12 · Play loops and pacing](#p12)
- [16 · Controls and camera](#p16)
- [20 · World and discovery](#p20)
- [26 · Combat and forecasts](#p26)
- [32 · Economy and growth](#p32)
- [41 · Civilizations and AI](#p41)
- [50 · Story and feedback](#p50)
- [53 · Figma and interface](#p53)
- [61 · Blender and rendering](#p61)
- [71 · SFX and music](#p71)
- [81 · Roblox architecture](#p81)
- [86 · Sessions and online scope](#p86)
- [88 · Accessibility and testing](#p88)
- [95 · Production and handoff](#p95)

> **Page references**
> S refers to physical PDF pages in the supplied 99-page game analysis. U refers to the 16-page Universal Game Specification Prompt. Plain page numbers refer to this guide. See page 99 for source notes.

<a id="p3"></a>

## 03 · Master instruction

*U 3, 16 / S 11-13*

You are the lead Roblox systems engineer and technical artist for Tribes of Cloudmarch. Open Cloudwatch/Cloudwatch.rbxl in Roblox Studio. Choose Play and New Game. Work on the tribal campaign. Deliver one verified milestone per session. Begin with R0 unless a signed handoff proves a later starting point. Read page 4 before editing.

### What I should be able to do

I open Play and choose New Game. At Saffron I can distinguish a Warrior from a Rider at Map distance. I touch a unit, inspect the legal destinations and move without fighting the camera. Revealing the edge of the world teaches me how score works. A loss teaches me what I could change next time.

### How to build it

Keep Realm authoritative. Connect Blender, Figma, sound effects and music to the same visible events. Make every civilization recognizable in silhouette. Show its guardian in the landscape and in ceremonies. Let me earn its smaller field creature through research, city growth and a quest. Keep all three requirements mandatory.

### How to prove it

For every change, identify the trigger, prerequisites, price, state transition, possible cancellation, feedback and failure path. Verify the built place through the visible controls. Preserve all passing tests. Treat a file on disk, a design board and a successful Studio run as three different kinds of evidence.

> **Your first response**
> Report the place, route, source revision, active milestone, test baseline and first observable defect. Continue through its exit checks. If access fails, complete independent work and record exactly what remains unverified.

<a id="p4"></a>

## 04 · Project header and boundaries

*U 3-4 / S 11-17*

Use the following header in every work session. The name Tribes of Cloudmarch supersedes the earlier working title Roundmarch. Existing code and place filenames remain valid.

| Field | Value to carry forward |
| --- | --- |
| Product | Tribes of Cloudmarch. Turn-based, tile-based 4X strategy with a fixed capital per civilization. |
| Audience | Desktop and touch players. Family-friendly conflict and non-graphic defeats. Formal rating remains unassigned. |
| Perspective | Angled 3D board in a ViewportFrame. Switch between Map and Focus. No avatar traversal. |
| Session | One human as Sunward, three computer rivals. Thirty rounds or earlier elimination of all rival armies. Budget 20 minutes for a first playtest, with no countdown. |
| Baseline | Realm rules, seed 1429, 14 x 14 tiles, one permanent capital each. Resume lasts for this server session. |
| Extension | Add guardians, mythology and original audiovisual work in stages. Keep an explicit baseline mode for comparisons. |
| Out of scope | Changes to the naval game, paid advantages, live matchmaking, official ratings, permanent saves and a public release. |

### Decision order

Follow the latest user choices for the design. Use measured code behavior for the baseline and this guide for the proposed changes. Resolve any remaining conflict in a short decision record before changing a shared rule.

> **Stop a wrong-game build**
> Play > New Game must open Sunward at Saffron. A naval board in Edit view is an insufficient identifier. If ships and beacons appear during the test, return to the tribal entry point.

<a id="p5"></a>

## 05 · Locate the working sources

*Repository / Cloudmarch.md*

Use the repository below. This edition targets Cloudwatch/Cloudwatch.rbxl on the cloudmarch/cloudwatch-guide-v2 branch. Back up the place and check your local changes before editing.

[Project repository  /  julopez-prog](https://github.com/julopez-prog/Roblox-Game)

[Cloudwatch  /  Studio build and local media](https://github.com/julopez-prog/Roblox-Game/tree/cloudmarch/cloudwatch-guide-v2/Cloudwatch)

| Responsibility | Inspect first | Question to settle |
| --- | --- | --- |
| State and tests | Realm.luau, RealmTests.luau | Which values are computed, and which are fixtures? |
| Transport | CloudServer.luau | What does CloudOrders accept and return for this player? |
| Input and HUD | Cloudwatch/CloudClient.luau, CloudAudio.luau | Which overlay receives each click? What survives resume? |
| Renderer | Vista.luau, CloudKit.luau | Which object is a true mesh and which is the block substitute? |
| Art source | cloudkit.py, Cloudmarch.blend | Which file will regenerate the geometry? |
| Assembly | build.mjs, check.mjs | Which sources reach the place and which are only compiled? |

The client and mix in the Cloudwatch directory belong to this Studio binary. The older root build pipeline has its own output. Compare the live scripts before porting changes. Preserve the naval route and any unrelated edits.

> **Evidence**
> Save a scoped status report, the Realm source digest and the generated place digest. A different upstream needs reconciliation before any push. Never fold unrelated local commits into a campaign delivery.

<a id="p6"></a>

## 06 · What the references decide

*S 8-10, 76-94 / prior briefs*

Use the reference as a catalogue of engineering questions, formulas and failure cases. Design Cloudmarch’s own visual language, economy, campaigns, characters and score. Do not copy another game’s branded art, screens, sounds or specific world.

| Source idea | Cloudmarch decision | Proof |
| --- | --- | --- |
| Cloud exploration | Use a seeded 196-cell board and permanent discovery. | Pages 20-24 |
| Five technology branches | Retain the 15 implemented nodes. Isolate the two proposed myth purchases. | Pages 34-35 |
| Proportional combat | Run six supplied examples. Separate the synthetic wall from the actual capital. | Pages 26-28 |
| City progression | Use food, one growth tick per turn and a two-choice reward. | Pages 32, 36 |
| Special factions | Give four factions different homes, guardians, quests and counters. | Pages 43-49 |
| Score example | Reconcile Appendix D separately. Keep the in-game ledger tied to Realm. | Pages 37-38 |
| Multiplayer blueprint | Retain view filtering and server validation. Defer shared matches. | Pages 81-87 |

### Earlier requests

Carry forward the failed-tap regression, release evidence, Figma identity check, Blender export proof and five playthroughs. Retire the ship controls, sea-state model and naval cue names from this brief.

> **Change control**
> Label a fact BASELINE, a new rule PROPOSAL, a numerical goal TARGET or a future item DEFERRED. If measurements break an assumption, revise the assumption and record the reason.

<a id="p7"></a>

## 07 · One event, four disciplines

*S 10.5, 11.6, 12.2, E.4*

Drive the production pipeline with one case. A player moves from tile 47 to 48. The server accepts the order and reveals five cells. The visual and audio teams must be able to reproduce the result without advancing the game independently.

![One event, four disciplines, page 7](Figures/07-event.png)

Tap/47 to 48 → Realm/Validate → View/+5 cells → Present/One event

| Reader | Consumes | Produces |
| --- | --- | --- |
| Blender / Vista | Model ID, start, destination and visible surface | A grounded stride, settling gear and a clear tile rim. |
| Figma / HUD | Selected ID, new legal actions, score delta | A selected unit card and a single +25 discovery label. |
| SFX | Accepted move and visible landing | One contact layer and a soft cloud release. Aggregate all five tiles. |
| Music | Current public state and focus duration | Continue exploration. A short move never restarts the piece. |

### Replay rule

Use a match key, revision and event ordinal. On redraw, render current values silently. On a new accepted edge, play the associated cue once. A missing mesh, muted sound or delayed transition cannot cancel the movement.

> **Failure injection**
> Repeat the same snapshot three times, then deliver the next one with sound disabled. Expect one move, one score change, no new order and no backlogged sound when audio returns.

<a id="p8"></a>

## 08 · Define a session that can finish

*S 1.1, E.10 / U 3*

Load the compact handoff, the pages for one milestone and the named source files. Keep enough working context for a diff, failures and another test run. A page number is a pointer to a decision, never proof that the decision is implemented.

### Reusable continuation prompt

Continue Tribes of Cloudmarch at the earliest unverified exit check. State the current digest and the last passing fixture. Reproduce the first open failure on that build. Make the smallest coherent change that carries the result from its source to the player. Exercise its rejection path. Update the evidence and leave the next session a reproducible starting point.

| Evidence class | Record | Never infer |
| --- | --- | --- |
| Source | Rule inputs, output, command and revision | That a local result appeared in Studio. |
| Design | Editable node, variant and viewport | That a screenshot responds to touch. |
| Integration | Place digest, Play route and capture | That a second device has the same budget. |
| Release | Five runs and a scoped remote commit if authorized | That a local commit has reached the remote. |

### Dependencies and risks

Resolve competing changes to the place before rebuilding. Confirm the design account before writing. Preserve local art and sound alternatives if any service is unavailable.

> **Handoff limit**
> Aim for 250 words plus links. Give the exact next command or interaction, its expected outcome, the first known blocker and the owner of any unresolved decision.

<a id="p9"></a>

## 09 · The world above the clouds

*U 4 / S 14-17*

You lead a modern settlement on a high plateau where clouds hide the roads to three rival capitals. You send scouts, fund research and choose when to defend the frontier as the other armies close in. Every civilization can earn one mythical ally by connecting a local landmark, a mature capital and an investment in knowledge.

![The world above the clouds, page 9](Figures/09-concept.png)

### Design direction

Use engineering to make the fantasy persuasive. The Phoenix needs a load-bearing perch. The water district needs an inlet. Every shape should still tell the player what can move, what belongs to a city and what remains hidden.

> **Review view**
> The four studies establish materials and identity. Figures are enlarged for explanation. Match their forms at gameplay scale and compare the real board against the concept before multiplying assets.

<a id="p10"></a>

## 10 · Four design commitments

*U 4 / S 2.2-2.6*

Judge proposals by the decision they improve. If a player cannot say what to do next, more ornament will not fix the scene.

| Commitment | Build this | Reject this |
| --- | --- | --- |
| Readable strategy | Give every valid move a distinct marker with a large interaction area. | Foliage that covers a button or accepts an order. |
| Working fantasy | Show springs under a bike, channels beneath a turbine and braces under a greenhouse. | A floating motor or a cable attached to empty air. |
| Local identity | Carry a roof profile into shields, vehicles and the guardian’s posture. | Four identical soldiers wearing different paint. |
| Earned power | Display separate progress for research, growth and the expedition. | A creature awarded by random chance or payment. |

### Player motivations

The explorer needs a visible discovery frontier. The planner needs next-turn income and an accurate preview. The collector needs a reason to inspect another culture without being forced into a grind. The returning player needs to recognize a changed decision immediately.

### How to judge hybrid realism

At Map distance, ask which class can reach an enemy. In Focus, ask how that class stands, moves and carries equipment. In a silent, grayscale capture, ask which civilization it belongs to. Record the first wrong answer before explaining anything.

> **Review decision**
> Remove a proposed effect and repeat the same task. Keep the effect when it helps identify a change or improves the world without harming target acquisition or frame time.

<a id="p11"></a>

## 11 · What counts as a playable scene

*S 2.5, 10.4 / frame brief*

Preserve these controls during the art pass. In this Studio run, the orange Warrior moved east, the score rose from 545 to 570 and the unit remained selected. Check its HP and available targets before ending the turn.

![What counts as a playable scene, page 11](Figures/11-played.png)

### First-minute inspection

Recover the two Warrior nameplates, Saffron’s city plate, the five-part resource strip and the four lower actions. Inspect the two starting units independently. Select, pan, return, move and end a turn with the same hand. Verify that rotating the screen never turns a pan into a purchase.

### Dependencies and risks

The city and occupant can share a tile. Dense scenery can hide the boundary between adjacent targets. A touch interface can appear functional in a desktop capture while missing taps on a phone. Give each failure its own reproduction.

> **Required comparison**
> Capture the same seed, camera and selected tile before and after the change. Annotate the selected unit, the next legal action and the nearest competing button.

<a id="p12"></a>

## 12 · Three short decision loops

*U 5 / S 18-22*

Give a player a question that can be answered in roughly 2-15 seconds. The goal is a readable decision. A player may take as long as needed.

### Explore

Clouds surround Saffron. Select Warrior 47, inspect the reachable markers and move to 48. The board reveals five cells, the score rises by 25 and the unit stays selected for a possible attack. If the destination becomes invalid, show the latest legal set.

### Invest

A mountain blocks the path. Open Tech Tree and inspect Climbing. Buying it costs five stars in a one-city opening, leaving two. Return to the unit and refresh movement without waiting for a turn change. Research cannot refresh an already spent move.

### Fight

A rival enters a visible tile. Inspect a forecast, compare a direct strike against waiting under cover, then commit or cancel. Commit applies one exchange and marks the unit spent. Cancel restores the selection and costs nothing.

![Three short decision loops, page 12](Figures/12-loops.png)

Observe/Public state → Choose/Compare cost → Commit/One intent → Learn/Changed options

> **Acceptance**
> For each loop, capture the before state, one action, the server response and the next available choice. Repeat with the action unavailable. The reason must describe the missing condition.

<a id="p13"></a>

## 13 · From one order to thirty rounds

*S 3.3-3.7 / U 5*

Use a 20-minute observation window to locate dead time. These are trial pacing targets. The game has a round limit and no time penalty for thinking.

![From one order to thirty rounds, page 13](Figures/13-pacing.png)

Opening 3 min • Investment 5 min • Pressure 6 min • Recovery 2 min • Resolution 4 min

| Stage | Player question | Design intervention |
| --- | --- | --- |
| Opening / 15% | Where can I move? | Offer the Warrior and explain the blue marker. Keep advanced options available. |
| Investment / 25% | What is worth five stars? | Compare the immediate use of Climbing and the delayed value of Lore. |
| Pressure / 30% | Can I leave the capital? | Show visible enemy reach, contact status and an honest attack forecast. |
| Recovery / 10% | What can I still afford? | Keep recruitment and city capacity accessible after losses. |
| Resolution / 20% | Which action changes rank? | Expose the largest score contributions and rounds remaining. |

### Return loop

Preserve only session best and the suspended match under current rules. A new game resets the army and treasury. Let a player retry with a different early technology and compare the turn they first reached a landmark.

> **Timing check**
> Record time spent waiting on the rival turn separately from time spent reading. A slow decision may be useful. A repeated delay after every order deserves a profiler trace.

<a id="p14"></a>

## 14 · Teach through the first orders

*S 10.6 / supplied frame notes*

Build a skippable guided opening in a separate tutorial state. Each hint waits for a verified event. The guide may suggest a choice but must not issue it for the player.

| Step | Prompt shown | Advance when |
| --- | --- | --- |
| 1 / Locate | Find the two Warriors beside Saffron. | The player selects the eastern Warrior. Offer a hint after a wrong selection. |
| 2 / Inspect | Blue dots show where this unit can move. | The player inspects a legal target. Recompute on resize. |
| 3 / Discover | Move east to reveal the plateau. | Move 47 to 48 succeeds. Explain +25 and five new cells. |
| 4 / Plan | Open Climbing to inspect its cost. | The detail panel shows five stars. Purchase is optional. |
| 5 / Wait | End your turn to collect income. | A newer revision arrives. Show the new balance and population. |
| 6 / Grow | Finish another round and choose a reward. | One reward succeeds. Return focus to the level-two city. |

### Branching safely

If the player spends elsewhere, explain affordability and continue. If they skip, remove all constraints. The introductory discovery route uses different turns from the shortest Phoenix quest. Start a fresh fixture to demonstrate that quest.

> **Observe without coaching**
> Ask the player to explain the score change and find the next Warrior. Log hint use, steps skipped, first failed input and time to the first accepted move.

<a id="p15"></a>

## 15 · Turn resolution and replay

*S 4.4, A.3 / Realm.finish*

Treat End as one authoritative action. Group the response even when it contains several rivals, growth and multiple visible events.

| Order | Server responsibility | Presentation |
| --- | --- | --- |
| 1 | Reject stale revisions, terminal games and a pending reward. | Keep the latest valid panel. |
| 2 | Check whether any opposing army survives before recruitment. | If none survives, stop early. Record the cause. |
| 3 | Resolve rivals 2, 3 and 4 in order. Check contacts. | Show the waiting state. Present only visible events. |
| 4 | Reset action flags. Credit income, consume food and apply population. | Aggregate changes by owner. Keep the resource strip stable. |
| 5 | At round 30, end and clear a pending reward. Otherwise advance one turn. | Results take priority over rewards. A reward takes priority over normal orders. |
| 6 | Complete contact processing and commit a single revision. | Reconcile view, clear busy state and restore input. |

### Dependencies and risks

A zero-unit human team can train again. Early rival elimination and the final score ranking are separate facts. The existing results list sorts by points even after an early finish. Add a clear cause label and preserve the numeric ledger.

> **Terminal cases**
> Exercise early elimination, no human troops and turn 30 growth. Ensure replay creates a clean match, returns two Warriors and never repays a contact from the previous board.

<a id="p16"></a>

## 16 · Bind every player action

*S 4.1 / U 6*

Treat mouse and touch as primary inputs. Keep the keyboard column as a proposed accessible alternative. Every shortcut must call the same command as its visible button and respect focus, typing and modal state.

| Action | Mouse and touch | Keyboard target |
| --- | --- | --- |
| Inspect | Click or tap a unit, nameplate or tile. | Arrow keys move focus. Enter selects. |
| Move | Choose a blue destination or its tile. | Enter on a reachable cell. |
| Attack | Choose a hostile badge, inspect the preview, confirm. | Enter opens the forecast. Confirm separately. |
| Pan | Drag open ground in Focus. Offer edge buttons. | W, A, S and D, with remapping. |
| Zoom | Tap Map or Focus. | M restores the last selection. |
| Study / build | Tap Tech Tree or an eligible owned tile. | T or contextual action list. |
| Train / summon | Select the city, choose the action and read its cost. | Tab through enabled actions and reasons. |
| Review / leave | Open Game Stats or Menu. Back closes the top layer. | G opens stats. Escape backs out where available. |
| Commit | Use Next Turn once. A pending reward blocks it. | Focus Next Turn and confirm. Ignore key repeat. |

> **Input parity**
> Run the first three turns with touch alone, then with keyboard alone after bindings exist. Label missing bindings as unfinished. A raw remote invocation cannot validate an input method.

<a id="p17"></a>

## 17 · Repair missed taps at the source

*CloudClient / prior user feedback*

A visible model proves only that rendering worked. Make the logical tile, projected badge and accessible action list lead to the same selection. A decorative cloud should never win a hit test.

### Resolve in this order

1. If a modal owns input, restrict actions to its controls. If an order is pending, allow local feedback but suppress duplicate commits. During Home, disable board gestures.

2. Prefer a real button under the pointer. Give the unit and city distinct targets when both occupy one tile. Suppress the underlying tile release if the button already consumed it.

3. Otherwise convert the release into root-local coordinates and project to the board. Begin a drag only from noninteractive space. Track the initiating pointer and cancel on loss of focus or orientation change.

### Regression probes

| Travel | Expected result for a single pointer |
| --- | --- |
| 0 or 7 px | Current threshold permits a tap if no earlier pan occurred. |
| 8 px | No tap. A sampled move beyond 7 px enters the pan path. |
| 12 px, then back | Remain a pan. The return to origin cannot rearm the click. |
| Second finger | Do not replace the first pointer or release its pending order. |

> **Collect evidence**
> Log pointer ownership, root offset, projected tile, button ID and accepted revision. Try the head, base, badge and empty edge of a Warrior at both zooms. Report the exact missed region.

<a id="p18"></a>

## 18 · Calibrate the angled camera

*S 4.5 / CloudClient.pos, hit*

Keep the board on the logical Y = 0 plane. Use cell centers to test the inverse projection before adding height, particles or a new camera path.

![Calibrate the angled camera, page 18](Figures/18-camera.png)

### Forward and inverse

For a one-based cell (x, y), place the center at X = 4(x - 7.5), Z = 4(y - 7.5). Saffron at (4, 4) becomes (-14, 0, -14). Use vertical field of view 30 degrees. The focal length in pixels is H / (2 tan 15 degrees).

Transform a screen ray into world space, solve t = -cameraY / rayY and reject a near-horizontal or backward hit. Recover column and row as floor(X / 4) + 8 and floor(Z / 4) + 8. Reject either coordinate outside 1 through 14.

### Screen fit

The current overview uses distance 175 times max(1, H/W). Focus starts at 54, compact landscape at 42 and portrait at 35H/W. Keep the selected cell inside the usable area after safe insets and panels.

> **Round-trip test**
> Project all 196 centers in overview. For on-screen centers, recover the same tile. Repeat selected edge cells in Focus. A raised roof must not offset the ground-plane hit.

<a id="p19"></a>

## 19 · Readiness is a state machine

*S 4.3-4.6 / Realm.moves*

Treat movement and attack as separate rights. Never infer those rights from the color, pose or timing of an animation.

| State | Flags or condition | Permitted exit |
| --- | --- | --- |
| Ready | moved false, fired false | Move once or attack directly. Inspect and cancel freely. |
| Relocated | moved true, fired false | Attack a legal target. Do not offer a second move. |
| Spent | moved true, fired true | Inspect until a turn refresh. New recruits enter here. |
| Defeated | HP zero | Remove from live occupancy, score and capacity. Retain the ID for the log. |
| Blocked | Reward or game over | Honor the forced decision or results even with a ready unit. |

### Timing targets

A local selection should acknowledge within 100 ms under normal load. Start the travel animation on acceptance. Aim for 180-280 ms per short move and cap cosmetic path time at 450 ms. Reconcile a newer snapshot immediately. Under reduced motion, replace travel with a crisp selection change.

### Dependencies and risks

An animated model may still cross a tile after the server has moved it. A revived card may refer to a dead ID. A resize may invalidate the pointer path. Handle all three before unlocking repeated input.

> **Trace**
> Select, cancel, move, attempt a second move, attack and inspect. Expect two accepted orders when a valid enemy is present. Repeat after rapid zoom changes.

<a id="p20"></a>

## 20 · The seed as a map contract

*S 5.1-5.3 / Realm.new*

Use this full terrain diagram for internal QA. It was generated from the local rules. Never send the hidden board to a player to make the clouds easier to draw.

![The seed as a map contract, page 20](Figures/20-map.png)

W water, M mountain, D desert, F forest, . field. Row-major order.

```
WFW.WMF..MWW.M
DDWMD...F.MWMD
DMWM...MWWM.DW
..F..FF.DF..D.
FF..D..W...D.M
F.DFWDDW.W.WWF
WWWMD.WF.FFFF.
DW.M...F.WDDWD
...WW..WFFFW.M
..WM.FM.DWM.FD
.DF..DDD.F...D
FM..D.FM...DD.
MDD..DF..F.WWF
W.WFDD..D.FFDD
```

### How to read the fixture

Rows grow southward. Tile 1 is upper left. Orange Saffron is 46, violet Iris 151, blue Lagoon 144 and crimson Briar 53. The outline marks the opening discovery area. Terrain and discovery are separate data.

> **Orientation test**
> Translate the four capitals to coordinates and back. Match the two opening Warriors to 47 and 60. On the player view check that the other three cities have no identifiable model, banner or sound.

<a id="p21"></a>

## 21 · Generate the plateau in order

*S 5.3 / Realm.new*

Keep a stable procedural sequence. An extra random draw for a flower in the rules generator can change every subsequent tile. Use an independent visual seed for surface variation.

| Pass | Baseline operation |
| --- | --- |
| 1 / Index | Enumerate 1 to 196 in row order. Compute i = (y - 1) x 14 + x. Build up to eight touching neighbors per cell. |
| 2 / Advance | Start v at 1429. For each cell update v = (v x 16807) mod 2147483647. Set t = v mod 100. |
| 3 / Classify | 0-13 Water, 14-24 Mountain, 25-43 Forest, 44-66 Desert, 67-99 Field. Assign Yak when v mod 13 is zero, otherwise Fruit when v mod 9 is zero. |
| 4 / Shape homes | Apply each 3 x 3 owned patch, forced terrain and fruit. Place the additional Yak on a field two columns inward and one row south. |
| 5 / Open play | Reveal radius three at home. Create Warriors east and south with radius two. Their overlapping vision leaves 49 visible cells. |

### Distinguish weight from count

The thresholds describe a draw before forced patches. They are not quotas. Save the post-overwrite terrain string and compare it byte for byte in a fixed-seed regression.

> **Determinism**
> Regenerate the board twice with cosmetic variation on and off. Compare land, ownership, props, initial troop IDs, discovery and score. A visual seed cannot consume a gameplay draw.

<a id="p22"></a>

## 22 · Terrain must explain its cost

*S 5.4, 5.7 / Realm.moves*

Search reachable cells breadth first. Each legal step costs one movement, including a diagonal. Do not traverse occupied cells or revisit the source. The range is the unit’s movement plus one if Navigation is owned.

| Land | Traversal and defense | Visible cue |
| --- | --- | --- |
| Field | Pass through. Ordinary cover unless it is the defender’s home. | Open lanes, short grass and a low rim. |
| Desert | Pass through. No extra movement charge. | Wind ridges and pale aggregate. Leave the quest patch readable. |
| Forest | Enter and stop expansion. Defense force uses 1.5x. | Clustered canopy with an opening for the unit. |
| Mountain | Requires Climbing. Stop expansion. Defense force uses 1.5x with the Climbing stat bonus. | Faceted ridge with a visible resting ledge. |
| Water | Requires Fishing. Water can be traversed with remaining movement. | A low bank and a single moving reflection. No implied naval upgrade. |

### Path exception

Radius alone cannot prove reachability. A Rider two cells from a target cannot pass straight through forest. Test alternate diagonals before declaring the target blocked. Use the filtered view to preview only reachable visible destinations.

> **Counterexample**
> Surround the eastern side of a Rider with three forest entry cells. The tile two east should be absent. Change the middle forest to Field and expect the destination to appear.

<a id="p23"></a>

## 23 · Make each home a landmark

*S 5.3-5.6 / tribal design brief*

The local generator deliberately gives every civilization the same small arrangement of resources. Change the construction and ecology that explain the arrangement. Keep the route legible after a building is added.

![Make each home a landmark, page 23](Figures/23-home.png)

### Landmark identity

Replace a region’s visual dressing only when the server view permits it. Leave the west forest, the southwest fruit grove and the southeast desert recognizable. Store the underlying tile ID for quests. A sawmill above a grove can change the model without erasing the landmark.

### Occupation

A unit can stand above the city or on an improved tile. Reserve a flat, visible base and a separate plate. A fruit marker and a Farm require different silhouettes. A Yak beyond the home patch gives scale and has no harvesting action in the baseline.

> **Inspect all four**
> At each home, verify the same nine offsets, the inward Yak placement and both starting units. Compare Map and Focus views with and without a structure over the grove.

<a id="p24"></a>

## 24 · Discovery and first contact

*S 5.5, 8.3 / Realm.view*

Discovery persists after the scout leaves. A revealed cell is part of the current public view. Hidden cells arrive as empty tables. Do not replace this with a transient sight cone or a client-side cover over a complete board.

![Discovery and first contact, page 24](Figures/24-reveal.png)

### Worked move

The opening square spans columns 1-7 and rows 1-7. Warrior 47 moves from (5, 4) to (6, 4). Its radius-two square adds column 8 in rows 2-6. Five new cells add 25 points. The new count is 54, score 570 and treasury seven.

### Contact is a different event

Seeing another home or living soldier for the first time sets that rival’s met flag. Pay 15 stars once and add 15 score through that flag. Repeated meetings award nothing. Do not assume both sides made contact simultaneously.

> **Visibility audit**
> Before contact, inspect the network view, models, tooltip text, quest hints and soundtrack. Unknown teams retain the baseline public score. Distinctive hidden identities or progress must stay private.

<a id="p25"></a>

## 25 · Keep the frontier coherent

*S 5.6-5.8 / Vista, CloudClient*

Make each transition between surfaces meaningful. Read only revealed neighbors when deciding whether an edge becomes a riverbank, cliff, path or neutral cloud seam.

| Boundary | Model treatment | Fallback |
| --- | --- | --- |
| Water / Field | Cut a narrow bank into the visible edge. Place reeds above the wet line. | Two flat color bands and a low grass tuft. |
| Forest / Field | Thin trees toward the clearing. Keep a gap at the target center. | Two tree masses with a clear base. |
| Peak / Valley | Use a ledge and talus at the foot. Face steep planes away from controls. | One peak profile plus a lower shelf. |
| Unknown / Known | Terminate special edges under a neutral cloud rim. Rebuild both sides after discovery. | Plain seam with identical hidden outline. |
| Built / Natural | Place the structure first and remove intersecting scatter. | Treat a structure badge as higher priority. |

### Dependencies and risks

The old terrain cache keys on land and building. Add a visible-neighbor mask, faction style where permitted and city stage. Invalidate the changed tile and its neighbors. Never read a private terrain type to choose a seam.

> **Leak test**
> Make two server fixtures with identical visible cells and different hidden coastlines. Their visible mesh keys, screen capture, audio state and movement previews should agree.

<a id="p26"></a>

## 26 · Resolve one deterministic exchange

*S 6.1 / Realm.damage*

Calculate both forces from the HP at the start of combat. Use the same function for the forecast, server and computer evaluation. Cover affects defense force. The separate mountain bonus changes the defense statistic itself.

![Resolve one deterministic exchange, page 26](Figures/26-combat.png)

Snapshot/Pre-hit HP → Weight/A and D → Round/Once per side → Gate/Survival, reach → Apply/Final HP

### Arithmetic contract

Let a be Attack, d be Defense after any stat bonus, and c the single applicable cover multiplier. A = a x HPatt / MaxAtt. D = d x HPdef / MaxDef x c. Use living units with positive maxima. For these profiles A + D is positive.

Hit = round(4.5 x a x A / (A + D)). Potential return = round(4.5 x d x D / (A + D)). Round a positive half upward. If Hit reaches the defender’s current HP or the attacker is beyond return range, set return to zero.

### Commit

Subtract simultaneously, clamp HP at zero, spend both action rights and resolve any melee advance. A legal hit can be zero. Keep an invalid target distinct from the number zero.

> **Regression**
> For full Warriors on open ground A and D are both 2. Each raw result is 4.5 and becomes 5. If the defender returns less, check for damage applied before computing both forces.

<a id="p27"></a>

## 27 · Six combat proofs

*S 6.2, physical pages 33-34*

Feed the examples directly to Realm.damage. Rows 3 and 6 use an explicit 4x test input. They are arithmetic fixtures. The current Cloudmarch capital uses 3x when its owner defends it.

| Case and start | A / D | Hit / return | Final HP A / D |
| --- | --- | --- | --- |
| 01  Warriors, 10 vs 10 | 2 / 2 | 5 / 5 | 5 / 5 |
| 02  Same, 1.5x forest | 2 / 3 | 4 / 5 | 5 / 6 |
| 03  Same, 4x wall | 2 / 8 | 2 / 7 | 3 / 8 |
| 04  Warrior 5 vs 10 | 1 / 2 | 3 / 6 | 0 / 7 |
| 05  Swordsman 15 vs Defender 15, 1.5x | 3 / 4.5 | 5 / 8 | 7 / 10 |
| 06  Warrior 1 vs 10, 4x | 0.2 / 8 | 0 / 9 | 0 / 10 |

### How to use the evidence

All six hit and return pairs matched the local module in a separate read-only run. Run them again against the server module in the intended place. Assert remaining HP, defeat, score and position separately through the order path. An isolated function call cannot prove those consequences.

### Case 06

0.2 divided by 8.2, multiplied by 9, gives about 0.22. Do not impose a minimum of one. Show the expected fatal return even though the defender loses no HP.

> **False positive**
> A 3x city can produce the same rounded pair as the 4x wall. Use the discriminating case on page 28 to catch the wrong multiplier.

<a id="p28"></a>

## 28 · Catch a wrong cover rule

*S 6.3-6.4 / Realm.target*

Compare a wounded attacker with a full-health control. This exchange alone can conceal a rounding error. Put a Warrior at 5 HP beside a healthy defending Warrior. Keep distance one, no truce and no spent actions.

| Position | Defense force | Raw hit / return | Rounded |
| --- | --- | --- | --- |
| Open, 1x | 2 | 3.000 / 6.000 | 3 / 6 |
| Forest, 1.5x | 3 | 2.250 / 6.750 | 2 / 7 |
| Owned city, 3x | 6 | 1.286 / 7.714 | 1 / 8 |
| Synthetic wall, 4x | 8 | 1.000 / 8.000 | 1 / 8 |

### Use a stronger discriminator

Change the attacker to a full Swordsman with Attack 3. Against Defense 2 the city gives A = 3, D = 6 and raw values 4.5 and 6. The synthetic wall gives A = 3, D = 8 and raw values about 3.68 and 6.55. Expect 5 / 6 versus 4 / 7.

### Mountain rule

A full Warrior defending on a mountain with Climbing has adjusted Defense 3 and D = 4.5. Against an ordinary full Warrior expect 3 / 9. Never combine the city and terrain multipliers. A defender occupying someone else’s city gets no owner bonus.

> **Server comparison**
> Resolve the city through Realm.target and the synthetic wall through Realm.damage. Change ownership alone and recheck. A screenshot of the label x3 does not establish the underlying formula.

<a id="p29"></a>

## 29 · The seven ordinary classes

*S 6.5 / Realm.Units*

Preserve these data rows for all civilizations. M means movement per turn. R means maximum attack range in touching-cell steps. The final value is the star cost used by living-unit score.

| Class | HP | Atk | Def | M | R | Cost | Unlock |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Warrior | 10 | 2 | 2 | 1 | 1 | 2 | Start |
| Defender | 15 | 1 | 3 | 1 | 1 | 3 | Strategy |
| Archer | 10 | 2 | 1 | 1 | 2 | 3 | Archery |
| Rider | 10 | 2 | 1 | 2 | 1 | 3 | Riding |
| Swordsman | 15 | 3 | 3 | 1 | 1 | 5 | Smithery |
| Knight | 10 | 3 | 1 | 3 | 1 | 8 | Chivalry |
| Guard | 20 | 4 | 4 | 1 | 1 | 10 | Reward only |

### Read the role before the color

A Warrior has a light upright stance. A Defender braces. An Archer has a visible bow curve. A Rider leans into a light chassis or saddle. A Swordsman shows a blade. A Knight needs a heavy mount. A Guard stands taller than a Defender and carries a ceremonial crest.

### Economy edge

A Guard costs no stars when taken as a reward but adds 50 points while alive. Ordinary Train must reject it regardless of available stars. Test capacity again when the Guard falls.

> **Roster check**
> Generate each card from the same definition as the battle preview. Compare base movement with the live value after Navigation. A number changed by research must be labeled.

<a id="p30"></a>

## 30 · An attack the player can predict

*S 6.9 / proposed interaction*

The current selection path can attack immediately. Introduce a forecast before commitment. Keep quick inspection available even on a phone. Tie the forecast to a revision, attacker ID, target ID and their current tiles.

| Stage | Timing target | Visible and audible response |
| --- | --- | --- |
| Inspect | Local, under 100 ms | Show predicted HP, cover source, return range and lethal outcome. Quiet focus sound. |
| Cancel | Before confirm | Restore legal markers without advancing revision. No combat audio. |
| Confirm | One order | Disable duplicate input. If the view changed, discard the old preview and request another. |
| Strike | 0-130 ms after accept | Lean toward the target. Hit contact produces a single impact and number. |
| Return | 130-260 ms | If a return occurred, show the opposite direction and a lighter second impact. |
| Resolve | By 450 ms | Show final HP and position. A defeat removes the live badge and living-unit score. |

### Reach

Use max(abs(dx), abs(dy)). A range-two Archer can hit a Warrior two cells away without retaliation. An adjacent lethal blow never receives a return. There is no separate line-of-sight blocker in the current formula.

> **Parity**
> Compare exact forecast against server outcomes on open land, forest, city and a mountain. Test zero, lethal, distant and truce cases with full motion and motion off.

<a id="p31"></a>

## 31 · Combat exceptions and guardrails

*S 6.6-6.10 / Realm.attack*

Keep special effects confined to their declared profiles. A flaming wing does not confer burn. An underwater guardian does not unlock a water tile. Preserve the ordinary target rules for mythical units.

| Condition | Current behavior | Action for the AI |
| --- | --- | --- |
| Illegal target | Friendly, dead, spent attacker, active peace or out of range. | Remove forecast commit and reject the order server-side. |
| Lethal melee | A range-one killer takes the defeated unit’s cell and reveals radius two. | Check position, ownership and fog independently. Moving in does not transfer the city. |
| Lethal ranged | The attacker stays in place. | Retain selection only if the unit remains alive. |
| Bad landing | Current melee advance has no separate terrain check. | Document the baseline result. Flag an incompatible landing for a rules decision. |
| Extra abilities | No general poison, recovery, splash, promotion or escape action in Realm. | Reserve them for a future rules version. Do not display controls. |

### Dependencies and risks

A wrong cover factor can hide behind rounding. A predicted casualty can erase a valid target too early. A forced advance may expose a new contact. Reconcile all three against a single authoritative response.

> **Negative suite**
> Try stale, repeated, allied, invalid and truce-bound attacks. Compare HP, unit positions, currency, score and revision before and after. No combat cue should fire on refusal.

<a id="p32"></a>

## 32 · Follow the resources

*S 7.1-7.3 / Realm.income*

Stars fund choices. Food supports population. Score describes the current position. Keep these three numbers visually distinct and never add income twice just because both a floating label and the top strip update.

| Resource | Sources | Uses and display |
| --- | --- | --- |
| Stars | Start 7. Capital level + 1 per round, recurring bonuses, improvements, first contacts and choices. | Spend on study, recruitment, buildings and the proposed summon. Show balance and rate. |
| Food | Start 3. Capital +1, relevant lands with technology, Farms and rewards. | If positive after income, consume one for one population. Show stock and gross production. |
| Population | One tick at most per city per round with food. | At level + 1, reset to zero and raise the level. It is progress, not money. |
| Capacity | Level + 1 live home units. | Each living unit occupies a slot. Defeat frees it. Show count and limit together. |
| Score | Discovery, land, cities, progress, units, contacts and technologies. | Recompute after each committed action. No purchases use score. |

### Opening ledger

On an idle first turn stars rise from 7 to 9. Food rises from 3 to 4 and one is consumed, so the display returns to 3. Population moves to 1/2. Score becomes 550. A gross +1 label is compatible with unchanged food.

> **Balance risk**
> Extra food currently builds a reserve without accelerating growth above one tick. Measure how often food choices change outcomes. Propose any new sink under a separate version.

<a id="p33"></a>

## 33 · Build where the land permits

*S 7.6 / Realm.canBuild*

Require the acting tribe’s land, no city, no existing improvement, matching terrain, technology and sufficient funds. In the current code the player builder checks owner 1. Generalize the owner parameter before reusing it for AI.

| Build | Terrain and research | Cost | Gross yield each round |
| --- | --- | --- | --- |
| Farm | Field, Organization | 5 | One additional food. |
| Lumber Hut | Forest, Hunting | 3 | One star. Hunting still supplies forest food. |
| Mine | Mountain, Mining | 5 | One star. |
| Sawmill | Field beside a forest, Mathematics | 5 | One star. Count diagonals for eligibility. |
| Windmill | Field, Construction | 5 | One star per neighboring Farm. |

### Worked district

In a controlled Saffron fixture grant all ordinary technologies. Place a Mine at 32, Sawmill at 59, Farm at 47 and Windmill at 33. Opening capital gives two stars. The mine, sawmill, owned water with Sailing and one adjacent farm contribute one each. Gross income is six stars.

### Important distinction

The current adjacency loop tests for a Farm without checking its owner. Keep a diagnostic for this before allowing borders to meet. A windmill with no adjacent farm can be legal and yield zero. State that outcome before payment.

> **Failure cases**
> Buy twice on one cell, omit the forest, spend the last required star, and attempt a build on a rival field. Verify exact debit and absence of a second structure.

<a id="p34"></a>

## 34 · Research, in five branches

*S 7.4, Appendix C / Realm.Techs*

Keep the five existing arms and their stable IDs. At one capital the tiers cost five, six and seven stars. Show a lock reason and a plain effect before the player commits.

![Research, in five branches, page 34](Figures/34-tech.png)

### Economy and reach

Hunting adds food per owned forest and unlocks Lumber Huts. Archery trains Archers. Mathematics permits Sawmills. Riding trains Riders, Strategy enables Defenders and a truce, and Chivalry trains Knights.

Organization enables Farms, Farming adds food per owned Field and Construction enables Windmills. Fishing enables Water entry and food. Sailing adds stars on owned water. Navigation adds one movement to every unit.

Climbing grants mountain access and its defense bonus. Mining enables Mines. Smithery trains Swordsmen. Reserve a separate Mythology tab for Lore and Bond to avoid shifting any existing ID.

> **Graph test**
> Fund a test team with 500 stars. Buy all 15 in order for 90 stars, leaving 410. Reject an already owned node and a tier-three purchase before its parent.

<a id="p35"></a>

## 35 · Price and verify a discovery

*S 7.4 / Realm.cost, needs*

For ordinary technology ID i, tier = 1 + ((i - 1) mod 3). Price = 4 + tier x owned cities. First-tier nodes are independent. Each later tier requires the previous ID on the same branch.

| City count | Tier 1 | Tier 2 | Tier 3 | Reason for fixture |
| --- | --- | --- | --- | --- |
| 1 | 5 | 6 | 7 | Every normal capital in this build. |
| 2 | 6 | 8 | 10 | Injected count to detect a fixed-price UI. |
| 3 | 7 | 10 | 13 | Synthetic arithmetic boundary. |

### Worked opening

Climbing is ID 13. Confirm the button shows 5 and the player has 7. After acceptance stars are 2, the node is owned, score is 645 in a fresh stationary match and the mountain can become reachable. Mining now costs 6. Explain the four-star shortfall.

### Reject without side effects

If price, prerequisite or revision changes during inspection, redraw from the server response. Never show a purchase confirmation sound before acceptance. A duplicate cannot award score or replay its discovery fanfare.

> **Pricing boundary**
> The separate myth purchases start at fixed prices of 5 and 6. Keep them outside the ordinary tier loop and score registry. Document any later city-scaling change as a balance revision.

<a id="p36"></a>

## 36 · Growth, rewards and capacity

*S 7.5 / Realm.RewardOptions*

One capital begins at level 1, population 0/2 and capacity 2/2. Each level uses a fresh population threshold. Present two choices only after the authoritative growth event.

| New level | Earliest turn | Choice A | Choice B |
| --- | --- | --- | --- |
| 2 | 3 | 3 immediate stars | 5 immediate food |
| 3 | 6 | 8 immediate stars | 1 recurring star |
| 4 | 10 | 5 immediate food | 1 recurring food |
| 5 and up | 15 for level 5 | One free Guard if space exists | 2 recurring stars |

### Blocking decision

While a normal match has a pending reward, Realm accepts only an eligible Reward order through its gameplay dispatcher. Preserve the pending prompt through orientation and resume. New Game belongs to the separate session controller. Protect it against accidental replacement.

### Space matters

At level 2, training one Warrior takes capacity from 2/3 to 3/3. The recruit cannot act this turn. A Guard with no valid location must leave the choice open. The income alternative must remain reachable. Rivals currently receive three stars on growth.

> **Edge cases**
> Exercise both choices on separate runs, repeat an accepted choice, surround the capital, and test a level above five. Results override a turn-30 choice. Do not issue a reward from the results screen.

<a id="p37"></a>

## 37 · Account for all 545 points

*S 7.7 / Realm.score*

Rebuild the score from current state. Give the player a short ledger that reconciles after a move, research purchase, lost soldier or city level. Do not sum all historic pop-ups.

![Account for all 545 points, page 37](Figures/37-score.png)

Discovery 245 points • Territory 180 points • Capital 100 points • Units 20 points

| Component | Current rule | At start |
| --- | --- | --- |
| Discovery | 5 per revealed tile | 49 x 5 = 245 |
| Territory | 20 per owned cell, including home | 9 x 20 = 180 |
| Capital | 100 per city plus 50 per level above one | 100 |
| Growth | 5 per point of current population | 0 |
| Living forces | 5 per star of listed cost while alive | 2 x 2 x 5 = 20 |
| Contacts | 15 for each true met flag | 0 |
| Ordinary research | 100 times each purchased tier | 0 |

### What changes

A move uncovering five cells reaches 570. In a separate start, one tier-one purchase reaches 645. The level-two transition adds 50 and removes the five previously counted population points. A level-one Warrior loss removes 10 regardless of its remaining HP.

> **Ledger invariant**
> Show subtotal, change and reason. If a visible gain accompanies a smaller total increase, include the simultaneous loss. The sum of current categories must always match Realm.score.

<a id="p38"></a>

## 38 · Reconcile the disputed score

*S Appendix D.2, physical pages 86-87*

The supplied worked example and its individual entries disagree. Preserve both as arithmetic checks. Neither replaces a Cloudmarch match result.

| Example entries | Arithmetic | Running subtotal |
| --- | --- | --- |
| Territory and exploration | 1,100 + 750 | 1,850 |
| Cities, levels, population | 400 + 550 + 350 | 3,150 |
| Parks and monuments | 500 + 800 | 4,450 |
| Temples | 500 | 4,950 |
| Research | 500 + 1,200 + 1,200 | 7,850 |
| Army | 300 | 8,150 |

### Two independent expectations

Summing the supplied categories gives 8,150. Multiplying by 2.06 gives 16,789. The printed subtotal is 8,550 and gives 17,613 using the same multiplier. The unaccounted gap is 400 raw points or 824 after multiplication.

### Decision D-01

Honor the itemized sum in the reconstruction test. Preserve the printed pair as a separate multiplication test. Do not add a fictional monument to make them agree. Realm has no such end multiplier and no 400-point adjustment.

> **Audit design**
> Name the test inputs sourceRows, printedExample and realmLedger. Use a separate assertion for each. A failure in a reference calculation is never repaired by changing the campaign HUD.

<a id="p39"></a>

## 39 · Three requirements, one ally

*R5 proposal / S 7, 8*

Make the requirements visible on turn one. Track progress only from an accepted order or an authoritative turn boundary. A player who completes the expedition before buying Bond keeps the achievement.

![Three requirements, one ally, page 39](Figures/39-locks.png)

Research/Lore + Bond → Capital/Level 4+ → Expedition/Quest done → Purchase/Check 10 stars

| Requirement | Server predicate | Visible explanation |
| --- | --- | --- |
| Research | Own Lore for 5 stars, then Bond for 6 more. | Show both costs. Lore starts the quest. Bond completes research. |
| Capital | Current home level at least four. | Show the live level and progress to its next threshold. |
| Quest | Complete the faction objective after Lore. | Show the next landmark and the rule for a failed step. |

### All three are necessary

If ready, offer the corresponding allied creature for 10 stars. Require one free army slot, a legal location, a remaining active turn, no pending decision and an unused summon. Only one per tribe per match. Keep the home guardian present.

> **Dependencies and risks**
> Do not award progress for an old move, make the regular reward a third-choice summon, or deduct a cost when no placement exists. The complete truth table is on page 91.

<a id="p40"></a>

## 40 · Can a summon arrive in time?

*R5 economy study / local replay*

The earliest level-four entry is turn 10. Growth consumes 2 + 3 + 4 completed turns. Income at those levels supplies 2 x 2 + 3 x 3 + 4 x 4 = 29. Seven initial stars give a 36-star budget before extra rewards or contact.

![Can a summon arrive in time?, page 40](Figures/40-economy.png)

### Controlled calculation

Spend 5 on Lore, 6 on Bond and 10 on deployment. The remaining 15 is a budget illustration. A real campaign includes reward choices, possible losses, contact stars and competing production. Resolve level four first and leave a slot open. The first field action can occur on turn 11.

### Measured contrast

In the local End and Reward(2) replay, turn 10 began with 85 stars. Three contacts added 45 and four rounds of the level-three star bonus added 4. No myth purchases occurred. Both Warriors had fallen. Reaching the required level alone does not win the expedition.

> **Experiment**
> Record earliest possible, first affordable and first actual summon separately. In a failed run record whether research, the quest, survival, space or timing prevented deployment.

<a id="p41"></a>

## 41 · Understand the existing rivals

*S 8.1-8.3 / Realm.ai*

Trace team 2, then 3, then 4. Each AI gets a deterministic pass inside the player’s End. Preserve that sequence for baseline tests even after designing a more capable opponent.

| Step | Current policy |
| --- | --- |
| Fight | Scan units in array order. Attack the first legal target when hit is at least return or hit would defeat it. |
| Move | Otherwise evaluate reachable cells. Weight = -4 x distance to human home + adjacent unseen count. Prefer the smaller tile ID on a tie. |
| Follow up | Move to the best cell, update contacts and try fighting again. |
| Invest | On odd rounds scan technologies by tier, then arm. Stop after the first successful purchase. |
| Recruit | Otherwise attempt Archer after Archery or Warrior before it. Ordinary capacity still applies. |

### Known asymmetry

The baseline destination heuristic uses the human home as a target. Do not describe the opponents as having human-equivalent knowledge. Preserve it only in the baseline. For the proposed myth version record what each rival knows and prioritize known targets and its own quest.

> **AI reproducibility**
> Replay two identical order logs and compare every resulting unit ID, tile, met flag and score. Log changed decisions before attributing a difference to random behavior.

<a id="p42"></a>

## 42 · Make rival mythology attainable

*R5 proposal / S 8.7*

A rival that always sends both Warriors toward Saffron can miss its own quest. Give it a testable priority policy. Every purchase and destination goes through the same validation as the human equivalent.

| Priority | Candidate and fallback |
| --- | --- |
| 1 / Survive | Resolve a legal lethal threat to the capital when visible. If every rival is already defeated, early finish runs first. |
| 2 / Begin | Buy Lore once affordable unless immediate defense consumes the budget. Choose the lowest-ID viable carrier. |
| 3 / Progress | Take the next legal quest step on a shortest known route. Break ties by cell ID. Never move a carrier twice. |
| 4 / Reserve | Pay for Bond and preserve one slot as level four approaches. If necessary, delay ordinary training. |
| 5 / Deploy | With all checks passed and at least 10 stars, use the shared summon transaction. Preserve the spent bit after defeat. |
| 6 / Recover | If blocked, try another legal route or reposition a friendly occupant. Re-evaluate next turn without free moves. |

### Scheduling

A rival summon made inside End cannot fight in that same AI pass. Mark its earliest eligible own turn explicitly. All three rivals still share a single accepted End revision.

> **Scenario test**
> For each rival test a successful purchase, an occupied home and a missing requirement. Compare cost, quest status, selected cell and readiness. Then record whether each ever succeeds in natural play.

<a id="p43"></a>

## 43 · Three forms of mythical presence

*R4-R5 / user design decisions*

One creature tradition per civilization must work at three scales. Give the player an immediate way to distinguish decoration, celebration and a targetable soldier.

| Form | Trigger and presence | Interaction |
| --- | --- | --- |
| Living guardian | Visible capital in Focus. Show a resting pose, subtle breathing or environmental movement. | No health, occupancy, selectable target, initiative or score. Collapse to a quiet emblem on Map. |
| Ceremonial guardian | A visible growth or quest event briefly animates the home figure. | Play once per accepted event. Respect reduced motion. Do not block the reward. |
| Field creature | Accepted summon after all three requirements and placement. | Persistent ID, ordinary HP, readiness, selection, movement and attack. Removal affects capacity and score. |

### The field test

Place the ally beside the home guardian. Select the city under both. Then select the field creature without touching the city. Ask an observer which one can take damage and which one stays after a defeat. Correct ambiguous scale, framing or badges.

> **Identity boundary**
> A field creature’s defeat never removes the home guardian. Reopening the panel cannot replay the ceremony. Show a rival guardian only when its identity and city location are public.

<a id="p44"></a>

## 44 · Sunward of Saffron

*Civilization 01 / #FF813A*

Saffron stores daylight in terraces of sandstone, concrete and brushed metal. Tracking solar panels form a feathered wing. A broad solar perch makes the Phoenix look heavy enough to belong here.

![Sunward of Saffron, page 44](Figures/44-tribe0.png)

### Build the silhouette

Use rounded amber visors, ceramic scales and a short sun cape. A Rider leans over an electric trail bike with visible pegs and suspension. Give the Knight a wider armored fork. The Warrior’s visor and a compact shield must read above the sand.

### Bring it to life

The Phoenix folds a wing as the panels turn. On growth, light travels along the row. Pair a dry hinge tick with a warm ceramic resonance. Emberwing has swept wings and a shorter tail. Show a flanking posture, never unrestricted flight.

> **Carry the Flame**
> After Lore, move the eastern Warrior from 47 to the home desert at 61. On a later turn return the same living carrier to 46. A dead carrier clears the attempt. Keep the achievement once complete.

<a id="p45"></a>

## 45 · Rainvale of Iris

*Civilization 02 / #B87BF7*

Iris catches rain on planted terraces above concrete piers. The curve of its elevated rail continues into the eaves, compound bows and the neck of a Storm Dragon.

![Rainvale of Iris, page 45](Figures/45-tribe1.png)

### Build the silhouette

Give rangers layered rain capes, narrow shoulders and climbing harnesses. Use a light sure-footed mountain mount and a lower armored pack animal. Test the bow at full draw under the cape. Place moss beneath spillways and show dark runoff below seams.

### Bring it to life

The guardian curls through low mist. Water rises from a cistern and settles as droplets. Use rain on hollow stone with a soft breath layer. Storm Drake keeps a raised neck and folded fins that point toward a ranged target.

> **Follow the Rain**
> After Lore, move 165 to the west forest at 150. That unit’s next move must go directly to the southwest grove at 164. A detour resets this step. Returning to the forest begins a new attempt.

<a id="p46"></a>

## 46 · Nightfin of Lagoon

*Civilization 03 / #328BF9*

Lagoon turns the tide through turbine halls under ribbed fin roofs. Give the Leviathan a contained channel beside a seawall. Keep this water feature inside the city footprint.

![Nightfin of Lagoon, page 46](Figures/46-tribe2.png)

### Build the silhouette

Equip divers with sealed collars, paired tanks and close-fitting plates. A narrow coastal utility vehicle and a broad patrol carrier must remain distinguishable in profile. Put salt streaks below gantries and kelp only on disclosed wet edges.

### Bring it to life

A dorsal ridge breaks the surface. The channel brightens, then the last wake flattens. Combine a submerged pressure sound with a short metal knock. Reef Warden stands low on four load-bearing limbs. Its fins fold to reveal the HP label.

> **Chart the Tide**
> After Lore, count distinct dry end cells touching home water 129, including diagonals. Use 145 to 144 to 143. Repeating a bank gives no credit. No water crossing is required.

<a id="p47"></a>

## 47 · Rosethorn of Briar

*Civilization 04 / #EF4162*

Briar is a botanical research city. Triangular glasshouses carry crimson vines along branching steel supports. The Celestial Stag moves between planted bays under the same branching outline.

![Rosethorn of Briar, page 47](Figures/47-tribe3.png)

### Build the silhouette

Use segmented plates and angled shields. The Rider mounts a light elk. A Knight’s deeper saddle and front armor leave an open turning arc for the antlers. Show irrigation tubes and rooted vines rather than covering the structure with unsupported leaves.

### Bring it to life

The Stag grazes by the glass. Flowers open along its antlers one branch at a time. Use a leaf brush and muted glass resonance. Thornhart lowers its branching brow and braces its forelegs to guard a flank.

> **Keep the Vigil**
> After Lore, move 67 to the southwest fruit grove at 66. Maintain living friendly occupation until the next own turn begins. Losing occupation at any point restarts the vigil. Recheck after each rival action.

<a id="p48"></a>

## 48 · Record progress without leaks

*R5 proposal / Realm.view*

Use home-relative offsets to select objectives. Numbers on the previous four pages are regression fixtures for seed 1429. Do not hard-code those destinations into a different board.

| State field | Type and initial value | Transition |
| --- | --- | --- |
| lore, bond | Two booleans, false | Purchase sequentially. Only accepted payments set flags. |
| carrierId | Optional stable unit ID | Set on desert or forest entry. Clear on death or qualifying reset. |
| banks | Set of dry tile IDs, empty | Add unique qualifying end cells after Lore. Require two. |
| holdTurn | Optional own turn number | Set on qualifying entry. Clear on a lapse. Validate on the next own turn. |
| questDone | Boolean, false | Latch completion. Later movement does not erase it. |
| spent, allyId | False and absent | Set together on successful deployment. Never clear on death. |

### Privacy

The server evaluates accepted Move destinations and turn boundaries. For this edition a forced melee advance does not earn a quest step. It can break a vigil. The owner receives progress, an allowed hint and a reason code. Rivals expose only visible units and public contact data.

> **Verification boundary**
> The seven movement edges were legal in isolated checks with the prior carrier repositioned. That verifies geometry only. Test AI interference, turn timing, death and resumption after the real state machine exists.

<a id="p49"></a>

## 49 · Deploy exactly once

*R5 proposal / combat profiles*

Use one faction lookup and one authoritative purchase. The creature uses the normal access, cover, retaliation, score and count rules. Its listed cost is 10. Balance numbers below are trial inputs.

| Ally | HP | Atk | Def | M | R | Counterplay |
| --- | --- | --- | --- | --- | --- | --- |
| Emberwing | 12 | 4 | 1 | 3 | 1 | Screen its landing cells. |
| Storm Drake | 12 | 3 | 1 | 1 | 2 | Close into melee range. |
| Reef Warden | 20 | 3 | 4 | 1 | 1 | Use range or bypass it. |
| Thornhart | 16 | 3 | 3 | 2 | 1 | Press the opposite flank. |

### Atomic deployment

Validate revision, phase, faction, gates, unused status, turn below 30, currency and capacity. Try a vacant home first, then adjacent cells in the existing deterministic neighbor order. Exclude water and unqualified mountains from adjacent placement. Recheck occupancy at commit.

On success debit ten, allocate one ID, mark spent and delay activation until next own turn. Add 50 living points exactly once. On failure keep balance, revision, capacity and progress intact. Ordinary Train and Guard rewards cannot create a myth unit.

> **Dependencies and risks**
> Verify duplicate requests, occupancy changes and a final-turn attempt. After a legal loss, check that capacity reopens and 50 points disappear while spent stays true.

<a id="p50"></a>

## 50 · Let the campaign tell the story

*S 9.1-9.3 / U 11*

Use one civic question per civilization. Each society depends on an engineered system that also sustains its guardian. The player learns what it means by moving through the landscape.

| Act | Visible event | Why the player acts |
| --- | --- | --- |
| Arrival | A city depends on an array, spillway, turbine or conservatory. Clouds interrupt the view. | Choose the first scout and learn what lies outside. |
| Discovery | An expedition identifies an overlooked local route. A rival appears at the edge. | Decide whether to finish the route or turn home to defend. |
| Commitment | The capital grows. Bond competes with research and a military purchase. | Keep a slot for the field ally or train immediately. |
| Resolution | The surviving army, growth and discoveries appear in the ledger. | See which decisions changed the ending and what to try again. |

### Write a scene without a cutscene

At Saffron, one solar panel faces away from its neighbors. The desert journey explains where the light goes. When the carrier returns, the bank aligns in sequence. The power is visible even with sound off. The same change becomes a still crest under reduced motion.

> **Continuity**
> After a skipped tutorial or a late Lore purchase, replay only current objectives. Never narrate a journey that the player has not completed.

<a id="p51"></a>

## 51 · Write prompts that explain a choice

*S 9.4-9.5 / Figma text system*

Write one short line for the event and another for the next action when needed. Keep the celebration out of a rejection. Use parameterized strings and give translators the meaning of each number.

| Message key | Example player copy | Show when |
| --- | --- | --- |
| move.ready | Choose a blue dot to move. | A friendly unit has reachable cells. |
| city.full | Army full. Grow Saffron to add a slot. | Count equals capacity. |
| tech.parent | Research Hunting first. | Archery lacks its parent. |
| quest.return | Bring this scout back to Saffron. | The carrier is alive on the return step. |
| quest.reset | The carrier fell. Send another scout. | The active carrier died before completion. |
| ally.blocked | Clear a tile beside Saffron. | No legal deployment cell exists. |
| ally.wait | Emberwing can act next turn. | The summon succeeded this turn. |
| ally.spent | Emberwing has already answered. | The once-per-match call is exhausted. |

### Feedback ordering

Show an authority error or forced choice before a celebration. Collapse simultaneous income labels into one summary. Keep the most recent decision in a short local history so a disappearing toast never carries the only explanation.

> **Copy test**
> Remove the icons and turn off sound. The player must still identify who acted, what changed and the next legal action. Use a neutral reason if revealing the precise cause would disclose hidden information.

<a id="p52"></a>

## 52 · Stage the first ceremony

*S 9.6, 11.6 / R4-R5*

Prepare the Sunward quest return as a joint production test. R4 previews use a labeled fixture. The live quest event becomes available in R5. A single accepted event drives the entire sequence.

![Stage the first ceremony, page 52](Figures/52-ceremony.png)

Land 0-120 ms • Turn panels 120-450 ms • Resolve 450-900 ms

| Elapsed | Board and interface | Sound and music |
| --- | --- | --- |
| 0-120 ms | Return the carrier to the city. Commit the checklist tick immediately. | Acknowledge the landing. Skip the cue on replay. |
| 120-450 ms | Fold the Phoenix wing. Tilt three panels in order. Leave the city plate above them. | Play one hinge sweep. Lower the current bed gently. |
| 450-900 ms | Light the crest and display the next missing requirement. | Add a short, original resonance. Let the bed recover. |
| After 900 ms | Return to a quiet pose. Keep checklist status. | No recurring fanfare on inspection. |

### Dependencies and risks

A reward modal may take priority. A player may leave during the sweep. An ally may already be deployed on resume. Cancel presentation tasks by match key and keep completion authoritative in all three situations.

> **Motion-off version**
> Replace the entire sweep with a static crest, one confirmation and persistent quest text. The next turn must be available at the same time in both versions.

<a id="p53"></a>

## 53 · Figma working agreement

*S 10.1-10.3 / R0-R2*

Use the existing Roblox Game design file. Start with the six Cloudmarch panels and preserve the originals. Add a clearly dated working page only under the verified project identity.

![Figma working agreement, page 53](Figures/53-figshot.png)

[Roblox Game  /  Cloudmarch  /  node 9-3](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=9-3)

### Identity check

Verify the active Main identity and destination team before editing. Preserve both accounts. On the growth panel, change the +5 Food subtitle to “Add five food to your reserve.” The existing text suggests extra growth. The rule gives one growth tick per turn.

| Deliverable | Required details |
| --- | --- |
| Foundations | Colors, text, spacing, radii, safe areas, controls, motion and reduced-motion variants. |
| Components | Unit badge, city plate, cost, target marker, resource cell, quest step, modal and reason label. |
| Flows | Title, board, production, research, standings, growth, mythology, settings, results and resume. |
| Evidence | Page and frame links, editable text, exported comparison images and matching runtime state IDs. |

> **No silent substitution**
> A flattened SVG may preserve appearance. Keep the interactive revision as named frames and editable components. Compare a Figma prototype click and the corresponding live Studio action separately.

<a id="p54"></a>

## 54 · Make the title a safe doorway

*S 10.1 / frames 830-878*

Keep the diorama readable behind an unmistakable New Game action. The archived screen below shows the separation between the title and the two campaign routes.

![Make the title a safe doorway, page 54](Figures/54-Title.png)

### Transition rules

New Game opens Sunward. If a current match would be replaced, propose a short confirmation that preserves it on cancel. Resume reopens a live match in this session, including any pending reward. An unavailable Resume explains its limit. How to Play opens instructions. Multiplayer describes its future status.

Keep the separate naval entry intact. Returning to the title must clean up transient cues and suspend tribal input. Do not label a suspended game as permanently saved.

> **Prototype states**
> Show an empty session, a suspended campaign, a completed result and a rejected new request. Check that the title buttons work with the music muted and that the diorama never intercepts a click.

<a id="p55"></a>

## 55 · Build tokens that survive translation

*S 10.3, 11.2 / CloudClient*

Use the existing dark panels for continuity. Give colors role names such as Surface, Text and Action. Verify contrast again after applying transparency.

![Build tokens that survive translation, page 55](Figures/55-swatch.png)

| Text / surface | Measured ratio | Design decision |
| --- | --- | --- |
| White / #141C34 | 16.86 to 1 | Primary values and high-priority copy. |
| #C2CDE4 / #141C34 | 10.56 to 1 | Secondary labels and supporting facts. |
| #FCD444 / #141C34 | 11.75 to 1 | Stars and important cost text. |
| #061225 / #3C94E4 | 5.84 to 1 | Cloudwatch v2 blue action. Preserve the dark label. |
| #061225 / #2C9C5C | 5.37 to 1 | Cloudwatch v2 green action. Put critical prices on navy. |
| #07152B / #FF813A | 7.34 to 1 | Selected action with a dark label and shape cue. |

### Measurement

These are computed solid sRGB pairs, using (lighter luminance + 0.05) divided by (darker luminance + 0.05). Target 4.5 for body copy and 7 for critical values. The rendered board can alter a translucent surface.

> **Parity**
> Export token names, values and roles to a manifest. Diff them against Luau. Sample a real screen above desert, water and cloud before signing off.

<a id="p56"></a>

## 56 · Reserve space for decisions

*S 10.3, 10.7 / touch regression*

Keep Score, Stars with production, Food with production, Turn and elapsed player time in a stable strip. Keep Menu, Game Stats, Tech Tree and Next Turn available around the selected object.

![Reserve space for decisions, page 56](Figures/56-layouts.png)

### Proposed layout rules

Use at least 48 x 48 logical pixels for primary touch targets. Keep the visible dot smaller if necessary. Where two invisible hit areas would overlap, resolve with a separated choice list or focus zoom. Never hide one target behind the other.

At 1280 x 720 use a left context card and lower controls. At 844 x 390 compress the card and reserve a bottom action row. At 390 x 844 stack the selected card above actions. Derive margins from safe bounds before fitting the board.

> **Bounds test**
> Collect actual visible rectangles after selection, a long localized string and a device rotation. Assert positive size, containment and zero unintended overlap. Inspect both the visible art and interactive rectangles.

<a id="p57"></a>

## 57 · City production and level-up

*S 10.4-10.5 / frames 2101-2225*

Use the city card to show population, troop capacity, defense and level. Keep the occupant selectable. A locked offer should explain the reason before the player spends a turn trying it.

![City production and level-up, page 57](Figures/57-duo.png)

### State combinations

At 2/2, a Warrior has the right price but no slot. A Defender can also require Strategy. Show the highest-priority block and let the player inspect the other requirements. At level two, a new slot appears after the reward. Update the city label and both offers from one response.

### Two-card decision

Present the immediate amount, resource and whether the effect recurs. Use a selected outline and an icon plus words on both options. Ignore a second confirmation until the reply. An unavailable Guard must leave its alternative reachable.

> **Prototype path**
> New Game, Saffron, full army, two End actions, Reward, Saffron, Train. Capture the occupied plate, the 2/3 opening and the spent recruit at 3/3.

<a id="p58"></a>

## 58 · A research panel that teaches

*S 10.2 / frames 83-347, 1575-1784*

Keep the five arms in the familiar order. Give each node a state icon and a text label. On a narrow screen place the detail area below the diagram or offer a branch list with identical actions.

![A research panel that teaches, page 58](Figures/58-Research.png)

### Variant specification

Locked names its parent. Unaffordable reports the shortfall. Available shows the debit before commitment. Pending blocks duplicate clicks. Owned shows a check mark and the effect. Move focus back to the same branch after a refusal.

A separate Mythology tab holds Lore and Bond. Keep its availability explanation accessible from the city and tech panel. Do not bend two more nodes into a fixed fifteen-node layout.

> **Compare in Studio**
> Open Climbing, verify five stars, buy once, see the new balance and inspect Mining. Switch tabs and rotate. No selected node may disappear behind the detail pane.

<a id="p59"></a>

## 59 · Design the summon checklist

*R5 interaction proposal*

Give the player a persistent answer to three questions. What have I done, what is missing and what will the next action cost? This schematic is a component specification for Figma.

![Design the summon checklist, page 59](Figures/59-checklist.png)

| State | Display and legal action |
| --- | --- |
| Locked | Lore unowned. Show its cost and a way to inspect research. |
| In progress | Show completed steps, current capital level and the next known landmark. |
| Ready | All gates pass and payment and placement are possible. Offer the precise ten-star purchase. |
| Blocked | Gates pass but a slot, funds, phase, turn or cell prevents deployment. State which one. |
| Deployed | Name the unit and its readiness. Offer focus only when visible. |
| Spent | Keep the completed history after death. Remove the purchase action. |

> **Review all states**
> Prototype each state in portrait, landscape and desktop. Test a stale approval while the city becomes occupied. Restore the correct reason without celebrating or charging.

<a id="p60"></a>

## 60 · Standings and the last decision

*S 10.5 / frames 728-804*

Use the archived Game Stats panel to check that the human row, unknown contacts and public totals remain easy to distinguish. The results page adds an explanation of why play ended.

![Standings and the last decision, page 60](Figures/60-Ranks.png)

### Ordering

Sort by score descending and team ID ascending for equal totals. Label that as a display order. If high scores match, show a shared score tie unless a separately approved outcome rule resolves it. On early elimination, state the military result apart from points.

### Dependencies and risks

Do not invent a secret name for an unknown row. A visible truce requires contact and Strategy. Result stings need a resolved outcome, not merely the display order. Preserve the existing session-best calculation.

> **Last interaction**
> Read the result, inspect a score breakdown, restart and return to turn one. The previous guardian, locks, contact messages and music state must not survive a fresh game.

<a id="p61"></a>

## 61 · Trace the Blender source first

*S 11.1 / cloudkit.py, Vista*

In Blender, open Cloudmarch.blend. If the library opens on an empty scene, select Cloudmarch. The image below is a Cycles render of its 16 meshes, with 2,308 triangles in total. Preserve this file and work on a copy.

![Trace the Blender source first, page 61](Figures/61-blender.png)

### Read the plate left to right

| Group | Entries |
| --- | --- |
| Upper row | Warrior, Defender, Archer, Rider, Swordsman, Knight, Guard, Yak |
| Lower row | City, Mill, Peak, Forest, Cloud, Field, Fruit, Spark |
| Review | Guard and Swordsman share geometry. Differentiate the shield and stance before color. |

### Why a new model may disappear

Vista prioritizes Peak, Forest, City, Warrior, Cloud and Spark. The current mesh-variant budget is seven. A Rider normally goes through blocks. The current generator writes shape data from the part list, so editing a saved mesh alone does not update that list.

> **R0 trace**
> Name a Rider object in Blender, find its exported record, trace its renderer key and capture the actual object in Studio. Report each representation separately and keep the source library intact.

<a id="p62"></a>

## 62 · Make one Rider work end to end

*R1 / Blender MCP work order*

Build Sunward’s light electric trail bike with a seated scout. Use it to prove scale, contact, surface separation, animation and input before expanding the library.

![Make one Rider work end to end, page 62](Figures/62-mounted.png)

### Block the machine

Use a four-unit cell as the reference footprint. Aim for a Map base within 3.2 units. Place wheel centers on one plane and rotate around the axle. Separate fork, handlebar, seat, foot pegs and the heavier rear energy pack. Keep steering clearance.

### Fit the rider

Place pelvis on the seat, feet on the pegs and both hands on the controls. Bend knees and elbows slightly. Turn the head before leaning the torso. Check a side view for spine, wrist and heel alignment. No floating hands, knees inside panels or cloth through wheels.

### Transfer

Mark root, wheel and steering pivots. Preserve a source copy with modifiers. Export a game-ready copy with validated transforms. Produce Map and Focus meshes plus a simple fallback that keeps the diagonal rider pose and two wheels.

> **Evidence**
> Show front, side and normal camera renders, a Studio close view, a distant view, a blocked asset fallback and a successful selection. A block-only capture does not qualify as the finished Rider.

<a id="p63"></a>

## 63 · Contract for every export

*R1 / Vista.build*

Choose one reproducible route per asset. A generator-compatible shape can travel through CloudKit. A hand-modeled mesh needs a documented export, import and runtime binding. A local GLB is only an intermediate file.

| Field | Example or constraint |
| --- | --- |
| Identity | sunward.rider.focus.v1, class Rider, civilization Sunward, role troop. |
| Source | Relative .blend path, collection, object, revision and authoring scale. |
| Geometry | Vertex and triangle counts, bounds, pivot, forward axis, ground offset and attachment names. |
| Materials | Named slots, texture set, dimensions, color interpretation and tint mask. |
| Runtime | Lookup key, binding method, verified asset permission, fallback key and measured loading result. |
| Integrity | Source digest, generated digest, exporter version and matching Studio capture. |

### Axis check

The existing procedural route maps Blender coordinates (x, y, z) into (x, z, -y). Put an asymmetric arrow on the test asset. Confirm its facing and footprint. Never apply the same conversion twice through an importer.

> **Round trip**
> Regenerate from a clean working copy. Compare record counts and geometry summaries, then load a visually asymmetric unit on all four facings. A missing binding must yield a declared fallback and an explicit diagnostic.

<a id="p64"></a>

## 64 · Materials with a reason to exist

*S 11.2, 11.5 / hybrid realism*

Model the physical cause of a surface change. Use controlled bands of value at Map zoom. Reserve tiny roughness and normal variations for Focus views where tests show they are visible.

| Surface | Construction and weather | Map reduction |
| --- | --- | --- |
| Solar ceramic | Matte insulating joints, clean reflective face and dust collected under the lower rim. | One light edge and a deep cell band. |
| Wet stone | Dark runoff below a spout with rough dry caps above it. | One darker strip under a ledge. |
| Marine steel | Exposed metal at edges, painted panels and salt around fasteners. | Cool rib against dark panels. |
| Greenhouse | Rigid frame around glass, water marks near tubing and vines rooted at soil. | Opaque light plane with visible mullions. |
| Cloth / hide | Fold at joints and compression at saddle contact. Keep seams aligned. | Two value groups with faction trim. |

### Texture handoff

Use one shared 1K atlas as a starting target. Justify a 2K hero asset with comparison captures. Keep base color distinct from data maps. Check seams and normals after mirroring. Bake a simpler diffuse response where the chosen renderer loses detail.

> **Approval**
> Compare a neutral Blender render with the actual ViewportFrame. Mark every lost reflection or detail. Label any painted lighting as baked and keep team colors legible.

<a id="p65"></a>

## 65 · Twenty-eight troop designs

*R2-R3 / silhouette matrix*

Build a recognizable family in each column and a recognizable job in each row. Combine geometry where it is invisible at play distance. Keep the roster IDs and the combat values on page 29.

| Class | Sunward | Rainvale | Nightfin | Rosethorn |
| --- | --- | --- | --- | --- |
| Warrior | Round visor | Split cape | Twin tanks | Leaf collar |
| Defender | Solar disk | Curved rain wall | Bulkhead shield | Prism shield |
| Archer | Sun-limb bow | Recurve canopy | Cable bow | Branch bow |
| Rider | Trail bike | Crag mount | Light skimmer cart | Scout elk |
| Swordsman | Ceramic guard | Rain blade | Diving blade | Graft saber |
| Knight | Heavy bike | Armored mount | Patrol carrier | Barded elk |
| Guard | Sun crest | Tiered mantle | Tower fins | Trellis crown |

### Review order

First compare four capitals, four Warriors and four Riders. Those 12 studies are part of the full set. Then build Defenders and Knights side by side so their mass cannot be confused. Reserve a quiet outline above every head for the badge.

> **Recognition check**
> Mix the labeled references, hide team paint and ask a viewer to classify faction and role. Record a confusion table. Redesign any pair identified only through text or hue.

<a id="p66"></a>

## 66 · Capitals and working buildings

*R3 / improvement matrix*

Complete the remaining 24 core designs. An improvement’s job must be recognizable across tribes without making their construction identical.

| Structure | Sunward | Rainvale | Nightfin | Rosethorn |
| --- | --- | --- | --- | --- |
| Capital | Solar court | Rail terraces | Turbine quay | Glass atrium |
| Farm | Shade rows | Rice terraces | Raised beds | Graft beds |
| Lumber Hut | Slatted shed | Rain roof | Ribbed shed | Vine canopy |
| Mine | Hoist frame | Cliff lift | Steel shaft | Braced portal |
| Sawmill | Sun awning | Water wheel | Winch bench | Truss press |
| Windmill | Petal rotor | Curved vanes | Fin blades | Leaf rotor |

### Growth without sprawl

Use one landmark per capital. At level two open a working bay. At level three add an occupied balcony. At level four expose the ceremonial perch. After that, vary small lights, awnings and tools. Never spill onto the adjacent playable patch.

### Data connection

Replace the old Farm-to-Fruit and other-buildings-to-Mill shortcuts. Bind by owner, improvement and zoom. Include level grouping in the capital cache key and refresh only changed entries.

> **Count once**
> 28 ordinary troops + 4 capitals + 20 improvements = 52. Four home guardians and four allied units bring the planned set to 60. Extra LODs and animations do not inflate that count.

<a id="p67"></a>

## 67 · Ground the motion

*S 11.6 / Blender animation brief*

Replace a single generic hop with movement that matches load, gait and contact. Keep the server result immediate. Motion explains the accepted displacement and never determines it.

| Rig | Key poses | Check in Focus |
| --- | --- | --- |
| Biped | Plant, transfer weight, pass the free foot and settle. | Feet stay above terrain. The shield follows the bracing forearm. |
| Bike | Lean, roll, compress the fork and return upright. | Wheel angle changes by travel distance divided by radius in radians. |
| Mount | Shift weight diagonally and let the saddle follow the back. | Hooves plant. Reins and antlers clear the rider. |
| Winged ally | Lower the body, lift the wing, move low and fold. | Respect terrain gates. A wing never becomes a hit region. |
| Heavy ally | Brace wide, move the mass and settle the shell. | Shoulder and foreleg contacts stay under the center of mass. |

### Authoring contract

Separate locomotion root from cosmetic joints. Export named contact markers for the mixer. A short move can use one compressed cycle. A long move may shorten playback but cannot change the destination. Stop stale tracks on death, cancellation or scene exit.

> **Reduced motion**
> Swap to the final pose, selection rim and one concise action label. Match HP, tile, input availability and readiness against the fully animated path.

<a id="p68"></a>

## 68 · Light the board that actually renders

*S 11.5 / CloudClient viewport*

The current camera sees a WorldModel inside a ViewportFrame. Start comparisons from Ambient #CED3EB, LightColor #FFF9DB and LightDirection (-0.5, -1, 0.15). Treat the Blender look as an art target and inspect the Studio result.

| Scene | Focus cue | Map safeguard |
| --- | --- | --- |
| Sunward | Warm edge on the array and shade under overhangs. | Keep pale sand below the white selection rim. |
| Rainvale | Cool wet stone and violet roof accents. | Do not let mist blend into unexplored cloud. |
| Nightfin | A hard rim on fins against deep structural blue. | Separate unit paint from passable water. |
| Rosethorn | Soft greenhouse reflections and crimson vines. | Use a target shape distinct from the team accent. |

### Lighting acceptance

Use one stable board light while panning across cultures. Encode local weathering in materials. Test transparency, edge shading, reflections and contact separately. Approximate soft contact with a restrained base shape if necessary. Do not assume a change to workspace lighting fixes a viewport.

> **Review set**
> Capture noon, muted colors and an intentionally dim display simulation for each capital. Include a selected enemy, neutral ground and a critical number. Recheck the contrast measurements over actual backgrounds.

<a id="p69"></a>

## 69 · Particles with a clear ending

*S 11.6 / existing cloud fade*

Keep discovery first and atmosphere second. The original cloud fade lasts 0.42 seconds. Start from that timing. Use verified viewport geometry or projected interface effects when an emitter path cannot be demonstrated.

| Event | Initial visual budget | Release condition |
| --- | --- | --- |
| Discover | One rim motion per newly visible cell, up to eight animated at once. | After 420 ms clear the old cloud. Extra cells reveal directly. |
| Move | Two dust, leaf or splash fragments at contact. | Recycle at 260 ms or on camera change. |
| Hit | One impact mark and up to six short streaks. | Clear by 320 ms. HP text outlives the flash. |
| Growth | One crest and three moving building details. | Settle by 900 ms. Suppress behind a forced modal. |
| Idle | One local ambient system near the focused capital. | Stop in Map, offscreen, on exit or with effects off. |

### Occlusion rule

Put selection and text above decoration. Pool by effect type, never by hidden enemy. In a busy event prefer the new readable HP over streaks. Clear old event handles when the same actor moves twice across responses.

> **Stress case**
> Reveal several cells during a contact and a level-up. Disable effects midway. Require zero leftover fragments, one decision modal, accurate discovery and an unobstructed button.

<a id="p70"></a>

## 70 · Budget the shared library

*S 11.4, 13.3 / R3-R4*

These are trial production ceilings. Compare a lower-detail alternative when changing a limit. Record actual triangles and active copies rather than multiplying the whole catalogue by the number of cells.

| Asset | Map target | Focus target |
| --- | --- | --- |
| Ordinary troop | 750 triangles | 3,000 triangles |
| Mounted pair | Readable low-detail combined form | 6,000 triangles combined |
| Capital or home guardian | Emblem or major masses | 10,000 triangles per hero |
| Repeated terrain detail | Clustered silhouette | 1,200 triangles per prop |
| Textures | Shared 1K atlas first | 2K only after a measured gain |

### Loading policy

Preload only visible recurring shapes. Cache by design, zoom and material variant. Protect selected units and active ceremony models. Evict unused variants only after all clones release them. Track cache hits, misses, mesh allocation failures and the reason for each substitution.

### Dependencies and risks

An oversized cache can exhaust client memory. A failed startup allocation can disable later mesh creation. A material change can silently duplicate a geometry record. Instrument the first failure before relaxing a guard.

> **Exit check**
> Force a low-budget path, then load a clean full-detail session. Both must remain playable. A quality sign-off requires the intended real mesh plus an independently labeled fallback capture.

<a id="p71"></a>

## 71 · Give Cloudmarch its own sound

*S 12.1-12.6 / U 13*

Cloudwatch v2 includes six local Studio cues. With Studio open on Windows, run SetupCloudwatch.ps1 from the Cloudwatch folder. Press Play, then New Game. Settings controls music, ambience and effects separately. Other builds need authorized asset IDs.

![Give Cloudmarch its own sound, page 71](Figures/71-settings.png)

### Commissioning prompt for Sound

Create original, short tactile sounds for a tabletop strategy game set in four modern highland cities. Separate the physical contact from the short resonance. Give me clean starts, natural tails, no spoken words and no music under effects. Supply distinct variations and isolated room tone where appropriate. Label each take with its material and intended event.

### Sound files in the kit

First-Light.wav is a 48-second instrumental. On Field-Sounds.wav, hear Select at 0 s, Step at 1 s, Reveal at 3 s, Reward at 5.5 s and the garden bed at 8 s. Six individual Ogg files drive Studio. The PDF also carries both MP3 previews as attachments. The following pages commission the expanded bank.

> **First sound test**
> Audition selecting a Warrior, moving onto dry land, revealing five cells and receiving the first reward. The player should hear four meanings without hearing five discovery sounds or an unrelated naval bell.

<a id="p72"></a>

## 72 · Design the interaction bank

*S 12.3 / proposed cue sheet A*

Build isolated sound effects first. Takes are distinct recordings or generated variations. Caps are simultaneous voices for that family. All are local 2D sounds in this first implementation.

| Cue | Trigger and material | Takes / cap | Visual partner |
| --- | --- | --- | --- |
| ui.select | New selection, felt-backed key | 5 / 2 | Selected rim |
| ui.back | Close or cancel, soft release | 4 / 1 | Restored focus |
| ui.block | Rejected action, damped catch | 4 / 1 | Reason label |
| turn.end | End submitted, lever detent | 4 / 1 | Waiting strip |
| turn.ready | New player turn, small latch | 4 / 1 | Turn header |
| map.open | New visible cluster, fabric lift | 5 / 1 | Discovery total |
| tech.buy | Accepted research, two interlocking parts | 4 / 1 | Node check |
| city.build | New improvement, fitted joint | 4 / 2 | Structure settles |
| city.grow | Level change, rising mechanical sweep | 3 / 1 | Reward cards |
| contact.first | New meeting, lightly struck seal | 3 / 1 | Name and +15 |

### Restraint

Switching focus is local. A purchase sound needs a confirmed debit. Give denial a short cooldown so holding a blocked button stays quiet. Avoid melodic fragments on frequently repeated inputs.

> **Rapid-input test**
> Tap twenty controls, including repeats during a pending order. Count accepted state changes and cues independently. The last valid confirmation remains audible and no reward repeats.

<a id="p73"></a>

## 73 · Record surfaces and impacts

*S 12.3-12.4 / proposed cue sheet B*

Resolve a footstep from the disclosed destination material and the actual mover. A walking sound may contain a clothing layer. Avoid the same heavy footfall for a scout, vehicle and armored animal.

| Cue family | Construction | Takes / cap |
| --- | --- | --- |
| step.field | Soft soil compression and short dry grass lift | 5 / 3 |
| step.desert | Muted grit and sliding aggregate | 5 / 3 |
| step.forest | Leaves, damp branch and cloth brush | 5 / 3 |
| step.mountain | Dry stone contact and small falling chips | 5 / 3 |
| step.water | Shallow entry with a compact displaced splash | 5 / 3 |
| move.wheel | Tread against surface and restrained motor release | 4 / 2 |
| move.hoof | Paired hard contact and saddle leather | 4 / 2 |
| fight.melee | Short swish, material impact and cloth stop | 5 / 3 |
| fight.ranged | String release, air pass and target contact | 5 / 2 |
| fight.return | Lighter second movement from defender | 4 / 2 |
| fight.fall | Equipment settles on ground, no graphic vocal | 4 / 2 |

### Variation

Shuffle a take bag with no immediate repeat. Limit non-tonal pitch movement to about three percent. Derive variation from a cosmetic generator. Never consume the board seed. Prioritize an HP consequence over ambient footfalls.

> **Check the return**
> An Archer at range two hitting a Warrior should not produce a return. For a zero-damage strike, play a deflection and reserve the heavy sound for an actual loss.

<a id="p74"></a>

## 74 · Hear each city’s machinery

*R4 / S 12.1*

Create a quiet bed, a working detail and one guardian response for each district. The 12-second Rain cue is a neutral prototype used across the board.

| District | Bed and intermittent detail | Guardian response |
| --- | --- | --- |
| Saffron | Dry air across panel gaps, servo settling into a stop. | Phoenix cloth-like wing rush and warm ceramic resonance. |
| Iris | Rain under broad leaves, water traveling through two cisterns. | Storm Dragon breath through a hollow spillway. |
| Lagoon | Turbine room tone, water at a steel seam and a bearing click. | Leviathan pressure swell with a short grille vibration. |
| Briar | Sheltered leaf movement, drip line and a light glass tick. | Stag foot plant, branches brushing and petals opening. |

### Placement

Prepare two 30-60 second bed variations per district. Start with a single audible district. Change after 750 ms of stable visible focus, then crossfade over 1.5 seconds. Limit an intermittent detail to one occurrence every 8-20 seconds. Use the neutral wind bed in overview.

### Listening references

Yellowstone’s Geyser Hill suggests uneven close bubbling. Lower Geyser Basin supplies a contrasting distant wind texture. Credit NPS / Peter Comley. Use the recordings for listening only. All supplied audio is original.

[NPS  /  Yellowstone soundscapes](https://www.nps.gov/yell/learn/photosmultimedia/sounds-soundscapes.htm)

[Kenney  /  Impact Sounds  /  optional material reference](https://kenney.nl/assets/impact-sounds)

> **Privacy check**
> Pan between two still-hidden capitals and compare the output with a neutral cloud patch. There must be no district change. The same test after legitimate discovery should produce a stable transition.

<a id="p75"></a>

## 75 · Mix decisions before spectacle

*S 12.5 / proposed mix targets*

Route local signals through independent gain controls. Give UI and turn readiness the highest priority. Set initial balance by ear on a phone speaker, then verify with measured output and a quiet headphone pass.

![Mix decisions before spectacle, page 75](Figures/75-mix.png)

### Starting targets

Aim for a representative active capture around -16 LUFS integrated with a true peak at or below -1 dBTP. Report duration, meter and scene. Do not normalize every short click to the same integrated loudness. Keep environmental beds roughly 8-12 dB below prominent action.

Duck music by 4 dB for a major impact and up to 6 dB for a reward. Start around a 20 ms attack and 250 ms release. Apply the largest active reduction instead of summing reductions. Preserve a user’s zero volume and restore their latest setting after a duck.

### Voice pressure

Trial cap is 16 simultaneous effect voices plus the active music mix. Drop the oldest low-priority detail first. A single district, contact or growth cue must not drown the turn indicator.

> **Worst-case proof**
> Capture an attack, contact, city level and turn handoff in one busy sequence. Report peak, loudness, clipped samples, stolen voices and whether the essential result can be read in silence.

<a id="p76"></a>

## 76 · Commission an original score

*S 12.1-12.2 / music direction*

First Light over Saffron is an original 48-second stereo sketch from Sound. Its WAV measures −20.48 LUFS integrated and −2.64 dBFS sample peak. It is a single mix with a gentle ending. Treat tempo, key, looping and stems below as the next commission.

### Copy-ready music prompt

Compose an original, understated score for Tribes of Cloudmarch, a modern fantasy strategy game about four cities above the clouds. Use warm acoustic textures with quiet mechanical pulses and space for small interface sounds. Start at 80 BPM in 4/4 around a D minor tonal center. Deliver two contrasting sixteen-bar exploration sections that can loop. One feels open and curious. The other adds movement while the player studies a threat. Keep the middle register clear. No vocals, quoted motifs, hard ending or constant percussion.

### Delivery request

Request a full mix, a reduced exploration mix and aligned layers if supported. Require clean separation for a short ceremony and result tail. If the generator only returns a full mix, use an honest whole-section crossfade. Do not describe a filtered copy as an isolated recorded stem.

### Editorial choice

Use acoustic plucks and treated wind to convey open space. Use electronics only as rhythmic texture for civic machinery. Save dense percussion for an actual visible conflict and offer extended silence between passages.

> **Audition**
> Listen through two complete loops while opening research, moving and waiting on a reward. Reject any passage that repeatedly competes with a click or becomes tiring after a minute.

<a id="p77"></a>

## 77 · Arrange the four districts

*S 12.1 / composition briefs*

Keep one musical vocabulary so a camera pan does not sound like switching playlists. Distinguish districts through material and phrase density. These are proposed instrumentation choices for original work.

| District | Exploration color | Threat or ceremony layer |
| --- | --- | --- |
| Sunward | Dry plucked strings with faint brushed metal and open spaces. | Rounded low drum under a bright, brief air swell. |
| Rainvale | Felt mallets, resonant wood and a breathy low reed. | Long bowed harmonics that swell and settle like runoff. |
| Nightfin | Muted bass, damped metal and filtered air above the turbine hum. | Sparse low pulses and an airy overhead release. |
| Rosethorn | Pizzicato strings, a soft glass mallet and gentle filtered rustle. | Bowed string lift with a brief bell-like decay. |

### Request by layer

Ask for a shared bed and a district color layer with the same pulse, tonal center, length and common start. Keep the cadence open. Strip any musical phrase from the city ambience files. Test each color in isolation, with the bed and during a crossfade.

> **Listening check**
> Hide the screen, play two different district mixes at equal level and ask what changed. If volume alone identifies the faction, change the arrangement. If the location is still hidden, suppress the district color entirely.

<a id="p78"></a>

## 78 · Make music follow the turn

*S 12.2 / proposed state machine*

Pick a state from visible events only. Priority runs from results through ceremony, visible danger, waiting and exploration. A menu or campaign exit overrides the match state.

| State | Enter and sound | Exit behavior |
| --- | --- | --- |
| Title | Authorized music ready. Use a sparse introduction. | Fade for 1.5 s into exploration or stop on mode change. |
| Explore | No public danger. Use bed plus one stable district color. | Delay district changes until the focus threshold. |
| Wait | End request pending. Ease the pulse down without stopping the clock. | Cancel a queued change if the reply arrives immediately. |
| Tension | Visible hostile forecast or threat near home. Add low motion. | Return after one quiet bar. No cue for a hidden AI move. |
| Ceremony | Confirmed growth or summon. Play a single short accent. | Resume the appropriate mix. Never stack repeated accents. |
| Result | Resolved outcome. Use distinct original win, loss or neutral close. | End cleanly, then return to title or replay. |

### Hysteresis

Changing selection several times during a bar should replace the pending destination. A new match clears the queue. A brief attack still gets its immediate effect even when the music change is canceled.

> **State log**
> Record event ID, public cause, requested state, actual transition time and canceled requests. Test a result during tension and title exit during a ceremony.

<a id="p79"></a>

## 79 · Test the loop as audio

*U 13 / audio acceptance*

A section labeled 16 bars needs a measured start and end. At 80 BPM, one beat lasts 0.75 seconds. Four beats make three seconds and sixteen bars make 48 seconds.

![Test the loop as audio, page 79](Figures/79-bars.png)

### Export check

At 48 kHz, a 48-second section contains 2,304,000 sample frames per channel. Check every delivered layer. A tail may live in a separate file. Compare the seam over three repeats and audition the boundary in the game after import. Verify that the imported duration, phase and start still agree.

### Transition check

Use a shared musical clock only for verified aligned material. Request a new layer on the next bar. Use a smooth 250-500 ms gain ramp. Loudness-match unrelated full mixes and crossfade instead of attempting phase alignment. On loading failure keep the last valid bed or fade to silence.

> **Evidence**
> Capture two boundaries, an interrupted transition and a return from mute. Log measured drift, clicks and the chosen fallback. If the generated length differs, update the manifest and timing before scheduling.

<a id="p80"></a>

## 80 · Source and clear the audio

*Creator Hub / sources on page 99*

Use the Sound tool for original effects and music. For externally sourced options, use an authorized library or an eligible Creator Store item in the intended experience. A reference track may guide broad descriptions of instrumentation and intensity. Keep protected recordings and melodies out of the build.

[Roblox Creator Hub  /  Audio assets and sourcing](https://create.roblox.com/docs/audio/assets)

[Roblox Creator Hub  /  Asset privacy and experience access](https://create.roblox.com/docs/projects/assets/privacy)

### Record provenance per item

| Field | Required evidence |
| --- | --- |
| Identity | Cue key, source or creator, original asset page, version and acquisition date. |
| Permission | Allowed use and edits, attribution, any redistribution limits, evidence of permission and reviewer. |
| Technical | Source digest where available, duration, channels, sample rate, loop bounds and gain. |
| Runtime | Actual asset ID, intended experience, observed load result and a silent or original fallback. |

### Asset handling

Prefer 48 kHz mono effects and stereo music masters. Keep restricted files out of public source control. Store permitted metadata instead. Reference-only material never enters the playable manifest. A creator’s access and the target experience’s access require separate checks.

> **Dependencies and risks**
> Unknown permission, missing source attribution or a failed clean-client load blocks the asset. Replace it or keep that cue silent. This guide provides briefs and references, with no external audio bundled.

<a id="p81"></a>

## 81 · Keep rules on the server

*S 13.2, E.1-E.4 / CloudOrders*

Keep the current separation between shared arithmetic, private session state and local presentation. A card may forecast an attack. Only an accepted server transition changes HP or currency.

![Keep rules on the server, page 81](Figures/81-network.png)

Intent/CloudClient → Dispatch/CloudServer → Rules/Realm.apply → View/Realm.view → Draw/Local only

| Layer | Responsibility | Prohibited shortcut |
| --- | --- | --- |
| Realm | Pure movement, targets, costs, growth, score, AI and view filtering. | Reading UI state or waiting for music. |
| CloudServer | Associate player with session, validate revision and return view plus best. | Accepting client prices, owner IDs or hidden destinations. |
| CloudClient | Selection, camera, preview, input, modals and requested intent. | Granting a reward until acknowledged. |
| Vista | Cache, instantiate and retire visible art. | Creating identifiable unseen actors. |
| New local audio | Play deduplicated visible events and handle preferences. | Using audio completion to release turns. |

### Baseline protocol

CloudOrders is a RemoteFunction. New creates a match at revision one or advances from the prior matching revision. Realm.new used alone begins at zero. Keep those two fixtures separate when comparing tests.

> **Integration proof**
> Trace one action through the client, server, rules, filtered response and local presentation. The trace must explain where an invalid order stops and why no sound of success follows it.

<a id="p82"></a>

## 82 · Specify the order contract

*S E.3-E.5 / proposed extensions*

Keep the first argument rev and opcode op. Supply a and b only as required. Ordinary gameplay accepts the current revision. Treat New as a separate guarded session operation.

| Operation | Arguments after op | Validation and effect |
| --- | --- | --- |
| Move / Attack | Source cell, destination cell | Owned living source, seen destination and shared legality. Resolve once. |
| Train | Ordinary class ID | Unlock, funds, capacity and legal spawn. Guard is excluded. |
| Build | Tile, building name | Owner, terrain, prerequisite, available cell and cost. |
| Research | Ordinary ID 1-15 | Parent, ownership and live price. |
| Peace | Met rival ID | Require Strategy and expired truce. Set both teams through turn + 2. |
| Reward / End | Choice 1 or 2 / none | Reward alone resolves a pending choice. End processes one round. |
| ResearchMyth | Lore or Bond | R5 only. Fixed debit and parent check. |
| Summon | No client creature ID | R5 only. Determine faction, availability, price and placement server-side. |

### Argument types

Validate integral finite indices, exact enumeration membership and argument count before table lookup. Prohibit negative values and unbounded strings. State a stable, safe failure reason. No partial economic change on a refusal.

> **Truce boundary**
> Offer on turn 6. Affected teams cannot attack each other on 6, 7 or 8. Recheck on 9. An unrelated rival remains eligible throughout.

<a id="p83"></a>

## 83 · Make retries safe

*S 13.4, E.7-E.9*

The current client treats a changed revision as evidence of progress. A returned newer state might belong to a different action. Give the proposed protocol an explicit accepted flag and an order key.

### Suggested response

Return a bounded record with matchKey, requestId, accepted, reason, revision, filtered view and visible events. Preserve the original route for baseline clients or version the handler. Never let an older reply overwrite a newer match.

| Condition | Server response | Client behavior |
| --- | --- | --- |
| Repeated key | Reuse the prior decision within a bounded window. | Refresh the view without replaying audio. |
| Stale revision | Reject with latest public view. | Close the obsolete preview. Require a new choice. |
| Lost response | Allow a read-only refresh or a retry with the same key. | Do not silently spend twice. |
| Malformed action | Reject before mutation. Return a stable code. | Show a safe message and restore focus. |
| Mode changed | Ignore callbacks carrying the old local generation. | Stop animation and release old audio handles. |

### Event integrity

The existing apply path can clear transient events before a rejected action. Compare durable state separately. Buffer new events locally until commit so a failure cannot publish a half-finished transaction.

> **Adversarial sequence**
> Submit the same summon twice, simulate a delayed prior response, then return to title. Expect one cost, one ID and no duplicate effect. Run identical checks for a reward and End.

<a id="p84"></a>

## 84 · Build and identify the candidate

*S E.10 / build.mjs, check.mjs*

Cloudwatch.rbxl is saved directly in Studio. The root build.mjs generates a separate legacy place. Keep the two artifacts separate. Preserve unsaved changes and respect open-file locks.

### Ordered workflow

| Step | Action in the repository root |
| --- | --- |
| Inspect | git status --short --branch and git rev-parse HEAD. Record upstream and the existing diff. |
| Prepare | Use the locked dependencies. If missing, run npm ci in the isolated working copy before testing. |
| Check | Run node check.mjs. Save every suite total and all manifest comparisons, including baseline failures. |
| Patch | In Cloudwatch.rbxl update CloudClient in StarterPlayerScripts and CloudAudio in ReplicatedStorage from the Cloudwatch directory. Save locally in Edit mode. |
| Verify | Inspect the actual verifier script and its arguments if present. Compare embedded source text to disk for each tribal module and test. |
| Open | Run Cloudwatch/SetupCloudwatch.ps1 with Studio open. Confirm CloudHUD has Build = Cloudwatch v2 during Play. Choose New Game. |

### Parity requirements

Include Realm, CloudKit, Vista, CloudClient, CloudServer and RealmTests, plus every new module in the appropriate service. Normalize line endings for source comparisons and hash the binary output separately.

> **Stale-place trap**
> A correct filename does not establish the loaded build. Surface a build marker on a diagnostic screen and compare it to the expected source revision before counting a run.

<a id="p85"></a>

## 85 · Measure the cost of a turn

*S 13.3 / U 14*

Aim for 60 FPS on the test desktop and 30 FPS on representative phone hardware. Begin with the reference framework’s desktop envelope and measure this particular board. These allocations are targets, not captured frame times.

![Measure the cost of a turn, page 85](Figures/85-budget.png)

Logic and AI 3.00 ms • Physics 2.50 ms • Rendering 8.50 ms • UI and audio 2.67 ms

### Repeatable scenes

Warm the same build and sample at least 300 frames in each of four scenes. Use a quiet opening, a move revealing five cells, a ceremonial transition loop and a crowded late board. Record device, resolution, quality, camera, cache state and active voices.

Report median and p95 frame time, mean FPS, peak memory, instance count, mesh misses and input-to-feedback time. Flag frames above 16.67 ms desktop or 33.33 ms mobile. Separate server order latency from render time. Trial memory limit is no sustained growth after ten identical replay cycles.

### Dependencies and risks

A fast simulator can hide a device budget failure. A one-time asset load can distort steady-state timing. A rising count after replay can reveal leaked event connections. Capture cold and warm samples separately.

> **Optimization order**
> Reduce invisible updates, distant geometry, decorative particles and concurrent ambience first. Re-run the same trace. Never sacrifice movement legality, readable labels or fog privacy to hit a frame target.

<a id="p86"></a>

## 86 · Session boundaries and future saves

*S 13.5, 14.1-14.3, E.8*

Today each player has an independent server session. The best score and suspended state are held in memory. Player removal clears the session. The presence of several connected users does not create a shared board.

### What to say now

| Action | Player-facing contract |
| --- | --- |
| Title screen | Suspend the current match in this session and silence the active scene. |
| Resume Game | Restore a live board and any mandatory reward. Explain why resume is unavailable after completion or removal. |
| New Game | Confirm replacement when appropriate. Reset quest, progress, spend flags and event deduplication. |
| Multiplayer | Explain that shared matches are planned only. Avoid a queue button with no service. |

### Deferred persistent version

If approved later, store a versioned match with generator seed and version, round, revision, teams, private visibility, unit IDs, orders and pending reward. Migrate old records explicitly. Use one writer per committed turn, retry without duplicate mutation and fail visibly if a save cannot be confirmed.

> **Persistence test**
> Return to the title and resume in one server. Then start a clean session. Record both outcomes. A session-only test cannot support a promise of permanent progress.

<a id="p87"></a>

## 87 · Online play is a separate milestone

*S 14.2-14.7, E.7-E.11*

Borrow the authority and visibility safeguards immediately. Treat asynchronous matches, ratings, leaderboards and a weekly event as later products requiring their own tests.

| Concern | Current requirement | Later proof |
| --- | --- | --- |
| Visibility | Only revealed cells, filtered units and public standings reach the client. | Compare four distinct player views across a shared turn. |
| Authority | Server validates types, costs, actions, turn limits and owner. | Use per-match membership, sequence and deadline validation. |
| Retries | Ignore duplicates. Bound request frequency and pending work. | Prove two workers cannot commit the same turn. |
| Timing | Turn-driven commands. No per-frame networked cursor or particle state. | Test timeout, reconnect, handoff and abandoned seats. |
| Fairness | No paid combat advantage, consumable summons or real-money currency. | Separate competitive settings, moderation and cosmetic policy review. |

### Dependencies and risks

Restrict server-only data to server state. The current generator and fixed seed are known, so filtering alone cannot guarantee an unpredictable competitive map. Before competition, move secret generation inputs server-side and test inference from public totals.

> **Scope check**
> Do not ship a multiplayer claim on the basis of a successful solo session. A future pilot needs permission, a separate version and external playtests with documented disconnect recovery.

<a id="p88"></a>

## 88 · Accessibility belongs in the build

*S 15.1 / U 15*

Give each key event at least two readable cues. A player should be able to finish a match without sound, fine dragging, rapid tapping or distinguishing one team by hue alone.

| Area | Proposed setting | Acceptance task |
| --- | --- | --- |
| Vision | Text at 100, 125 and 150 percent. High-contrast edges and team symbols. | Read the price, HP and level while a troop occupies a city. |
| Color | Patterned borders, asymmetric crests and optional palette variants. | Identify friend, rival, selection and legal movement in grayscale. |
| Motion | Effects off, no shake, instant camera option and steady highlights. | Play a full discovery and combat sequence without travel animation. |
| Audio | Master, UI, effects, ambience and music levels. Optional cue captions. | Follow first contact and turn readiness at zero volume. |
| Motor | Single-tap alternatives, edge pan, keyboard focus and rebindable commands. | Complete a move, undo a preview and choose a reward with one input method. |
| Cognition | Skippable prompts, no forced timer, history of important changes. | Explain a blocked summon without consulting the developer. |

### Language stress

Expand strings by 35 percent, mirror a test layout, check plurals, accents and a missing-symbol fallback. Keep board coordinates and turn values stable when text direction changes. Review culture-specific wording with a fluent reader before release.

> **Honesty rule**
> The existing effects toggle proves only one setting. Track proposed settings as untested until working controls and observed runtime behavior agree.

<a id="p89"></a>

## 89 · Translate the QA matrix, part one

*S 15.2 / QA-01 through QA-07*

Retain the source test’s risk even when its special ability is outside the campaign. Map each case to a Cloudmarch behavior that can fail. Keep excluded source features labeled separately.

| ID | Source concern | Cloudmarch assertion |
| --- | --- | --- |
| 01 | Low-HP capture near a foe | Occupation alone cannot transfer a permanent capital. Reject Capture. Keep ownership and revision. |
| 02 | Hidden unit acts immediately | After a successful train, Move and Attack both fail in that turn. No immediate infiltration action exists. |
| 03 | Break a peace agreement | A truce is bilateral. Reject early re-offer and attacks through expiry. No manual break or forced disband is implemented. |
| 04 | Reward unit on a blocked city | With a spare slot and occupied home, choose the first eligible neighboring tile. With none, retain the Guard choice and the alternative. |
| 05 | Negative population or lost connections | Connection loss is out of scope. With zero income and no stock in a test fixture, population cannot advance or reduce capacity. |
| 06 | Infiltrate a blocked city twice | Reject unsupported infiltration, then duplicate a real Train at the original revision. No partial extra occupant. |
| 07 | Multiple spawns and reward theft | Reject invented mass-spawn orders. For an accepted summon, assert exactly one ally, one debit and no rival treasury change. |

> **Test method**
> Build the smallest valid state for each case. Snapshot the relevant durable fields, submit once, repeat at the old revision and compare. Report a translated test as translated, never as an implemented source ability.

<a id="p90"></a>

## 90 · Translate the QA matrix, part two

*S 15.2 / QA-08 through QA-14*

Run these beside the arithmetic fixtures. A missing source feature is a scope decision. A bug in a supported adjacent rule is still a failure.

| ID | Source concern | Cloudmarch assertion |
| --- | --- | --- |
| 08 | Poison and healing | No status or recovery opcode exists. Reject a fabricated recovery without changing HP or spending an action. |
| 09 | Simultaneous score threshold | Finish the last End fully before sorting. For equal scores verify stable display and clear tie wording. |
| 10 | One HP into a wall | At 4x input expect 0 dealt, 9 returned. Repeat with the actual 3x city and the discriminating Swordsman check. |
| 11 | Reprice after city count changes | Inject cities = 2. Costs are 6, 8 and 10. Inspect and buy at the same prices. There is no Literacy discount. |
| 12 | Enemy behind clouds | No baseline zone-of-control rule. A hidden destination must fail without exposing its occupant. Compare two hidden arrangements. |
| 13 | Escape, embark and disembark | No move after attack. Fishing gates water. No ship conversion, upgraded naval unit or second attack is created. |
| 14 | An ineligible discovery reward | There is no random Explorer. Revisit revealed terrain and a met rival. Expect no repeated exploration points or contact payment. |

> **Pass criteria**
> Check server values and the player view. A refusal must not emit a purchase, defeat or contact sound. Flag a scope mismatch separately from a failed implementation.

<a id="p91"></a>

## 91 · Thirty-two prerequisite cases

*R5 / test specification*

Repeat each row for Sunward, Rainvale, Nightfin and Rosethorn. R means both research purchases, C means capital at level four or above, Q means the correct quest is complete.

| R | C | Q | Gate result | Reason |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | Block | All three missing. |
| 0 | 0 | 1 | Block | Research and capital missing. |
| 0 | 1 | 0 | Block | Research and quest missing. |
| 0 | 1 | 1 | Block | Bond can still be missing after a quest. |
| 1 | 0 | 0 | Block | Capital and quest missing. |
| 1 | 0 | 1 | Block | Capital missing. |
| 1 | 1 | 0 | Block | Quest missing. |
| 1 | 1 | 1 | Eligible | Run the independent purchase checks. |

### Purchase boundary tests

Expect four gate successes across 32 cases. For each success vary 9 versus 10 stars, a full versus spare slot, free versus surrounded home, turn 29 versus 30, pending reward and spent status. On a failed purchase assert all durable fields unchanged.

### Quest negatives

Kill the Phoenix carrier, detour after the forest, repeat one dry bank and interrupt the vigil. Permit a legal recovery. Recheck private progression after returning to the title.

> **Suite status**
> These are required tests for future functionality. Keep them separate from the currently passing Realm tests. Log fixture setup, exact branch and mismatch fields for each failure.

<a id="p92"></a>

## 92 · Five runs on the final build

*R6 / prior test requirement*

Use five independent Roblox Studio Play sessions on one final place digest. Exercise the visible interface in every run. A simulator is useful for shape and layout. Record actual phone measurements separately.

| Run | Window and purpose | Minimum observed sequence |
| --- | --- | --- |
| 01 | 1280 x 720 desktop | New Game, read 545, select Warrior 47, move to 48, see 54 discovered and 570 points. Toggle both zooms, then End. |
| 02 | 844 x 390 landscape | Pan, tap Saffron, check 2/2, grow, claim a reward, research Riding, recruit a Rider when eligible and move it on a later turn. |
| 03 | 390 x 844 portrait | Inspect all five research arms. Buy Lore and Bond legally. Check quest progress, a forced choice, settings and resume after rotation. |
| 04 | Desktop, mythology | Run the desert return. Try a blocked summon, then pay once. Act next turn. Check combat, contact, defeat and spent state. Toggle motion and sound. |
| 05 | Second layout, full game | Finish 30 rounds, observe rival decisions, reconcile score, inspect results and restart. Exercise a fallback and repeated camera changes. |

### Evidence rules

An early victory deserves a separate record. Repeat the long run to cover turn 30. Label controlled scenarios for rare states. If the build changes, repeat the qualifying set against the new digest.

> **Required fields**
> Record date, build, run number, actual input, device, viewport, expected and observed results, screenshots, console output and verdict. Missing evidence is UNTESTED.

<a id="p93"></a>

## 93 · A measured baseline replay

*Local source verification / seed 1429*

The companion probe ran the current Realm module with no human movement, no purchases and choice two for every reward. The following rows are sampled after any reward and before End. Compare this rules trace with the separate Studio runs in the kit.

![A measured baseline replay, page 93](Figures/93-trace.png)

| Turn | Stars | Food | Level | Units | Score |
| --- | --- | --- | --- | --- | --- |
| 1 | 7 | 3 | 1 | 2 | 545 |
| 3 | 11 | 8 | 2 | 2 | 595 |
| 5 | 47 | 8 | 2 | 2 | 635 |
| 8 | 75 | 8 | 3 | 0 | 680 |
| 10 | 85 | 8 | 4 | 0 | 720 |
| 21 | 193 | 21 | 6 | 0 | 820 |
| 30 | 283 | 28 | 7 | 0 | 880 |

### After the final End

At revision 36 the four scores in team order were 885, 4,265, 4,190 and 4,155. This harness begins with Realm.new at revision zero. A live New has its own initial revision.

### Studio comparison

A second route moved 47 to 48, then ended turns and chose the second reward six times. Sunward finished fourth with 910 points. Play again reset the score to 545, stars to 7 and food to 3.

> **Interpretation**
> A player can accumulate stars while losing every mobile unit. Make the empty-army recovery path prominent. Do not rebalance the game from a single passive run.

<a id="p94"></a>

## 94 · Measure what a player understood

*S 15.3-15.5 / U 15*

For internal tests, use a local session key, build, relative time, turn and revision. Avoid account identifiers and free-form player content. Keep private coordinates and hidden rival progress out of client diagnostics.

| Event | Additional fields | Design question |
| --- | --- | --- |
| game_start | mode, viewport, rules version | Which build did the player see? |
| selection | source, role, miss reason | Can people select a model? |
| order_result | kind, accepted, reason, latency | Which command fails most? |
| combat_resolved | forecast, actual HP change, cover | Can a player trust the card? |
| city_levelup | level, choice, elapsed time | Is the decision understandable? |
| tech_researched | node, paid cost, prior balance | Can the price be predicted? |
| myth_step | own quest, condition, blocked reason | Where does progress stall? |
| match_end | cause, round, score categories | Can the result be explained? |

### After twenty minutes

Ask what the player was trying to do, which attack surprised them, when they had to wait, which action seemed unavailable and what they would try next. Link each answer to an observed action. Keep sessions anonymous and voluntary.

> **Dependencies and risks**
> A script cannot measure comprehension. A silent player may be stuck. A success event can hide repeated missed taps. Pair recordings or notes with observed behavior and keep untested audiences visible.

<a id="p95"></a>

## 95 · Milestones R0 to R3

*S E.10 / campaign roadmap*

These codes are scoped to Tribes of Cloudmarch. Historical naval R labels and the earlier M0-M5 plan do not establish completion. Keep the original gameplay rules frozen through R4.

| Milestone | Instructions for this session | Exit evidence |
| --- | --- | --- |
| R0 / Audit | Read pages 3-8, 20-24, 61 and 81-85. Locate the place. Inventory 16 library keys. Run baseline checks and capture the opening. | Correct route, digest, passing totals, asset trace, performance samples and an explicit gap list. |
| R1 / Saffron | Use pages 16-19, 44, 53-56, 61-64 and 71. Ship one capital, Warrior, Rider, terrain edge and playable move with UI and sound. | Matching Studio and Blender views. One accepted move and rejection. Actual Rider geometry. Prove fallback separately. |
| R2 / Four identities | Use pages 43-47, 53-60 and 65. Complete four capitals, four Warriors and four Riders. Compare district sound palettes. | Twelve studies at two zooms. Identity review, verified design links or a clearly blocked remote step. |
| R3 / Library | Use pages 29, 33 and 61-70. Finish the troop and building matrices. Bind assets, motion and surface sounds. | Reconcile all 52 entries, runtime keys and budgets. Verify the seven classes and five jobs for every faction. |

> **At every boundary**
> Run the existing and additive checks, rebuild when needed, verify the scoped change in Studio and append a short handoff. Record an unresolved gate before attempting dependent work.

<a id="p96"></a>

## 96 · Milestones R4 to R6

*S E.10-E.11 / campaign roadmap*

Build the presentation before enabling the new rule set. Keep all fixtures reproducible. Never confuse a staging scene with a playable purchase.

| Milestone | Instructions for this session | Exit evidence |
| --- | --- | --- |
| R4 / Living world | Use pages 23-25, 43-47, 50-52 and 67-80. Bind four resting and ceremonial guardians. Complete effects, ambience, original score and settings. | Growth, discovery, contact and resume work. Quiet and motion-off paths pass. No hidden cues. Report asset permissions. |
| R5 / Mythology | Use pages 26-49, 59, 81-83 and 89-91. Add the versioned myth mode, four field creatures, rival decisions and progression. | 32 gate cases, all payment edges, four real quest routes, rival success and refusal fixtures, combat and no second purchase. |
| R6 / Qualification | Use pages 84-94 and 97-100. Rebuild a clean candidate, profile it and run the five-session plan. | Single digest, results ledger, proof of each active tool path, accessibility, performance, scope and unresolved risks. |

### What comes later

The appendix’s saved matches, asynchronous opponents and live operations remain separate projects. Starting one requires a new scope and its own tests. Do not put them into the R6 completion claim.

> **Commit discipline**
> After each approved milestone, stage only the scoped files. Inspect the proposed remote range for unrelated commits. Follow current push authorization and verify the remote hash when a push is made.

<a id="p97"></a>

## 97 · Cross-domain review

*S 16.1-16.3 / U 16*

Use this review to locate gaps in the instructions before judging the build. Ratings below are editorial readiness for a first implementation on a five-point scale. They are not product completion scores.

| Domains | Readiness | Evidence needed to reach five |
| --- | --- | --- |
| 02 Identity / 03 Loop | 4 / 4 | Blind recognition and a recorded first-session timeline. |
| 04 Controls / 05 World | 4 / 4 | Physical taps and edge projections, plus hidden-neighbor comparisons. |
| 06 Combat / 07 Economy | 4 / 4 | Full preview parity and a live economy ledger including ally costs. |
| 08 AI / 09 Narrative | 3 / 3 | Natural rival summons and observed quest comprehension. |
| 10 Interface / 11 Art | 4 / 4 | Editable Figma variants compared with all real Studio assets. |
| 12 Audio / 13 Engine | 3 / 4 | Authorized runtime clips, measured mix and device traces. |
| 14 Online / 15 QA | 2 / 4 | Separate shared-play scope and five qualifying runs. |

### Five decisions for the director

Decide how early victory and equal scores should read. Confirm the current resource reserve remains useful. Choose the lowest supported physical device. Approve final summon prices after observing counterplay. Confirm the distribution rights for every external sound.

> **Consistency sweep**
> Trace every resource to a HUD value, every command to an input, every visible combat result to a forecast and cue, and every ability to a rejection test. Assign an owner and due milestone to each conflict.

<a id="p98"></a>

## 98 · A machine-readable handoff

*S 16.2 / U 16*

Use this valid JSON as a compact project header. Supply actual measurements separately. Never promote the proposed controls or budgets to observed results just because they appear in a configuration.

```json
{
  "schema": 2,
  "project_meta": {
    "title": "Tribes of Cloudmarch",
    "genre": "turn-based 4X",
    "camera": "angled 3D",
    "platforms": [
      "desktop",
      "touch"
    ],
    "session_minutes_target": 20
  },
  "baseline": {
    "seed": 1429,
    "size": [
      14,
      14
    ],
    "turns": 30,
    "opening": [
      545,
      7,
      3,
      49
    ],
    "homes": [
      46,
      151,
      144,
      53
    ]
  },
  "pillars": [
    "readability",
    "working fantasy",
    "local identity",
    "earned power"
  ],
  "core_verbs": [
    "explore",
    "research",
    "build",
    "train",
    "fight",
    "summon"
  ],
  "resources": [
    "stars",
    "food",
    "population",
    "capacity",
    "score"
  ],
  "entity_archetypes": [
    "troop",
    "capital",
    "guardian",
    "ally"
  ],
  "combat_formulas": {
    "hit": "round(4.5 * atk * A / (A+D))",
    "return_if_legal": "round(4.5 * def * D / (A+D))"
  },
  "proposal": {
    "required": [
      "research",
      "capital",
      "quest"
    ],
    "lore": 5,
    "bond": 6,
    "level": 4,
    "summon": 10,
    "max_per_tribe": 1,
    "allies": [
      "Emberwing",
      "Storm Drake",
      "Reef Warden",
      "Thornhart"
    ]
  },
  "technical_budgets": {
    "desktop_fps_target": 60,
    "mobile_fps_target": 30
  }
}
```

### Validation

Parse the exported JSON. Check the board dimensions, four unique homes, four unique field creatures and exactly three required progression flags. Assert that all eight possible prerequisite combinations are evaluated four times. Check that only four cases reach the separate purchasing test.

> **Preserve meaning**
> If a schema changes, add a version and migration note. Keep run results, player-facing copy and permissions in separate records so changing a test verdict never changes a gameplay constant.

<a id="p99"></a>

## 99 · Source and decision register

*Physical PDF page references*

Use these locations when an assumption changes. The printed folios in the long reference differ from physical file positions. Section numbers and physical pages are the lookup keys used here.

| Source | What it supplied |
| --- | --- |
| S / The Battle of Polytopia, 16-Domain Game Specification | 99 pages. Strategy and controls 8-26, world 27-32, combat 33-38, economy 39-46, opponents 47-51, narrative 52-55. |
| S / continued | UI 56-59, art 60-62, sound 63-65, architecture and online 66-72, QA 73-75, audit 76-79, data 80-87, Roblox 88-94, provenance and glossary 95-99. |
| U / Structured AI Prompt for Game Specification | 16 pages. Role and constraints, input states, numeric budgets, creative briefs, QA, JSON and sign-off format. |
| Project history | Frame inventory from the 77.5-second recording, Cloudmarch.md, archived Studio captures, earlier milestone and realism notes, Roundmarch master prompt and four-panel concept. |
| Local implementation | Realm, CloudServer, CloudClient, Vista, cloudkit.py, CloudKit and test sources. Cloudwatch v2 adds a separate client and audio module to the local place. |

[Audio objects  /  2D playback and routing](https://create.roblox.com/docs/audio/objects)

[ViewportFrame  /  Camera and lighting properties](https://create.roblox.com/docs/reference/engine/classes/ViewportFrame)

[EditableMesh  /  Runtime geometry reference](https://create.roblox.com/docs/reference/engine/classes/EditableMesh)

> **Source boundary**
> Use historic screenshots for comparison only. The opening, combat and replay probes establish local arithmetic. Reference analysis supplies design questions. Future implementation needs new Studio evidence.

<a id="p100"></a>

## 100 · Leave the next session a clear task

*S 16.4-16.5 / U 16*

Close the milestone with the smallest complete evidence package another developer could verify. This specification commissions work. It grants no release sign-off on a game build.

### Copy-ready closing instruction

Report the actual Tribes of Cloudmarch milestone and candidate digest. State what I can now see and play from Play > New Game. List changed files, verified Blender objects and Figma links, audio sources, missing permissions and active fallbacks. Give expected and observed results for every required check. State what failed and what remains untested. Finish with exactly one recommended next task.

| Reviewer | Accept only with | Current state |
| --- | --- | --- |
| Game direction | Identity, pace, scope and result rule | Pending |
| Systems | Deterministic tests, rival behavior and ledger | Pending |
| Art and UX | Live silhouettes, touch evidence and clear prompts | Pending |
| Audio | Source register, playback, loop and mute checks | Local mix tested. Release pending. |
| Engineering | Same-build sessions, profiling, privacy and rollback | Pending |

### Start here

In a new session attach this guide. Begin R0 with page 3, locate the tribal route and reproduce the opening. The first creative milestone is a playable Saffron scene with a genuine Rider model and a visible, audible move.

> **Final rule**
> Use PASS only with evidence. Use FAIL for an observed mismatch and UNTESTED for an unavailable test. A push requires a verified remote commit. Public release remains a separate decision.
