# Crown Passage • Studio test record

Open [Cloudwatch.rbxl](../../Cloudwatch.rbxl) with Studio Play. The standalone file uses session saves. Five plays in a separate cloud-connected Studio window used the same 15 campaign sources with a private test namespace, seed 9 and no production player keys. Trial flags were removed before saving. No live release.

## Five connected Studio plays

| Play | What I exercised | What I verified |
| --- | --- | --- |
| 1 | Hired a lumberjack, gathered, ended the turn | The first delivery showed 2 → 6 wood in 12.711 s from client initialization. Uncached reads showed 8 gold, 6 wood and the worker at revision 3. |
| 2 | Rejoined, moved the warrior to the beacon and enabled ranked play | Loaded revision 3. The standard and 12 gold persisted at revision 4. Ranked play had been off. |
| 3 | Rejoined, hired archers, collected pit gold, ordered Drill and another gathering trip | The cart returned 4 gold. The server stored both jobs at revision 9. I moved only the QA save's last order time back 3,601 seconds. |
| 4 | Rejoined, checked offline progress, shielded on rounds 6–8 and opened the leaderboard and Codex | The caravan filled the last two storage slots and completed Drill. Turn 3 and 14 HP were unchanged. Victory persisted at revision 19. The test ladder returned 11,400 points. |
| 5 | Rejoined at victory, chose Orchid, advanced to Ember Steps, hired a Pikeman and secured the second keep | Village supplies persisted. The Pikeman cost 4 gold. Two crowns and 18 gold persisted at revision 35. Music mute, effects, ambience, reduced motion, contrast, local timing and the drawer were exercised. |

[Recorded values](studio.json) · [First island](Screens/Campaign.jpg) · [Ember Steps](Screens/Ember.jpg) · [Victory](Screens/Outcome.jpg) · [Codex](Screens/Codex.jpg)

## Feature checks

- [features.luau](features.luau) ran inside Studio on disposable in-memory states. All five reinforcements and bosses, 11 study unlocks, production bonuses, duplicate commands, beacon reward replay, siege rules, locked and earned standards, five victories and ascension passed. Later islands have module coverage. Only islands one and two were finished using the actual player controls.
- [Map sweep](sweep.json) covered 1,000 distinct first-island seeds with 0 fallback maps. End-only play lost all 1,000. A scripted beacon and shield strategy won 4,000/4,000 defenses with all bridges open or one bridge closed. This tests a known solution. It does not measure real player win rates. [Progression](progress.mjs) passed ten campaigns, 50 island wins, old-save selection and the offline timer. The input harness uses synthetic signals.
- The desktop run measured 1,525 audio samples over 102 seconds, two loop boundaries, one March start, two simultaneous effects, no observed stops or stalls. In play 5 the muted cursor advanced from 19.36 to 23.91 seconds across unmute without restarting. The local mixer uses three aligned tracks, five ambience loops and pooled one-shots. Saturated pools suppress a new cue instead of interrupting an existing tail. [Decoded loop checks](seams.json) cover each repeat boundary. The measurements do not certify every speaker, network or frame stall.
- All 46 players loaded on the test computer. The Flow tracks are local files installed by [SetupCloudwatch.ps1](../../SetupCloudwatch.ps1). Public clients still need permitted asset IDs per cue on ReplicatedStorage.CloudAudio. No live audio was uploaded.
- The Blender source has 15 new miniatures. The compressed in-place atlas matches the combined exports, including the eight original Aster models. The local [Figma kit](../../Interface/README.md) uses the runtime palette and geometry. SVG previews were inspected and the Figma importer ran against a local mock. No remote document was changed.
- The simulated [iPhone portrait](Screens/Phone.jpg) and [landscape](Screens/Landscape.jpg) layouts showed no TextFits failures in the recorded views. The first rapid multi-click simulation outran the confirmation. With paced inputs the first delivery and [route](Screens/Lroute.jpg) worked. [Portrait route](Screens/PhoneEnd.jpg) scrolls on small screens. Studio device settings were restored. A few connected captures initially showed labels without the 3D island. Later captures of the Codex, Ember Steps and victory showed the meshes. Cause unresolved.

## Reproduce

Run from the repository root with Node and luau-web installed. Python verification uses zstandard, Pillow, NumPy, soundfile, FFmpeg and ffprobe.

```sh
node Cloudwatch/QA/Campaign/check.mjs
node Cloudwatch/QA/Campaign/progress.mjs
node Cloudwatch/QA/Redesign/input.mjs
node Cloudwatch/Interface/check.cjs
python Cloudwatch/QA/Campaign/audio.py
python Cloudwatch/QA/Campaign/verify.py
```

[Binary verification](binary.json) checks the saved place, 39 direct source matches including the campaign modules, the remaining legacy baseline, atlas triangles, captures, recorded save assertions and all 39 decoded Ogg files. The checks on studio.json validate previously observed results. They do not start a new Studio play.

## Release boundaries

The base campaign, research, heraldry, weekly ranking, offline jobs, collection list and music changes are in this build. There is still work on biome-specific production and hazards, additional building tiers, animated Mythos and Codex rewards, weather and construction effects, shareable victory postcards and social features. Timings are local and no live analytics funnel was deployed. Physical phones and controllers, extended performance tests, public asset permissions and human playtesting remain release checks. No monetization or E3 work was started.
