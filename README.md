# Cloudmarch and Tidewatch

Open **Tidewatch.rbxlx** in Roblox Studio and press **Play**. Choose **New Game** for Cloudmarch or **Play Tidewatch** for the naval campaign. See [controls and verified checks](Cloudmarch.md) and [the Figma design](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=9-3).

Rebuild with `node build.mjs`. Install dependencies with `npm ci` and test with `node check.mjs`. Cloudmarch assets are embedded. Regenerate the model stream with Blender's Python runner and cloudkit.py. Run design.py on Windows with fontTools to regenerate the design SVG.

# Tidewatch

![Tidewatch coastal concept art](Harbor.png)

With Studio open, run `.\SetupStudio.ps1` in PowerShell from this folder once per Studio version. Open **Tidewatch.rbxlx** in Roblox Studio, press Play, choose **Play Tidewatch** and then **Set Sail**. Each player runs a separate match against the coral fleet. The board in Edit mode is a static preview. Play creates a fresh board from seed 782.

## Sunlit coast

Press **Play**, **Play Tidewatch** and **Set Sail** to see the procedural islands and water. Edit mode still shows the original static board. The client chooses a graphics preset at startup from the shorter viewport edge. Below 520 pixels it uses low, below 690 it uses medium, otherwise it uses high. **Zoom blur** is optional on high. If the device cannot allocate dynamic meshes, Play falls back to the native board.

The command economy is at [Session A](M2.md). Run `node check.mjs` for both suites. In the Studio server command bar, run `print(require(game.ServerStorage.M2Tests)(require(game.ReplicatedStorage.Admiralty), require(game.ReplicatedStorage.Voyage)))` for the version 2 checks. Live matches use the original rules until server and HUD integration.

## First capture • M1.1

1. Choose **3 Osprey** from the fleet, press **3**, or tap the lower-right mint ship or its HP badge.
2. Choose **Sail • M12** or tap the gold dot over the lighthouse. The ship moves. The beacon stays neutral until the next turn.
3. Choose **End Turn**. Select **Osprey** again and choose **Light • M12**. The Mint count should rise to 1.

## Play

- Pick a ship with its card, number key (1–3), hull or HP badge. Compact layouts zoom in on selection. **Zoom out** restores the overview. Tap empty water to clear the selection.
- Tap a marked tile to sail up to three spaces. Gold marks a suggestion. Choose a beacon label or a beacon in the side panel to preview a move toward it. Confirm with **Sail**. The suggestion considers legal destinations this turn only. Islands block routes, reefs close at high tide and enemy control stops movement.
- Tap an adjacent enemy to preview damage, then choose **Fire** or tap that enemy again. A ship can fire after sailing. **End Turn** lets the coral fleet respond.
- After round 30, the most beacons wins, with surviving HP breaking ties. On round one, the mode button switches to Sprint, where holding two beacons for three consecutive high tides wins early. **Replay** starts a fresh voyage.

**Input regression check** — At the normal Studio top-bar inset, click each ship's badge and hull separately. The matching fleet card should gain a gold outline and legal destinations should appear. Repeat after resizing and zooming. Test the first capture above using both board targets and cards. Check **How to play**, **Bell on**, mode switching and a two-step attack through the HUD. VerifyClient alone cannot detect a broken click target.

## Development

Run npm ci and node check.mjs for the shared rule tests. Run node build.mjs to rebuild the place and SVG mockups from the Luau files and preview.txt (a Studio geometry snapshot). Regenerate the snapshot if the chart changes. The place contains the game and a spawn, excluding unrelated test props from Place1.

For Studio integration testing, start fresh Play and run VerifyClient.luau in the client command bar. The script drives the remote directly and compares server state against a predicted game. Stop Play after testing, since this bypasses HUD updates. In the server command bar run `print(require(game.ServerStorage.TideTests)(require(game.ReplicatedStorage.TideRules)))`.

The ship and beacon use native parts. The local Studio media installer copies Harbor.png and TurnBell.wav into version-specific TidewatchM1 folders under content/textures and content/sounds. It checks hashes and refuses conflicting files. The harbor appears on launch. The bell rings on launch and completed turns. Toggle Bell on or Muted in the HUD. For publication replace the local paths in HarborMedia.luau with approved Roblox image and audio IDs and rebuild. Desktop.svg and Phone.svg are importable HUD studies.
