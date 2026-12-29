# Tidewatch • M1.1 input and HUD checkpoint

**M1.1 updates controls and presentation on top of the [frozen M1 rules](https://github.com/julopez-prog/Roblox-Game/commit/93f5927).** Parent commit 0f76d47. Use `git rev-parse --short HEAD` for the current revision. M2 has not started.

Helm.luau now projects clickable ship and order buttons into HUD coordinates. The previous ray used viewport coordinates with inset-relative input, a 58-pixel vertical error in the desktop test. The fleet cards, 1–3 keys, beacon course preview, contextual action button, help, compact zoom and match report provide alternate controls. Rebuilt Tidewatch.rbxlx with node build.mjs. Updated README.md, M1.md and STATE.md. No server, rules, map or media changes. The open project during M1.1 testing was Tidewatch.rbxlx. Separate copies of Place1 need the new Helm to use these controls.

One player commands three mint ships against three coral AI ships on a 16×16 board (seed 782). Sail up to three orthogonal steps, preview and confirm fire, or light a beacon after starting the turn there. Enemy control stops movement. High tides close reefs on even turns. Control the most of three beacons after turn 30, with surviving HP breaking ties. Sprint can end early after holding at least two beacons through three consecutive high tides.

[Run and play](README.md) · [M1 contracts and test procedure](M1.md) · [Roblox Game HUD in Figma](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game). Use only the verified university workspace for designs.

## Verification

| Run | Evidence |
| --- | --- |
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
| M1-G02 | Native parts only. Blender files are separate studies. Regenerate the Studio snapshot if geometry changes. |
| M1-G03 | Basic AI. No dedicated AI unit tests, retreat or lookahead. |
| M1-G04 | Local title art and bell. Run SetupStudio.ps1 once per Studio version. Publication requires approved Roblox asset IDs, a rebuild and retesting. |
| M1-G05 | Simulator only. Physical iOS and Android input, safe areas, orientation, audio and performance remain untested. |
| M1-G06 | Server memory only. Leaving discards the match. |
| M1-G07 | Recovery, growth, research and score helpers are unwired. M1 generates no mud or buoys. |
| **M1-G08** | **First decision if M2 is authorized.** Appendix D line items yield 8,150 → 16,789 at 206%. The printed subtotal yields 8,550 → 17,613. Preserve both fixtures pending a decision. Neither determines M1 victory. |
| M1-G09 | Solo against AI only. No human opponents, lobbies or matchmaking. |
| M1-G10 | No rate limiting or comprehensive remote error handling. Public servers and concurrent players remain untested. |
| M1-G11 | No balance study. Bot outcomes alone cannot establish fairness. |
| M1-G12 | VerifyClient checks selected fields and three invalid calls. It bypasses HUD input and does not cover every payload or long-running session. |

Keep gameplay frozen. Record any authorized M1.1 fix here and preserve all 24 checks. Wait for an explicit M2 assignment.
