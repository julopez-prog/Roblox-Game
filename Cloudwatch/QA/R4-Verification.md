# Tribes of Cloudmarch | R4 Studio test record

**Candidate** `5f075226eb16811401e03f28527e85d168575eb9e158e89198d540a57ca83d00`

The Windows Studio place here matches the saved Cloudwatch.rbxl. The [script comparison](R4-binary.json) parsed 38 scripts and compared the 10 tribal sources with normalized line endings and trailing whitespace. The [guide](../Guide/Tribes-of-Cloudmarch.pdf) matches the supplied 100-page file. Its v2 descriptions and the [v2 verification](Verification.md) are historical.

## What changed

| Stage | Working implementation | Evidence |
| --- | --- | --- |
| R0 | Audited the original 16 meshes and 2,308 triangles. Confirmed the tribal entry route. Replaced the three visible naval previews with a persistent Saffron scene. | [Inventory](../Art/geometry.json), [old opening](../R4/R0.jpg), [new Edit view](../R4/StudioFront.jpg). The previous models are in ServerStorage/LegacyPreview. |
| R1 | Saffron, the Warrior, scout bike, terrain, first move and audio. The front wheel and rear wheel pivot separately. | [Desktop title](../R4/DesktopR4Title.jpg), [board](../R4/DesktopR4.jpg), [trained Rider](../R4/Training.jpg). In the model check the real and fallback Rider widths were about 3.04 and 3.06 on a four-unit tile. |
| R2 | Four capitals, Warriors and Riders at two scales. Switch previews on the title screen. | [Focus](../R4/Studies-Focus.png), [Map](../R4/Studies-Map.png), [Sunward](../R4/R4Sunward.jpg), [Rainvale](../R4/R4Iris.jpg), [Nightfin](../R4/R4Lagoon.jpg), [Rosethorn](../R4/R4Briar.jpg). |
| R3 | 28 troop designs, four capitals and 20 improvements. Eight environment entries and four guardians bring the count to 64 designs. | [Forces](../R4/Forces.png), [works](../R4/Works.png), [triangle counts](../R4/triangles.json). All 128 Map and Focus keys loaded as Blender meshes in Studio, with 65,868 triangles across both libraries. A forced fallback used parts. |
| R4 | Four non-combat home guardians, rest and growth poses, discovery and hit effects, district ambience, danger layer, growth cue and independent settings. | Growth, first contact, attack, quiet play, resume, results and replay were exercised. The title previews show all four guardians. A live growth ceremony for every rival has yet to be reviewed individually. |

## Five fresh Play sessions on this candidate

Studio automation used the game controls. Device dimensions below are the measured logical view sizes. Mobile views used the Studio simulator and pointer input. They do not establish physical touch or thermal performance.

1. **Portrait, 388 × 843.** Expected a five-star Riding purchase, a five-food reserve increase and a working Rider. Moved from 47 to 48, researched Riding, reduced motion and muted all three buses. At turn 3 the food reward changed 3 to 8 and training produced a Rider at 46 with 735 points, 3 stars and 8 food. No player had gain above 0.01. [Research](../R4/PhoneResearch.jpg) · [training](../R4/Training.jpg)
2. **Landscape, 843 × 388.** Selected Warrior 47, checked nine non-overlapping targets, reached 570 points at tile 48 and opened [Riding](../R4/LandscapeR4Research.jpg). The automation needed a notch offset on this device.
3. **Desktop, 1279 × 720.** Repeated the nine-target selection and five-tile discovery, reaching 54 visible tiles and 570 points. Opened [research](../R4/DesktopR4Research.jpg) and standings. The opening world reported Blender geometry. Across runs 1–3, all 19 buttons in the selected research view were at least 48 logical pixels in each dimension with no intersecting hit rectangles.
4. **Studio, 565 × 812.** Cycled the four dioramas. Researched Riding, trained and moved the Rider, met a rival, then checked [combat](../R4/ForecastR4.jpg). Cancel kept revision 10 and both units at 10 HP. Confirm yielded the forecast 5 HP each at revision 11. Returning to title and resuming preserved the result. A direct invalid order to tile 1000 left revision 11 unchanged. RealmTests returned 80 on the running server.
5. **Studio, 565 × 812.** Ended all 30 turns without moving, selecting the second reward on turns 3, 6, 10, 15, 21 and 28. The [results](../R4/FinalResults.jpg) matched the deterministic probe. Rainvale scored 4,265, Nightfin 4,190, Rosethorn 4,155 and Sunward 885. Play again restored 545 points, seven stars, three food, 49 revealed tiles and two Warriors.

## Reproduce the checks

Run from the repository or extracted kit root. Node needs the locked dependencies and Python needs zstandard. The parity test writes a local parity.json in the current directory.

```powershell
npm ci
node check.mjs
node Cloudwatch/QA/R4-tests.mjs
node Cloudwatch/QA/verify.mjs .
python Cloudwatch/QA/parity.py .
```

- The baseline runner passed 24 and 79 legacy checks and 80 Cloudmarch checks. The additional rules probe covered six combat cases, one boundary and the full passive round sequence. The Studio server separately returned the same 80 Cloudmarch checks.
- R4-tests compiled seven Luau files, checked 36 accepted orders plus duplicate revisions, 5,439 hidden tile projections and 139 visible events. It checked the Figma ID inventory and solid colors. The original orange-on-navy pair measured 6.79 to 1. Critical forecast HP now uses gold over the panel at 10.71 to 1. Dark text on orange reached 7.54 to 1. Blue and green action labels reached 5.84 and 5.37. These calculations do not verify every rendered pixel or hover state.
- [Check.luau](../Forge/Check.luau) constructs both detail levels and a forced proxy in Studio. In a scratch copy, run Blender 5.3 with Art/Cloudmarch.blend and [world.py](../Forge/world.py), then run [bake.py](../Forge/bake.py) in Python to regenerate the mesh data. Regeneration overwrites the art outputs. Bind the new Atlas in Studio before comparing a new binary.

## Design and sound

The live Blender bridge was unavailable, so installed Blender 5.3.1 ran the source scene in background mode. The [editable library](../R4/Cloudmarch-R4.blend) includes a packed [1K atlas](../R4/Plateau.png). In the game, fixed-size mesh copies use face colors and height shading. Fine weathering, roughness and joints read more clearly in the Blender studies. The Edit diorama uses persistent parts. Play uses runtime geometry with an allocation fallback.

The [Figma workspace](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=21-2204) retained six reference frames. The new work has 11 color variables, four styles, 11 components and 36 screens across three sizes. Readback counted 96 prototype links. [Index](../R4/Figma.json) · [Title](../R4/Title.png) · [Board](../R4/Board.png). The prototype describes routes. The working tech graph and settings live in Luau.

Sound supplied original source audio. March is a 48-second instrumental. Tension and Bloom are filtered variations. Four eight-second district loops combine an additional original environmental recording with filtered textures. Hoof, Drive, Gravel, Splash and Impact use edits of the project's own cues. The 18 Ogg files decoded at 48 kHz. Seventeen are routed in R4 and Sky is the v2 alternative. [R4 metrics](../R4/Audio.json) and [earlier metrics](audio.json) give seconds, sample peak in dBFS and integrated LUFS in that order. March measured about −17.1 LUFS. The mix waits 750 ms before district changes, fades ambience over 1.5 seconds and ducks music by about 5 dB under rewards and impacts.

## Open items

- The faceted in-game style is an approximation of the guide's material studies. Physical-device viewing, grayscale identification, full rig and per-faction ceremony review, and extended performance profiling remain open.
- The district loops are shorter than the 30–60 second brief. The complete alternate cue bank and independently composed stems are unfinished. Exact bar alignment, tempo, key, full mix loudness and public playback remain unverified. Audio is installed locally for Studio. No experience or audio was published.
- R5 quest gates, summons, the six-state purchase flow and myth AI are deliberately locked. R6 release qualification is pending. These five sessions check R4 only.

**Next task** Review the four growth ceremonies and district transitions on a physical mobile client with authorized experience audio before starting myth progression.
