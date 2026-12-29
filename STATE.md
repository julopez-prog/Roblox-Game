# Tidewatch • M1 checkpoint

**Single-Board Sandbox is complete and frozen at [93f5927](https://github.com/julopez-prog/Roblox-Game/commit/93f5927).** This is the gameplay baseline. This session changed only STATE.md and M1.md. Use `git rev-parse --short HEAD` for the latest documentation revision. M2 has not started.

One player commands three mint ships against three coral AI ships on a 16×16 board (seed 782). Sail up to three orthogonal steps, preview and confirm fire, or light a beacon after starting the turn there. Enemy control stops movement. High tides close reefs on even turns. Control the most of three beacons after turn 30, with surviving HP breaking ties. Sprint can end early after holding at least two beacons through three consecutive high tides.

[Run and play](README.md) · [M1 contracts and test procedure](M1.md) · [Roblox Game HUD in Figma](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game). Use only the verified university workspace for designs.

## Verification

| Run | Evidence |
| --- | --- |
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
