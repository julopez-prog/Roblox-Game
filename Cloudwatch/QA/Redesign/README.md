# Lantern Reach · Turn redesign

**Playable E2 build.** The saved [Cloudwatch.rbxl](../../Cloudwatch.rbxl) and the Studio copy in Cloudmarch Team Create version 16 use the same redesign scripts. This record covers the defense and the shared village interface. It does not sign off E3, publish the place, or convert Classic R4 into the new campaign.

![A live defense in the standalone Studio file](Final.jpg)

[How to play](../../README.md) · [Drill quote in Studio](Quote.jpg) · [Studio observations](studio.json) · [Binary and asset checks](binary.json) · [Seed rows](worlds.csv)

## What changed

**Getting started.** Captain Mira appears at the keep. A single gold cue follows the current legal task, starting with the lumberjack. It moves twice over 1.8 seconds. Reduce motion holds it still. The target gains an outline at 10 seconds and the lesson offers help at 15 seconds. The guide handles quotes, optional moves and a beacon, a shield or recruits, the first wood receipt, a pit cart, a crossing and the choice of a plan. Players can inspect a price without spending, keep their supplies or turn coaching off. The arrow recedes after an investment. Settings can replay the current hints.

**Reading the board.** New practice worlds use [Watershed](../../E2/Watershed.luau) to create the full 64 × 64 terrain at the start. Fir Gate, Ember Steps and Reed Mirror vary the island palette, obstacles and river approaches. The server retains the seed, a terrain signature and explored cells. [Reach](../../E2/Reach.luau) filters distant rivals from player state. [Starfield](../../E2/Starfield.luau) groups revealed terrain into 8 × 8 sectors and reuses tiles. The chart shows known ground. The defense lasts eight turns, so most distant tiles will remain beyond reach. The old 7 × 5 practice save stays playable until a new defense is confirmed.

**Orders and storage.** [E2Server](../../E2/E2Server.server.luau) and [VillageWorld](../../E2/VillageWorld.luau) use server prices, revision checks and a bounded receipt history. An uncertain response offers **Check order** using the existing request ID or **Reload**. A reply never grants optimistic inventory. [Orders](../../E2/Orders.luau) supplies both the button text and quote actions. [Expedition](../../E2/Expedition.luau) handles screen layout, receipts and settings. Home and Reach have independent saves. In a standalone file, Session means closing Play discards changes. Persisted use requires the connected experience.

## Design and sound

The final three references guided the crystal skyline, gilded research dial, contact report and three investment cards. The game uses its existing economy. The dial gives shortcuts to five studies, with the larger research list still available. The cards offer Storehouse, Mine II or Drill. Contacts show known units and HP. Unknown opponents stay unidentified.

**Figma.** Open the **Roblox Game** file, page **Cloudmarch | World and interface** and select **Cloudmarch-Aster** (28:19403). Its six layouts cover hire, queued wood, delivery, the tech wheel, contact and investment. [Astrolabe](../../E2/Astrolabe.luau) implements the overlays with actual game data and live model previews. The game runs without a Figma connection. These Studio studies predate the final adjustments to screen insets.

[First cue](OpenA.jpg) · [Research wheel](wheelA.jpg) · [Investment cards](invA.jpg)

**Blender.** [Aster.blend](../../E2/Aster.blend) includes an eight-model set from Blender 5.3.1. The crown of the keep, the guard's shield, the planked bridge and the beacon use gold to mark strategic landmarks. The crystal, pine, reed and outcrop models distinguish terrain. In a separate working copy, run Blender in background mode with [aster.py](../../E2/aster.py) to regenerate the scene and geometry. Run [bakeAster.py](../../E2/bakeAster.py) with Python and zstandard to generate AsterAtlas, then load the saved scene with [gallery.py](../../E2/gallery.py) for the Cycles gallery. These commands overwrite the generated files. Update the matching module in Studio and save the place after an asset change.

![Blender Cycles model gallery](../../E2/Aster.png)

**Sound.** The new 1.2-second [Latch](../../Audio/Latch.ogg) effect plays on accepted Gather and Collect orders. [CloudAudio](../../CloudAudio.luau) mixes the existing original March score, Tension, Bloom and district ambience. Menu → Sound switches music, effects and ambience separately. Quiet mode reduces levels. The Windows [setup script](../../SetupCloudwatch.ps1) verifies the local Ogg files for a running Studio installation. All 19 files decoded, including the unused Sky alternative. All 18 routed players reported ready. Public playback needs Roblox IDs and permissions for the experience.

## Five separate connected Studio Play sessions

The tests used isolated Cloudmarch_E2_Checks records and temporary Studio-only overrides. The same player resumed the appropriate test pair. Reads used GetAsync with UseCache disabled. No live player profile was used as a test fixture. The checks below combine visible input, client state and server readback. The ready times start at client script initialization and exclude Studio launch. See [the log](studio.json) for individual values.

| Run | Client ready | Actions and results |
| --- | ---: | --- |
| 1 · Fir Gate | 4.885 s | Seed 9. Hired, selected the warrior, took the beacon and confirmed Gather. A deliberate lost reply showed Check order. The store already had revision 3. Retrying the same ID restored the queued receipt once. |
| 2 · Reconnect | 2.702 s | Reopened 2 wood with 4 due. End produced 6 wood, 12 gold and 4 at the pit on turn 2. A duplicate End stayed on turn 2. An edited request with the same ID was rejected. Moved onto a crossing, collected the cart and completed Drill by turn 4 with 10 gold. |
| 3 · Portrait | 4.035 s | Seed 1, Ember Steps. Used the 401 × 778 Studio simulator. Skipped guidance, enabled large type, reduced motion and quiet, then hired and gathered manually. Turn 2 had 8 gold and 6 wood without the beacon. Read the settings back from storage. |
| 4 · Saffron | 2.843 s | Rejoined with the saved display preferences and guidance off. At large type the first automated menu tap missed an offscreen row. Scrolled and selected Home. Hired, gathered and completed a storehouse there, leaving 4 gold and 0 wood. Reach still held 6 wood and 8 gold. |
| 5 · Victory | 2.483 s | Reopened Home with 0/24 wood at revision 5. Returned to Reach. E focused End without submitting, then Enter advanced exactly one turn. Used three shields, completed the eight-turn defense without hints and verified Victory at 14 keep HP, revision 13. Bloom played with music enabled. |

The cloud window's minimized captures did not show the 3D board consistently. A separate local Studio session confirmed actual rendering, including 87 MeshParts and 12 named objects with Blender geometry. [Final](Final.jpg) and [Quote](Quote.jpg) are from this local session. The local file cannot prove cross-session persistence. Temporary test attributes were cleared before saving the connected build.

## Automated checks

Run from the full repository with Node and the package-lock dependencies installed. Python verification uses zstandard, Pillow and FFmpeg with ffprobe on PATH.

```powershell
node Cloudwatch/QA/Redesign/check.mjs
node Cloudwatch/QA/Redesign/input.mjs
python Cloudwatch/QA/Redesign/verify.py
```

- [Rules sweep](sweep.json) tested seeds 1–1,000 using the production Luau modules outside Studio. All 1,000 generated distinct terrain signatures on their first attempts. No fallback or repair pass ran. Each passed the scripted defense with all crossings open and again with each one closed, for 4,000 victories. Tests also checked deferred closure under a unit, the opening sites, identical public state after a hidden enemy moved, unavailable resource recovery and 100 repeated-order scenarios.
- **Balance finding.** Simply ending turns won 547 of the 1,000 defenses. The scripted route establishes that the maps can be won. It does not establish that every seed requires active defense. Keep HP, damage and turn limits remain at their E2 values.
- [Input tests](input.json) exercised the real order callbacks on 100 maps, with a missing grove, one-action checks, the cart, bridge and alternative investments. The gesture handler suppressed 100 synthetic drags and pinches. Ten synthetic focus routes checked cycling, cancel, map switching and End. These use signal doubles and do not measure hardware focus behavior.
- [Binary check](verify.py) scanned 58 embedded scripts. All 15 current scripts matched the Studio fingerprints before and after the five runs. Each also matched its local source directly. Unmatched historical sources were checked against the E1 hashes. There are two Helm scripts in separate services. The untouched legacy one is verified against the baseline. The embedded Aster atlas decompresses to the exported Blender geometry, and all eight triangle counts match.

## Release limits

The five Studio sessions did not cover all the proposed field tests. The physical phone and gamepad routes, smallest-screen localization stress, landscape gesture and detour tests on the frozen build, grayscale measurements, slow-load and long-session thermal measurements, and ten-player comprehension study are outstanding. No clinical or learning outcome is inferred. Distance-based mesh streaming, screen-edge guide variants, full controller navigation and synchronized score transitions need more work. The village and older Classic campaign retain much of their prior art. Review the passive wins before tuning the tutorial. E3 remains on hold.

The earlier E2 checkpoint is commit `bee1b63`. Keep a copy of both places and save slots before changing schema. Reverting code alone does not restore player data.
