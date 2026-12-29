# Tidewatch

![Tidewatch coastal concept art](Harbor.png)

With Studio open, run `.\SetupStudio.ps1` in PowerShell from this folder once per Studio version. Open **Tidewatch.rbxlx** in Roblox Studio, press Play and choose **Set Sail**. Each player runs a separate match against the coral fleet. The board in Edit mode is a static preview. Play creates a fresh board from seed 782.

## Play

1. Pick a mint ship. Tap a highlighted tile to sail up to three spaces. Islands block routes. Pale reefs close at high tide. Enemy control stops movement.
2. Reach a lighthouse and wait for your next turn. Select the ship and tap its tile again to light the beacon. A ship can fire after moving. Tap a red target to preview the exchange, then tap it again to fire.
3. Use + to focus on a selected ship. End Turn lets the coral fleet respond.
4. After round 30, the most beacons wins, with surviving HP breaking ties. On round one, the mode button switches to Sprint, where holding two beacons for three consecutive high tides wins early. Replay starts a fresh voyage.

## Development

Run npm ci and node check.mjs for the shared rule tests. Run node build.mjs to rebuild the place and SVG mockups from the Luau files and preview.txt (a Studio geometry snapshot). Regenerate the snapshot if the chart changes. The place contains the game and a spawn, excluding unrelated test props from Place1.

For Studio integration testing, start fresh Play and run VerifyClient.luau in the client command bar. The script drives the remote directly and compares server state against a predicted game. Stop Play after testing, since this bypasses HUD updates. In the server command bar run `print(require(game.ServerStorage.TideTests)(require(game.ReplicatedStorage.TideRules)))`.

The ship and beacon use native parts. The local Studio media installer copies Harbor.png and TurnBell.wav into version-specific TidewatchM1 folders under content/textures and content/sounds. It checks hashes and refuses conflicting files. The harbor appears on launch. The bell rings on launch and completed turns. Toggle Bell on or Muted in the HUD. For publication replace the local paths in HarborMedia.luau with approved Roblox image and audio IDs and rebuild. Desktop.svg and Phone.svg are importable HUD studies.
