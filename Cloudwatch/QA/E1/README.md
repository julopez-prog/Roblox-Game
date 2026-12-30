# E1 Studio verification

Base revision 9d67d0dac7cbdd7a8102ee13f2f77159329300da. [Original title](Baseline.jpg) and [Sunward movement](BaselineMove.jpg) were captured before implementation. The five checks below were independent Play starts in the connected Cloudmarch place. A sixth used the saved local file. The QA profile was cleared from the build before both saves. No live player records were used.

| Run | Path | Verified result |
| --- | --- | --- |
| [1](E1-01.jpg) | Fresh village, tap Palace, cancel hire, hire, tap grove, gather, end | Cancel kept revision 0. The server stored 8 gold, 6 wood and 4 at the pit. |
| [2](E1-02.jpg) | Rejoin, retry hire, collect, end, preview, cancel, confirm storage | The original receipt returned. Altered payload and stale request failed. The delivery raised local gold to 12 before the next payout. One reservation left 8 gold and 0 wood. |
| [3](E1-03.jpg) | Resume construction, replay purchase, gather, end | No second charge. Turn 4 opened with 8 home gold, 8 at the pit, 4 of 24 wood, 2 stone, one worker and a storehouse. |
| [4](E1-04.jpg) | Resume, history, audio, [landscape](E1-04L.jpg) and portrait forecast | All 17 referenced AudioPlayers ready. Mute and restore changed audio gains. The four new mesh types and 32 cloud models loaded. Stand and retreat kept revision 8. |
| [5](E1-05.jpg) | Separate village, opening via the same player remote, mine upgrade through HUD, Classic R4 | Pit advanced from 4 to 8 during construction and 14 the next turn. R4 opened with a single HUD. |
| 6 | Local Cloudwatch.rbxl, select, hire, gather, end | Session-only label and correct turn-two balance. |

[Recorded outputs and uncached reads](results.json) include revision assertions and normalized source checksums. Studio initially rejected a DataStore probe in Edit. Its Play server successfully wrote, read without cache and removed a standalone probe. The milestone used isolated Studio keys and checked the results with uncached server reads. The simulator required compensating for its top inset in the automation coordinates. No such compensation is applied by the game. Device testing used Studio simulation, not physical hardware.

[Additional checks](../../E1/StudioChecks.luau) passed for malformed orders, unknown schema, excess cargo, bounded receipt history, idempotent retries, salvage and mine timing. The Studio output showed no game errors during these six runs. Version 7 was saved to Roblox without a public release.
