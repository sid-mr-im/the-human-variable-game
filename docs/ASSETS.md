# Public asset register · 002A and 002B

Everything in the browser pack can be extracted. Only ship assets licensed for that exposure. Keep source downloads under ignored builds/002a/acquisition/ and references out of exports. The GitHub repository contains the original Apache 2.0 licence. Check event-specific rules before release.

| Source and creator | Original files and use |
| --- | --- |
| [Mint, Man in Business Suit](https://mint.gg/free-3d-models/man-in-business-suit) · CC0 | man-in-business-suit.glb, unrigged. tools/art/rig_elias.py reshapes and separates arms, skins the suit and figure to 17 bones at 1.82 m and adds hair. assets/characters/elias.glb uses custom tailoring and eye detail. |
| [Large Floor Tiles 02](https://polyhaven.com/a/large_floor_tiles_02) · Rob Tuytel | large_floor_tiles_02, 2k terrace paving |
| [Brushed Concrete 03](https://polyhaven.com/a/brushed_concrete_03) · Amal Kumar | brushed_concrete_03, planter and architecture |
| [Fine Grained Wood](https://polyhaven.com/a/fine_grained_wood) · Rob Tuytel | fine_grained_wood, bench slats |
| [Dirt](https://polyhaven.com/a/dirt) · Charlotte Baglioni | dirt, planter fill |
| [Poly Wool Herringbone](https://polyhaven.com/a/poly_wool_herringbone) · colormass and Rico Cilliers | poly_wool_herringbone, suit weave |
| [Island Tree 01](https://polyhaven.com/a/island_tree_01) · Rob Tuytel and Rico Cilliers, [Shrub 02](https://polyhaven.com/a/shrub_02) · Rico Cilliers | island_tree_01 and shrub_02. tools/art/prepare_foliage.py reduces meshes for tree.glb and shrub.glb, instanced with cutout leaf materials. |
| [Kloppenheim 06 Pure Sky](https://polyhaven.com/a/kloppenheim_06_puresky) · Greg Zaal and Jarod Guest | kloppenheim_06_puresky_2k.hdr aligned with the sun. City geometry remains fully three-dimensional. |
| [Metal001](https://ambientcg.com/view?id=Metal001) · Lennart Demes, ambientCG, CC0 | Metal001_1K-JPG.zip, Color, Roughness and NormalGL JPEGs for hardware |
| Project original | Vesper, tower, train, architecture, relay, shaders, authored animation, interface, text and operation. Procedural detail remains visible. No soundtrack bundled in 002A. |
| [Godot](https://godotengine.org/license/) and upstream contributors | Unmodified 4.8 Web runtime and fallback font. tools/notices.gd exports engine and component notices to notices.txt. Review before distribution. |

[Poly Haven materials, models and sky are CC0](https://polyhaven.com/license). CC0 permits adaptation and redistribution without required attribution. Material source files in assets/materials/terrace/ retain the format ID_MAP_SIZE.jpg with diff, nor_gl and arm at 1k except the 2k tiles and wood using col for diffuse. Model sources are ID_1k.gltf and ID.bin. Maps in assets/environments/meridian/ use the same convention with separate branches and leaves. island_tree_01_leaves_alpha_1k.png and shrub_02_alpha_1k.png became ID_alpha.png. The sunset city panorama was rejected to preserve parallax.

## 002B runtime assets

- Mint CC0 [Office Worker Character](https://mint.gg/free-3d-models/office-worker-character), [Female Office Worker](https://mint.gg/free-3d-models/female-office-worker) and [Businesswoman Character](https://mint.gg/free-3d-models/businesswoman-character). No attribution required. Download each GLB from its page, name them leon.glb, inez.glb and mara.glb respectively, then import in Godot. The extracted diffuse, normal and ORM maps use 512 px VRAM compression. These are static posed figures. Elias retains the 002A rig. No captured motions bundled.
- Original Sound instrumental and effects generated for this project. Runtime assets in audio/ are score, city, machine, phone, step, door and deck. Converted local stereo WAVs at 48 kHz to 112 kbps stereo score and 56 kbps mono effects using @breezystack/lamejs 1.2.7. No encoder is shipped. Keep WAVs and signed continuation files in ignored builds/. The deck is a machine effect, with the words provided by the script.
- Project original geometry, prop assemblies, contact shading, lighting and labels. The interior furnishings and figures remain placeholders for production art. The floor and supporting surfaces reuse terrace maps. Packed paving data imports at 1K, dirt, timber and concrete packed data at 512 px. Source maps remain intact.

## Final sprint

Mint CC0 [Man in Gray Suit](https://mint.gg/free-3d-models/man-in-gray-suit) and [News Reporter Character](https://mint.gg/free-3d-models/news-reporter-character) supply Adrian and Nia. No attribution required. Import as adrian.glb and nia.glb with the same 512 px texture settings as the 002B staff. The original terrace rig supplies Elias's movement. The new figures are static poses. The existing soundtrack and effects are reused. The suit's packed map imports at 512 px.

## Optional acquisition, excluded from release

No additional download is needed for the playable export. [Renderpeople](https://renderpeople.com/free-3d-people/) free rigged FBX bundle renderpeople_free_rigged_people_FBX.zip required interactive verification. Store it in builds/002a/acquisition/ only after checking its terms. For motion trials use [Mixamo](https://www.mixamo.com/) clips Idle, Walking and Running on Y Bot, FBX Binary, Without Skin, 30 fps, no keyframe reduction, In Place where available. Stage Idle.fbx, Walking.fbx and Running.fbx in builds/002a/acquisition/motion/. Retarget, inspect contacts, align loop phases, confirm redistribution rights and replace keyed cycles only after review. No such files or captured movement are in the release. The CMU 07_01.amc request timed out.

## Director’s Cut

assets/prologue.jpg is an original OpenAI ImageGen four-panel illustration
created for Vesper, converted from the generated 1672 × 941 PNG to JPEG.
The four panels share one texture. Existing city, deck and phone cues and
the original score accompany the opening.

The 005A voice pass uses Kokoro-82M v1.0 ONNX, local q8 inference via
kokoro-js, and its included English voices. See audio/dialogue/manifest.json.
The 96 mono MP3s include the second bell and alternate performances. The source WAVs and model are ignored.
The runtime contains recordings only. The model card lists Apache 2.0.
https://huggingface.co/hexgrad/Kokoro-82M
https://huggingface.co/onnx-community/Kokoro-82M-v1.0-ONNX


web/director.jpg is the original ImageGen portrait of Elias at the window.
Converted to JPEG from the 1672 × 941 source. The menu plays the original
score on request. No external fonts or character artwork are used.


assets/eastbank.jpg is original ImageGen artwork of the shelter steps,
converted from the 1672 × 941 source to JPEG. The two additional voices
use the existing Parent and Child cast. The flood is a new story decision.

## The Second Bell · 007

Original generated production illustrations from OpenAI ImageGen on 1 January 2027. No external character references or third-party assets were supplied. The four quadrant sheets are bell_history (family, flood, inquiry, loss), bell_present (transfer, headphones, records, platform), bell_winter (counsel, dispatch, laptop, catch deck) and bell_roof (meeting, Saye, confrontation, fall) in assets/. Used under the service output terms. Keep source files in the repository. UI crops each sheet in Godot. Visual matches are interpretive, particularly the recorded and painted cast compared with the existing licensed room figures.

Playback uses the existing cleared score, environment beds, effects and exact matching Kokoro dialogue takes listed above. Unmatched lines remain subtitled. The new Sound ferry effect did not download with its signed continuation and is excluded. No synthetic voice is represented as an actor recording.

## 009 continuity key

Use the proportions, wardrobe, gesture and age columns of docs/006/CHARACTER_BIBLE.md as the visual reference only. Its story alternatives are superseded. Reference panels below use row-major numbering starting at zero. Check the pictured object and silhouette at cuts. Keep the original paint and crop. The licensed 3D figures remain approximate body doubles.

| Character | Reference | Transition cue |
| --- | --- | --- |
| Tomas and Nia | bell_history 0 → 2, bell_winter 1 | Same moustache and uniform from kitchen to work. Keep her younger hair tied back. |
| Jo and Elias | bell_history 1 → 3, bell_winter 2 | The ochre coat passes to her brother. Repeat the keys beside the cat. |
| Mara and Leon | bell_present 0 | Dark work jacket, white shift shirt. Pick up their positions with the cart between them. |
| Nia today | bell_present 1, bell_roof 2 | Short curls, rust coat, headphones at the recorder. |
| Adrian and Celia | bell_winter 0, bell_present 2 | Reserve the grey-braided records portrait for Celia. Use the dark suit and rimless glasses for Adrian. |
| Ruth and Saye | bell_winter 1, bell_roof 1 → 2 | Match Ruth’s cropped hair at the console and Saye’s beard in profile. |

Voice inventory is generated by tests/voices009.gd over 3,200 seeded campaigns. Each unique observed scene, attributed speaker and subtitle gets a row, including silent thoughts and read material. Coverage measures shipped matching audio resources, not voice quality. All added exchanges use existing licensed takes. No new voice model, external casting or commissioned performance. No guarantee that every rare dynamic wording appears.

## 010 · local visual pass

- [Quaternius Universal Animation Library, Standard](https://quaternius.com/packs/universalanimationlibrary.html), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Downloaded [characters-1 archive](https://github.com/WaviestSun/atelier-packs/releases/download/characters-1/Universal-Animation-Library-Standard.zip), SHA-256 cc73fc4e495b82958207316596317a3f40b9fa38065bde1027937452da537724. Checked the included License.txt. Sampled 41 relative rotations per track from Unreal-Godot/UAL1_Standard.glb Idle_Talking_Loop. The small-angle vectors in scripts/player/conversation.gd drive shoulders and elbows. Only derived data ships. Source zip and conversion script are local review materials.
- Reused the six Mint assets and the existing terrace material maps licensed above. Added vertex tints, skin weights, articulated work props and room dressing in code. [Renderpeople free models](https://renderpeople.com/free-3d-people/) were considered. No new scan, identifiable human likeness or external service was incorporated. A new cast would need matching face, wardrobe and distribution review.
- Reviewed all 16 existing panels. No new painting, speech, typeface or music. See [010 continuity](010-CONTINUITY.md). Review video uses the running game's audio buses.

## 011
assets/flood.png is an original four-panel OpenAI image generation output for this game. Siblings in the kitchen, Eastbank diversion, dispatch recorders and inquiry desk. No uploaded portrait or third-party artwork used. Existing bell sheets, ambient sounds and score retain the provenance above. Dialogue assets retained, playback disabled.
assets/tower.png contains original OpenAI-generated matte views of Vesper at dusk and night, reception and broadcast control. Background people are painted details.
