# Cloudmarch campaign

The default Play entry is Cloudmarch. The naval campaign remains accessible from its title. See [Cloudmarch.md](Cloudmarch.md) for the acceptance matrix, seed 1429, assumptions and limitations. Realm owns the rules, CloudServer validates revisions and keeps sessions, and CloudClient draws the HUD and board using Vista and CloudKit. Studio passed 80 RealmTests. The earlier naval M2 integration remains separate.

# Tidewatch • Sunlit coast and M2 Session A

Parent commit 877ae8d. Use `git rev-parse --short HEAD` for the current revision. See [M2 design and contract](M2.md) and the [play guide](README.md).

**Playable now.** Seed 782, three beacons, six ships, coral AI, 30 turns or Sprint. The rebuilt Tidewatch.rbxlx uses Coast, Daylight and GraphicsQuality at runtime. Chart reuses ship models and 25 order markers. Helm caches action options per server revision. The static Edit preview is historical. TideRules, Voyage and HarborServer still use the M1 contracts.

**Economy Session A.** Charts and Admiralty implement an isolated version 2 fixture with 2 home ports, 2 outposts, 18 salvage sites, 15 research choices, training, fleet upgrades, rewards, repair, combat, promotion and a score ledger. D-01 uses the Appendix D line items totaling 8,150. Keep the printed example as its own test. Next work is Session B, including an economy-aware AI, remote operations and panels, then Session C verification. The M2 exit gate is open.

**Build.** Chart.luau, Helm.luau, GraphicsQuality.luau, Coast.luau, Daylight.luau, Admiralty.luau, Charts.luau, M2Tests.luau, check.mjs, build.mjs, Tidewatch.rbxlx, M2.md, README.md and STATE.md.

One player commands three mint ships against three coral AI ships on a 16×16 board (seed 782). Sail up to three orthogonal steps, preview and confirm fire, or light a beacon after starting the turn there. Enemy control stops movement. High tides close reefs on even turns. Control the most of three beacons after turn 30, with surviving HP breaking ties. Sprint can end early after holding at least two beacons through three consecutive high tides.

[Run and play](README.md) · [M1 contracts and test procedure](M1.md) · [Roblox Game HUD in Figma](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game). Use only the verified university workspace for designs.

## Verification

| Run | Evidence |
| --- | --- |
| Sunlit coast | Desktop high and simulated iPhone 16 Pro landscape low completed 30 HUD turns with all 30 revision checkpoints matching. Defeat at revision 116 on both. Desktop run preceded the final flag, wake and crown animation pass. A separate final Studio VerifyClient run matched 39 sails, 4 fires and 5 captures at turn 30 with no mismatches. |
| Session A | Node and Studio each passed 24 M1 checks and 79 additional checks, including six M1 AI scenarios. Node uses a terrain snapshot. Studio runs Random.new(782). All 13 embedded scripts matched disk after newline normalization. |
| Limits | 244 descendants at initial high quality and 229 on low. No frame rate benchmark, physical phone, medium viewport or published server validation. Simulator used the iPhone 16 Pro preset. The final M2 844 × 390 ledger gate is pending. |
| M1.1 desktop HUD | Studio mouse clicks drove 30 turns using fleet cards, tile buttons, combat confirmation and End Turn. All 30 turn and revision checkpoints matched. Final Defeat at revision 116. Checked replay, mode toggle, help and match report. Separate clicks tested badges, hulls, lighting and 5 damage each way in combat. |
| M1.1 simulated iPhone 16 Pro landscape | Selected Osprey, sailed to M12, ended turn and lit it for Mint using the HUD. Also tested compact zoom and beacon planning. No physical phone test. |
| M1.1 rule regression | Node and Studio 24/24. Fresh VerifyClient runs before and after matched 39 sails, 4 fires, 5 lights, 116 revisions, Defeat at turn 30, zero mismatches in compared fields. |
| Frozen Place1 baseline | Node and Studio passed 24/24. Desktop and simulated iPhone 16 Pro landscape each ended in Defeat on turn 30 with 39 sails, 4 fires, 5 captures, 116 revisions and 0 mismatches in compared fields. |
| Earlier manual checks | Desktop replay and capture, simulated phone selection and movement, title art and nonzero audio peak on both layouts, desktop mute and unmute. Desktop and Phone HUD frames verified side by side in Figma. |
| Documentation review | Node, Place1 server and standalone Studio server passed 24/24. A fresh Tidewatch.rbxlx run matched the baseline above. Separate remote checks verified result lock, restart, turn-one mode change and turn-two mode rejection. The active Place1 match was left in progress. |

## Open gaps

| ID | Scope and next decision |
| --- | --- |
| M1-G01 | Full board sent to client. Design visibility before fog or exploration. |
| M1-G02 | Procedural runtime terrain and foliage with native ship props. The Blender files remain separate studies. |
| M1-G03 | Six original AI scenarios now covered. Economy AI and tactics are pending. |
| M1-G04 | Local title art and bell. Run SetupStudio.ps1 once per Studio version. Publication requires approved Roblox asset IDs, a rebuild and retesting. |
| M1-G05 | Simulator only. Physical iOS and Android input, safe areas, orientation, audio and performance remain untested. |
| M1-G06 | Server memory only. Leaving discards the match. |
| M1-G07 | Helpers wired in the isolated version 2 engine. Player controls and remote integration pending. |
| M1-G08 | Resolved by D-01. Use 8,150 × 206% = 16,789. Both historical cases remain tested. |
| M1-G09 | Solo against AI only. No human opponents, lobbies or matchmaking. |
| M1-G10 | No rate limiting or comprehensive remote error handling. Public servers and concurrent players remain untested. |
| M1-G11 | No balance study. Bot outcomes alone cannot establish fairness. |
| M1-G12 | VerifyClient checks selected fields and three invalid calls. It bypasses HUD input and does not cover every payload or long-running session. |

Keep the 24 M1 checks and its recorded 30-turn fixture for all future work.
