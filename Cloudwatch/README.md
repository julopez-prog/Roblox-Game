# Tribes of Cloudmarch · R4

[Open the Studio place](Cloudwatch.rbxl) · [Studio test record](QA/R4-Verification.md) · [Figma prototype](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=21-2204) · [Blender project](R4/Cloudmarch-R4.blend)

![Sunward at Saffron, captured in Studio](R4/DesktopR4Title.jpg)

## Play in Studio

1. Open **Cloudwatch.rbxl** from this folder. Saffron, the Phoenix and an electric Rider stand above the clouds in Edit mode. Press **F5** to start a player session. Studio's **Run** command skips the player.
2. Choose **New Game**. The name below the diorama cycles through four previews. You always command Sunward against Rainvale, Nightfin and Rosethorn.
3. Select the Warrior to the right of Saffron. Pick the blue destination one tile east. Five newly discovered tiles raise your score from 545 to 570. Drag empty space to pan. Use **Map** to change scale.
4. Open **Tech Tree** and research Riding for five stars. Use **Next Turn** to let your rivals act. Tap Saffron to train a Rider when you can afford it and the city tile is free. Tap an enemy in range to check the forecast before choosing whether to attack.
5. **Menu → Settings** controls motion, music, ambience and effects independently. **Resume Game** returns to the current server's match. Stopping Studio resets it.

## Local audio

The authoring installation already has the sounds. On another Windows machine, extract the complete kit, open the place and run `.\SetupCloudwatch.ps1` in PowerShell from this folder with Studio open. Start a fresh Play session. Run the installer again after Studio updates if needed. It checks the 18 Ogg copies under the running Studio version's content/sounds/CloudmarchR4 and refuses to overwrite any different file.

Music, district loops and effects use local Studio paths. Public playback needs authorized Roblox audio asset IDs, updated routing and a test in the intended experience. No publish or audio upload is included.

## Source and scope

- [Studio opening](R4/StudioFront.jpg) uses persistent pieces. Play builds the [angled board](R4/DesktopR4.jpg) from the Blender triangles in [Atlas](R4/Atlas.luau). If runtime mesh allocation fails, the client uses simplified parts. The old naval previews are archived in ServerStorage.
- [Focus studies](R4/Studies-Focus.png), [Map studies](R4/Studies-Map.png), [troops](R4/Forces.png) and [buildings](R4/Works.png) document the art pass. [Figma frame IDs](R4/Figma.json) identify the 36 editable interface screens. See [tokens](R4/Tokens.luau) for live colors.
- [The supplied 100-page guide](Guide/Tribes-of-Cloudmarch.pdf) and [master prompt](Guide/Cloudmarch-Master-Prompt.md) describe the original baseline and roadmap. The R4 test record supersedes the older v2 verification. Mythology is a preview. Home guardians cannot fight. Field allies and their quest economy belong to R5.
- Edit this place directly in Studio. The older root build script produces a separate place. Use this folder's **CloudClient** and **CloudAudio**, plus **R4/Atlas**, **R4/Highlands** and **R4/Tokens**. Realm, RealmTests, CloudServer, CloudKit and Vista are in the repository root. Run the checks in the [test record](QA/R4-Verification.md) after saving.
