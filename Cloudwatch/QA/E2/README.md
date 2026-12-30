# E2 test record

**Result** — The three village economy gates on page 143 of the expansion guide passed. The saved Roblox project is Team Create version 13. The standalone file has SHA-256 `12bd869113aabf92f9e4842a1e091324b1c7ff142c274b1ca8104e0863ceae43`. No public release was made.

[Actual Studio results](results.json) · [Place and image checks](binary.json) · [Rules test](../../E2/StudioChecks.luau)

## Five connected Studio Play sessions

Each numbered run started a new server. These tests used real Roblox DataStore requests in Cloudmarch_E2_Checks, with separate Home and Reach keys. A Studio-only test setting fixed the first three search draws at 0.90, above the normal 0.15 hit threshold. Server reads used DataStoreGetOptions with UseCache disabled. The release has both test attributes cleared.

| Run | What happened | Confirmed result |
| --- | --- | --- |
| [1](E2-01.jpg) | Opened Guided island, hired the lumberjack, ordered wood, ended the turn and tapped the beacon through the board. | Revision 4 persisted with 6 wood, 12 gold and the warrior at the beacon. Mira used Blender geometry. All 17 audio players reported ready. |
| [2](E2-02.jpg) | Resumed at revision 4, collected gold, studied Drill and returned to the keep. Recruited archers and attacked both tribes. | Both rivals struck for 8 total. Tension reached 0.27. Both enemies fell and the [victory](E2-Win.jpg) saved at revision 18 with 2 keep HP. |
| [3](E2-03.jpg) | Opened independent Saffron, spent 6 of 12 gold on Tools, then paid for two searches. | Tools learned locally. Two misses saved at revision 6 with 2 gold, no Mythos and no change to Reach. |
| [4](E2-04.jpg) | Rejoined and completed the third search. Used the same server remote to collect and salvage. Tested a blocked doorway, then confirmed an accessible storehouse through the UI. | Exactly one Mythos. Construction persisted at revision 15, with 4 gold and 6 wood reserved. |
| 5 | Resumed the queue, confirmed cancellation, replayed the same ID, changed its payload and submitted an outdated turn. | Exactly 4 gold and 6 wood returned. Replay returned the old receipt. Conflict and stale order failed. Another uncached read showed revision 16 and one Mythos. |

After clearing the test settings, another connected Play session loaded the ordinary Studio slot. Independent uncached reads still showed Reach revision 18 and Home revision 16. No test progress was copied to a player's ordinary slot. The only change from version 12 to 13 removed one trailing space in Islands. Both copies passed the final source check. The rules suite passed again and the final local launch reached Mira’s first order.

## Local file and visual checks

- A minimized connected Studio window caused a stale or empty viewport capture. Repeated the placement and [refund preview](E2-05.jpg) in the visible local window. Checked the [forge in portrait](E2-Phone.jpg) and [landscape](E2-Landscape.jpg) with the iPhone 17 Pro simulator. The final HUD reads the Roblox top inset. The phone tests were simulated.
- Rechecked Mira's lesson in [portrait](E2-MobileTrain.jpg) and [landscape](E2-MobileDefense.jpg). Left the gate unguarded until [defeat](E2-Defeat.jpg), then restarted. Ran a separate shield-only defense and survived turn eight with 6 keep HP and no kills.
- Ran production orders through the actual village RemoteFunction to build the [industrial district](E2-Industry.jpg), smelt metal and complete the [observatory](E2-Finished.jpg). The three new models reported Blender geometry on the client.
- The initial local audio probe required CloudAudio again from the command context, creating an extra mixer. Discarded that probe and restarted. With a single live mixer, Music and SFX toggled off, Court stayed at 0.44 and March restored to 0.52. Selection and reward gains reached 0.84. These are playback checks from Studio, without a listening assessment.
- Reopened [the title](E2-Title.jpg) in Play after saving. The standalone file is session-only. All persistent save tests used the connected project.
- Desktop actions used Studio mouse input. Extended setup, duplicate request and state checks used Studio Luau. This evidence covers the named scenarios and does not establish real-device performance or production multiplayer behavior.

## Reproduce the rules and file checks

Run the contents of [StudioChecks.luau](../../E2/StudioChecks.luau) in Studio Edit. It clones rule modules, uses local fixtures, and never writes to a player record. The run accepted 146 legal orders and rejected 14 invalid orders. It covers the two openings, staged refunds, first Mythos, research costs, industry, adjacency, E1 conversion, victory and defeat.

Run `python Cloudwatch/QA/E2/verify.py` with zstandard and Pillow installed from a full checkout. It reads the saved binary, compares the changed scripts to source, checks 42 pre-existing scripts against the E1 baseline, decodes the captures and validates the exported triangle counts. The ZIP contains the Cloudwatch subtree. Historical root-level sources are in the full checkout.
