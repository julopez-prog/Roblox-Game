# Crown Passage • Local interface kit

Open Eras.svg, Crests.svg or Record.svg in a browser to preview. Drop the three SVGs onto a Figma Design canvas for vector versions of the island route, standards picker and campaign record.

For editable headings and labels in Figma Desktop, open the Plugins development menu, import manifest.json and run Cloudmarch • Crown Passage on an empty part of your canvas. If your client needs a registered development ID, create a local Figma Design plugin with no UI and replace its code.js with this one. No network calls, external fonts or account selection are needed by the code. Use only a workspace where you intend to keep the art.

The importer adds one frame with three 920 × 520 panels, 17 text layers in Inter Bold and miniature illustrations projected from the Blender meshes. The panels show example data. The game uses live state, clickable medallions, a responsive fallback and real 3D models in ViewportFrames.

## Source

- design.json supplies the palette, route, names and standard colors. Astrolabe.luau in the place contains the same data and lays out the controls in Roblox. Expedition.luau uses the palette.
- In the full game kit, run `python Cloudwatch/Interface/build.py` with NumPy installed to regenerate the SVGs and local development plugin. The script checks the embedded JSON and reads both Blender geometry exports from E2.
- Run `node Cloudwatch/Interface/check.cjs` for a local smoke test. It checks generated content and layout using a mock of the Figma calls. It does not run a Figma client or sync a team file.
