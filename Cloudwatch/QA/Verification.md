# Cloudwatch v2 verification

## Scope and candidate

The local Roblox Studio binary has SHA-256 `67c9cfc7111fa2cb92ea9e71361129f31e462fe3832f677e56a3c98ffa2da5f0`. It was saved using Studio’s local Save operation. Inspection of the on-disk binary recovered 35 scripts. CloudClient changed and CloudAudio was added. The other 33 scripts matched the backup after normalizing line endings and trailing whitespace. All seven tribal script sources matched the branch. See [source digests](parity.json).

## Studio observations

All six local clips loaded with the expected durations. Clicking the title Settings controls changed their labels and stopping music stopped Sky. The visible Warrior at tile 47 produced six move targets including 48. All five fresh-session checks used the same saved binary and the actual interface. At 48 the HUD showed 570 points, 7 stars, 3 food and 10/10 Warrior HP. Player-state checks used AudioPlayer playback state and event counts. The exported listening masters were also auditioned separately.

| Run | Test | Observed |
|---|---|---|
| 1 | Toggle audio off and back on. Play, select, move, end turns and choose Reward 2. | One Select, Step, Reveal and Reward. Food rose from 3 to 8 at turn 3. |
| 2 | Default mix after a fresh start | Music and ambience playing. One each of Select, Step and Reveal. |
| 3 | Effects audio disabled | All three effects suppressed. Music and ambience playing. |
| 4 | Ambience disabled | Rain stopped. Music and all three effects active. |
| 5 | Music disabled | Sky stopped. Ambience and all three effects active. |

A sixth Play session used the same opening move, then advanced through turn 30 with Reward 2 at turns 3, 6, 10, 15, 21 and 28. The automation issued another Next Turn click when the counter still showed 28. The next displayed turns were 29 and 30. Results showed Rainvale 4,250, Rosethorn 4,190, Nightfin 4,145 and Sunward 910. Play again reset the HUD to turn 1, 545 points, 7 stars and 3 food. No script errors appeared in the captured console output.

[Settings](CloudwatchSettings.jpeg) · [Move](CloudwatchMove.jpeg) · [Results](CloudwatchResults.jpeg)

## Rule checks

- Studio’s server-side RealmTests returned 80. The isolated Git branch ran the root check.mjs suites with 24, 79 and 80 checks. The separate authoring checkout also ran 65 realism checks. Those extra checks belong to local work outside this branch.
- [Rule probe](verify.mjs) ran the six reference combat cases plus an additional defense multiplier boundary, the discovery move, seven isolated quest path edges and a passive 30-turn replay. For those edge checks the unit was repositioned between steps. Full quest completion is future work.
- The passive run held position and chose the second reward at every opportunity. It finished at revision 36 with scores 885, 4,265, 4,190 and 4,155 in team order. [Probe output](rules.csv) is separate from the live route above.
- In the branch root after installing the locked dependencies, run `node check.mjs` and `node Cloudwatch/QA/verify.mjs .`. For binary comparison, install the Python zstandard package and run `python Cloudwatch/QA/parity.py .` from that same root. A local prepatch backup is optional. The ZIP includes a copy of the five unchanged sources in its project root.

## Art, document and sound

- Blender 5.3.1 rendered the original Cloudmarch scene twice with Cycles in background mode. Both images use rearranged copies for review. The library has 16 meshes and 2,308 triangles. See [geometry inventory](../Art/geometry.json). Guard and Swordsman still share geometry.
- The Figma connection was verified before reading the [six panels](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=9-3). The PNG is the design export. The SVG is the project reference. No remote design was changed. The food subtitle needs the correction described on page 53.
- Two independent PDF readers counted 100 pages. The layout pass rendered every page, verified titles, searched for missing glyphs and out-of-bounds or colliding text, checked 319 internal destinations and counted 116 bookmarks. Both attached MP3s matched the standalone previews. The editable guide contains 100 indexed sections. Public URLs may require an account.
- Sound generated the original instrumental and effects. First Light is a complete 48-second stereo sketch. Field Sounds presents selection, movement, reveal, reward and the 12-second neutral Rain bed at 0, 1, 3, 5.5 and 8 seconds. All versions decoded at 48 kHz stereo. [Audio metrics](audio.json) give duration in seconds, peak in dBFS and integrated LUFS. WAV and MP3 are listening versions. Studio uses six Ogg files.
- Environmental references were Geyser Hill and Lower Geyser Basin on [NPS Yellowstone Soundscapes](https://www.nps.gov/yell/learn/photosmultimedia/sounds-soundscapes.htm), credited to NPS / Peter Comley. Only listening observations informed the new ambience. No external recording was redistributed.

## Remaining checks

The five opening checks and the full desktop run cover the present campaign only. Page 92 specifies future release testing including new mythology, device layouts and interruption cases. Real touch hardware, low-end budgets, custom mythical units, public asset permissions, adaptive music transitions and a published client remain unverified. No public game release was made.
