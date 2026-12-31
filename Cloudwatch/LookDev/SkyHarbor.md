# Cloudmarch • Sky Harbor

[Menu capture](../QA/Ridge/Screens/Horizon.jpg) · [Rank house](../QA/Ridge/Screens/LeagueHouse.jpg) · [Terrain contract](TwelveVillages.md)

## Route and state

Mira owns Islands 1 and 2. The acknowledged Island 2 victory opens Sky Harbor. The next session lands there if the save is on the Island 2 victory screen or Island 3 onward. Continue commits the existing Restart order once at the tutorial boundary. Revisions, deduplication, village stock and island progression remain under the campaign server. Before the tutorial finishes, pause guidance in Tasks to use Menu → Main menu. The game keeps one campaign and one temporary skirmish per player.

| Screen | Entry | Primary action | Return |
|---|---|---|---|
| Harbor | Campaign victory or main menu | New game selects the mode. Continue immediately resumes the island. | Back skips arrival |
| Campaign | Harbor rail | Island orders, overview, research or island route | Campaign Menu → Main menu |
| New game | Harbor rail | Dominion, Sandbox or Dominion practice | Back to harbor |
| Rules | Dominion or Sandbox | Cycle values and start match or join queue | Back to New game |
| World | Skirmish orders | Choose a region. Use Next troop or Keep to return. | Back to battlefield |
| Leagues | Crest and rating | Ranks, top ten or rewards | Back to harbor |
| Settings | Harbor rail | Motion, static scenery, quality, type, music and effects | Saves independently from combat |

## Entry score and motion

Use the existing live camera. The reference pose is a 39° lens with elevation 0.657 rad and azimuth 0.48 rad. Orbit center is the palace. Preserve negative space on the left for controls and near the bottom on tall screens. The cloud bank and court use the same models as the game. The source of truth is [Skyline.luau](../E2/Skyline.luau).

| Time from ready | Track | Interpolation |
|---:|---|---|
| 0–2250 ms | Approach from 23 studs through mist. Settle at max(65,109/aspect) studs on wide screens. | Remaining distance (1−t)³ |
| 120 ms | Masthead and divider | Start −28 px, 440 ms Quint Out. Text opacity 0→1 in 320 ms. |
| 383, 476, 569 ms | Continue, New game, Campaign | Same translation and opacity, 93 ms stagger |
| 680, 770 ms | Settings and Credits | Same easing |
| 860 ms | Location badge | Same easing. Rating uses live data as soon as available. |
| 0–12 s | Yaw ±0.089 rad over 12 s and pitch ±0.013 rad over 6 s | Sine with cursor follow 1−exp(−4Δt) |
| Every 2 s | Rotate beacon motes, welding sparks and wood dust | Reuse emitters, no additional creation on a beat |
| 10 s then every 24 s | Distant Aegis cue | Gain 0.19, deferred while a sheet is open |
| Continuously | Lantern shimmer, cloud bank ±0.58 studs | Lights at 6 rad/s, cloud transforms capped near 20 Hz |

On hover or selection use a 2.5 px mint rim, scale 1.016, gradient offset +0.22 with 140 and 170 ms Quint Out respectively. Down scales to 0.972. Disabled controls have muted type and no callback. Open sheets ease the camera 4.9% closer with a 7/s exponential. The in-focus radius tightens from 28 to 12. Campaign destinations except immediate Continue use a 260 ms dark veil and a 22% push. A skirmish swaps to its live lens as soon as the server returns rules. The closing shot never owns player state.

## Visual and audio handoff

| Token | Value and role |
|---|---|
| Slate | #1D3B49 → #091828, 94% opacity with #B88A50 bezel |
| Keys | #315164 → #142838 and #637E85 edge |
| Primary | #FFE19A → #D88B38, ink #261D1A |
| Text | #FFF4D9 paper, #B3CDDB detail, #86EDDD focus, #FFCF7C gilt |
| Type | Bodoni title, Gotham Bold labels and separate numeric fields |
| Direction | Existing 15.1 hour stage, global shadows, 2.35 brightness, specular scale 0.65 |
| Surface | Blender vertices X,Y,Z → engine X,Z,−Y. 4 studs per cell. Keep shared beveled rim. |
| Effects | Bloom threshold 1.28, intensity 0.12. Sun rays 0.042. Grade saturation +0.045, contrast +0.04. |

Use [Regalia.blend](../E2/Ridge/Regalia.blend) and [Biomes.blend](../E2/Ridge/Biomes.blend) as mesh and crest sources. Blender bakes silhouette and face tint. Rig groups in the scene are Harbour • Keep, Vapour, Court and Standards. Orbit and pointer motion are procedural. Do not bake camera animation into a static mesh. Preserve the native scene files. The offline [local Figma development plugin](../Interface/manifest.json) builds the three new boards from the exported model geometry. No online design file is required.

The runtime uses faceted normals, Roblox material response, sky-colored glass with glints, cloud meshes, mist emitters, highlights, and post effects. Dedicated planar render targets, HDRI sampling, PCSS tuning, per-material subsurface scattering, real volumetric clouds and AgX grading remain reference-render techniques. They are not custom shaders running in the place. See [M2](M2.md) for the Blender targets.

CloudAudio preloads AudioPlayers asynchronously and keeps the same playheads as screens change. The ceremony mix sets March to 0.48 and Sky to 1. Modal sheets multiply music by 0.62. A selection uses 0.72 gain, mechanical latch 0.86. Quay, gust and stream continue under the scene. Menu cues have a fixed mix. Existing world effects use camera distance. The asset library is unchanged. Public playback depends on the experience's asset permissions.

## Server and client contract

```luau
-- Server receives just the selected preset and options.
local rules = require(game.ReplicatedStorage.Fronts)
local r = assert(rules.rules("Dominion", {Opponents="PvP",Size=60}))
local model = rules.new(r, 371)
local playerOne = rules.view(model, 1)
-- Only the server holds the unrevealed map. Pass the individual view over the remote.
assert(#playerOne.villages == 12 and r.Size == 60)
```

The [controller](../E2/Compass.luau) owns one Skyport ScreenGui per session. While active, suspend the campaign camera, pointer handlers and keyboard handlers. Native buttons use Activated for mouse, touch and gamepad. Tab and directional keys cycle focus. B and Backspace return. Space skips arrival. Disconnect listeners, release pooled instances and destroy lens effects at exit. UI uses CoreUISafeInsets, minimum logical width 374 and a portrait rail below the scene.

- Reduced motion suppresses parallax, approach, pulses, hover scaling and camera push. Static freezes background motion. Low graphics suppresses menu rays and expensive field details, and caps maximum zoom-out.
- The nominal desktop, phone and console target is 60 FPS, or 16.67 ms. Reserve up to 2 ms CPU for UI and camera and 4 ms for streaming during steady play. These are targets. Only the desktop Studio sample has been measured.
- [HarbourService](../E2/HarbourService.luau) matches same-server peers. Validate mode, rules, player, match ID, active turn and revision before mutation. Explicit concession or disconnect counts as defeat. A ranked duel has 75 rounds and 60 s per turn. A timed-out turn passes. The last remaining faction wins immediately.
- Dominion ranked victory grants 40, defeat costs 20 above Driftwood and a tie grants zero. Driftwood protects losses. Bonuses apply to the tier at entry to settlement. Record the match ID in the profile before refreshing the ordered score index. The ledger retains the latest 100 receipts. Repeated settlement of a retained receipt never duplicates the payout.
- Season length is 90 days in UTC epoch buckets. At rollover keep 75% up to 3,200. A Mythos peak grants one laurel. Reward amounts are league inventory, separate from island balances and competitive starting stock. No purchases or client-provided rating changes.

| Rating | Crest | Division and unlock |
|---:|---|---|
| 0–399 | Driftwood | III → II → I, pennant and protection |
| 400–799 | Bronze | III → II → I, +5% gold and wood |
| 800–1,399 | Slate | III → II → I, market and harbor trim |
| 1,400–1,999 | Sunbrass | III → II → I, +10% gold and gilt roof |
| 2,000–2,599 | Prism | III → II → I, crystal beam and extra motes |
| 2,600–3,199 | Vanguard | III → II → I, outpost crest and seasonal crate counter |
| 3,200–3,999 | Sovereign | III → II → I, animated banner and global honors |
| 4,000+ | Mythos | Top 500 only, haloed monument and reset laurel |

The ordered index includes all duel players so comparisons work before Sovereign. Ranks are read in pages of 100 up to 500, cached for 60 seconds, with the top ten shown. A score of 4,000 outside the confirmed top 500 retains Sovereign I. Cosmetics appear in the menu's home diorama. The island battlefield uses its existing architecture.
