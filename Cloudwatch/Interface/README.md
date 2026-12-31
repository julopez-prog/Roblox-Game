# Cloudmarch · Local Figma kit

The [Sky Harbor](Skyport.svg), [Twelve Villages](NewWorld.svg) and [Season Leagues](Leagues.svg) frames reuse the Blender models packed into the Roblox place. The kit includes 24 frames and 319 editable labels. Import the local manifest as a Figma development plugin. No account connection or remote file edit was used in this update.

E5 adds the [east gate comparison](EastGate.svg), [garrison orders](Garrison.svg) and [Palace repairs](Rebuild.svg). The illustrations project the same Blender meshes that Studio loads from FrontierAtlas. The Roblox version shows current prices, unit IDs and health in a responsive command tray.

E4 adds the [field army](FieldArmy.svg), [tactical forecast](Exchange.svg) and [hospital](Care.svg). Each uses the same model geometry as the regional board. The sample numbers show a particular turn. The in-game cards calculate the actual exchange or deadline.

Start with [the treasury](Vaults.svg), [dispatch](Routes.svg), [the Iris route](Crossing.svg), [Tasks](Tasks.svg), [the work queue and troop slots](Queue.svg), [Mira’s correction](Mira.svg), the [research wheel](Wheel.svg), [training cards](Train.svg) and [field structures](Field.svg). The kit also contains Instruments, Yards, Ownership, Eras, Crests and Record. Each SVG can be dragged onto a Figma canvas.

To edit the 280 text labels individually, open Figma Desktop and use Plugins → Development → Import plugin from manifest. Select [manifest.json](manifest.json). Run Cloudmarch • Crown Passage on an empty area of your chosen file. The importer creates one sheet containing twenty-four 920 × 520 frames. It loads Inter Bold and makes no network requests. Only run it in the file where you want the art.

The local generator projects Blender geometry into the SVG illustrations. Studio renders the regional map in the 3D world and the corresponding portraits in ViewportFrames, using the shared design tokens in design.json. The interface also adjusts to the player’s screen and actual campaign state. The mockups use sample values.

Run `uv run --with numpy python Cloudwatch/Interface/build.py` to rebuild and `node Cloudwatch/Interface/check.cjs` to test the local importer against a mock Figma document. No online team file was edited.
