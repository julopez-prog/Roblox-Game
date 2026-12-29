# Cloudmarch | Playtest report

Open **Tidewatch.rbxlx** in Roblox Studio. Select **Play** and **New Game**. Pick an orange Warrior's nameplate, then a blue dot. Drag empty terrain to pan. Tap a red target to attack after moving. The **Map** control toggles the overview. Tap **Saffron** to recruit or an owned field to build. Use **Menu → Title screen** to suspend a campaign and **Resume Game** to continue in the same server session. The naval game is under **Play Tidewatch**. Stop and restart Play to return from naval mode.

## Reference review

All 2,325 frames of the supplied 77.5-second recording were decoded in order. The per-frame log records RGB differences and bright, dark and green pixel counts at 160 × 90. I inspected representative frames and transitions visually and used the supplied feature inventory for rules that the video could not establish. Approximate transition windows use zero-based frame indices.

| Frames | Observed feature | Implementation |
|---|---|---|
| 0–82 | Unit card and unexplored board | Diamond projection, persistent clouds, health markers |
| 83–347 | Radial menu | Five branches, detail panel, technology states |
| 728–804 | Rankings | Four rows, contact rewards, highlighted player |
| 830–878 | Title | 3D diorama, campaign controls and utility buttons |
| 1575–1784 | Research interaction | Cost, requirements, research feedback |
| 2101–2225 | Growth choice | Two cards and a blocking reward decision |

[Open the six Figma panels](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=9-3). The vector source in Cloudmarch.svg uses outlined lettering. The design board is a visual reference. The interactive UI runs in Luau.

## Acceptance checks

| # | Result | Evidence |
|---|---|---|
| 1 | PASS | The title launched a new match. Help and the multiplayer information panel opened. Returning to the title and resuming restored the campaign. |
| 2 | PASS | The HUD started at 545 points, 7 stars (+2), 3 food (+1), turn 1/30. The timer paused for AI. |
| 3 | PASS | 49 of 196 tiles started revealed. Moving from 47 to 48 added five visible tiles and 25 points. Cloud removal uses a 0.42 s fade. |
| 4 | PASS | Unit47 opened the stat card and white tile highlight. Move48 worked. Tests rejected occupied, distant, hostile and already-used moves. |
| 5 | PASS | Next Turn showed the rotating indicator, AI status and paused clock. Three deterministic rivals acted and the turn advanced. |
| 6 | PASS | Saffron showed 2/2 and MAX. After growth, a Warrior cost two stars and took the third slot. |
| 7 | PASS | Two turns triggered the level-two choice. Separate runs tested stars and food. The city plate reached ×2. |
| 8 | PASS | Climbing cost five, turned green and left two stars. The suite bought all 15 technologies and checked costs with one and two cities. |
| 9 | PASS | Rankings hid three names before contact. All three contacts registered during the automated game. Repeated contact gave no additional stars. |
| 10 | PASS | A Studio client bot submitted End and Reward through the live remote. The HUD completed turn 30, showed the results and restarted at turn 1. The rules suite also replayed two complete matches. |
| 11 | PASS | Studio simulator captures covered 1280×720, 844×390 and 390×844. Final exact-size HUD tests checked 20 visible objects at each size after selecting a Warrior. No overlaps or clipping. The research panel fit in all three. |
| 12 | PASS | Run `node check.mjs` after `npm ci`. Tidewatch passed 24, naval M2 passed 79 and Cloudmarch passed 80. The Studio server separately returned 80 for RealmTests. |

## Scope and decisions

- One human and three computer players each have one permanent city. There are no neutral villages. Defeating every rival army before the next recruitment phase ends the match early. Otherwise ranking uses score after 30 rounds.
- Seed 1429. Eight-way movement and range use Chebyshev distance. Every city has one base star plus its level and one food income. Hunting unlocks the lumber hut because the 15-node brief has no separate Forestry node. Strategy offers a three-round truce.
- Multiplayer is informational. High scores and resume are session-only. No paid services, cloud saves or weekend event. Simulator QA covers the listed layouts and sampled scenes. A physical touchscreen and every late-game arrangement have not been tested.
- Blender supplies 16 models. Vista reuses meshes within a bounded budget and assembles other silhouettes from the same shapes with native parts. The fallback simplifies faceted details. Cloudmarch is silent. Tidewatch retains its existing audio.
- The old naval board in Edit mode remains a static preview. The script-generated Cloudmarch title appears in Play. No public Roblox deployment was made.
