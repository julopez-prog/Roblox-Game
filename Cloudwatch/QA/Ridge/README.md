# Cloudmarch · Battlefield test record

[Place](../../Cloudwatch.rbxl) · [Studio observations](studio.json) · [Place inspection](binary.json) · [1,000-map run](sweep.json)

## How to play

Press F5. The camera stays above one island. Tap buildings to inspect them, tap a floating resource symbol to preview a delivery, or choose a soldier for movement and attacks. A confirmation precedes spending. A gold edge identifies the selected tile. Mira's yellow pointer moves from the worksite to its action and confirmation. Turn off guidance under Menu to play without prompts.

[Main battlefield](Screens/OneField.jpg) · [Resource pointer](Screens/DirectGuide.jpg) · [Woodcutters](Screens/Woodcutters.jpg) · [Hunting](Screens/Hunting.jpg) · [Market](Screens/Market.jpg) · [Beacon](Screens/BeaconGuide.jpg) · [Ruined palace](Screens/PalaceRuin.jpg) · [Result](Screens/BattleResult.jpg)

## Connected Studio checks

A separate key in Cloudmarch_E2_Checks held the test campaign and settings. We used a test leaderboard scope and a fixed map seed of 9. We read the saved record directly with UseCache disabled and restarted Play between stages. Each stage also ran [features.luau](features.luau) on server fixtures with no writes to player records. Studio reports the five onboarding steps locally for this opted-in test.

| Run | Actions in Studio | Observed result |
| --- | --- | --- |
| 1 | Opt in, choose woodcutters, hire, dispatch and end turn | Revision 3. Six wood and eight gold |
| 2 | Load 3, move a warrior to the beacon and opt into ranking | Revision 4. Twelve gold, beacon held |
| 3 | Load 4, reinforce, collect gold, end turn, book Drill and four wood | Revision 9. Both orders pending |
| 4 | Simulate an hour away on the test record by adjusting lastOrderAt, reconnect, hold eight turns with shields, open the victory card | Revision 10 on return. Drill completed once. Storage filled to 8. Victory at 19. Score 11,400 |
| 5 | Load 19, name the settlement Vesper, choose crest 3, start the next island and call a Pikeman | Revision 23. Second island, one crown, crest 3 and four army entries |

The player model remained absent, automatic spawning stayed off and the default health bar was disabled. The saved victory contained two occupied walls and two destroyed facilities. The next session displayed both captured walls in red and used the burning wreck models for the destroyed sites. Test flags were cleared before saving.

## Other checks

- [1,000 generated maps](worlds.csv) passed the terrain and visibility checks. All signatures were distinct. No fallback maps or passive wins occurred. We checked all 20,000 building slots and 9,000 protected locations, including each palace, and 4,000 hold scenarios. Plot 13 is the reserved palace footprint.
- The scripted navigation tests exercised 100 guide and investment paths, 100 gestures, ten simulated controller routes and both visible and hidden command grids. The final controller fix prevents hidden buttons from taking focus.

- Clicked all eight field sites and the palace, selected a troop, checked world-space hit testing after zoom, opened the mine upgrade quote, and harvested a yak. Used food at the market, learned Forestry and completed a lumber hut on the hunted lot.
- The server fixtures cover insufficient stars, harvesting twice, healed HP, trading twice, spending, all eight siege targets, shields, reoccupation, five islands and replayed requests. Visual and avatar checks run separately on the client and server.
- The local audio probe sampled 6,296 rendered frames over 105 seconds. The music cursor wrapped twice. No stops, sustained playback stalls or missing island models were detected. All 71 AudioPlayers reported ready. A separate mute and restore test kept the same player running. Timing checks measure playback state, not acoustic quality on every device.
- The recovery probe detached the island and replaced the active camera. The island returned with zero measured camera drift. A separate loss run checked the ruined palace, market, woodcutters and walls. All 18 intact-to-wreck mappings rendered with fire. Reduced motion used steady embers.
- Studio's phone simulator covered [portrait](Screens/FieldPhone.jpg), [a portrait selection](Screens/TallCard.jpg) and [landscape](Screens/WideCard.jpg). We checked touch-sized targets against recorded input positions after accounting for simulator safe areas. No text clipping appeared on the sampled layouts. No physical handset or controller was used.
- The local Figma plugin mock created six frames and 80 text layers. It did not change an online team file. Blender generated the market, farm, wall, their ruins and two grass meshes in a separate background process.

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
