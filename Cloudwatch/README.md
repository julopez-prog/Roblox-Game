# Tribes of Cloudmarch · Studio edition 02

Choose **Cloudwatch.rbxl** in this folder. The island board visible in Edit mode is the legacy naval preview. The tribal campaign draws its own board when the client runs.

## Play on Windows

1. Extract the entire kit. Open **Cloudwatch.rbxl** in Roblox Studio and leave Studio open.
2. On a new Windows installation, open PowerShell in the **Cloudwatch** folder and run `.\SetupCloudwatch.ps1`. It adds six local Ogg files under the running Studio version’s content/sounds/CloudmarchV2 folder, checks every copy and refuses to overwrite different files. Run it again after a Studio update if sounds disappear. The edited place and audio already ran together on the authoring installation.
3. Use **Play** (F5), then **New Game**. The first view shows Saffron, two Warriors, 545 points, seven stars and three food. The Roblox **Run** command skips the normal player entry.
4. Select the orange Warrior just east of Saffron, then the blue move marker one tile farther east. Check for **570 points**. Drag empty terrain to pan, use **Map** to zoom out and select **Next Turn** to let the other tribes act.
5. Open **Menu → Settings** to switch visual effects, music, ambience or sound effects separately. **Menu → Title screen → Resume Game** resumes in the same server. A new session resets the campaign.

## Files

- [100-page production guide](Guide/Tribes-of-Cloudmarch.pdf) with linked contents, page bookmarks, original music and effects previews in the PDF attachments panel.
- [AI master prompt](Guide/Cloudmarch-Master-Prompt.md) with 35 figures. Start on page 3, choose the first open milestone on pages 95–96 and use page 100 for handoff.
- [Machine-readable brief](Guide/Cloudmarch.json) separates baseline facts and proposed guardian rules.
- [Figma design](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=9-3) with six reference panels. The full-resolution export and original project SVG are in Art. Treat the +5 Food reward as a reserve increase. See page 53 for the copy correction.
- **Art** contains two Blender renders, the source library, original concept sheet and the mesh inventory. Select the Cloudmarch scene if Blender opens an empty scene.
- **Audio** contains the six runtime clips. **Listening** contains WAV and MP3 previews. [Verification](QA/Verification.md) records the evidence and outstanding tests.

## Scope

This build adds the local mix, four independent settings controls, a first-move hint and darker action labels. The guide specifies future hybrid-realism art, modern civilizations, guardian events and summons. Those proposals remain on the roadmap. The game is a solo campaign with computer opponents.

The root project’s older build task produces a separate place. To preserve this edition, save Cloudwatch.rbxl directly in Studio and keep its client and mix in this folder aligned with the saved binary. CloudAudio is a ModuleScript under ReplicatedStorage. CloudClient is a LocalScript under StarterPlayerScripts. The other tribal sources live in the repository root.

Local audio uses Studio resource paths. To ship audio on Roblox, obtain authorized asset IDs for the intended experience, replace the local routing, remove the Studio-only loading guard and verify in a clean client. No Roblox publication or sound upload is included.
