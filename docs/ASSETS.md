# Public asset register · 002A

Everything in the browser pack can be extracted. Only ship assets licensed for that exposure. Keep source downloads under ignored builds/002a/acquisition/ and references out of exports. No project distribution licence has been chosen. Check event-specific rules before release.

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
| Project original | Vesper, tower, train, architecture, relay, shaders, authored animation, interface, text and operation. Procedural detail remains visible. No soundtrack bundled. |
| [Godot](https://godotengine.org/license/) and upstream contributors | Unmodified 4.8 Web runtime and fallback font. tools/notices.gd exports engine and component notices to notices.txt. Review before distribution. |

[Poly Haven materials, models and sky are CC0](https://polyhaven.com/license). CC0 permits adaptation and redistribution without required attribution. Material source files in assets/materials/terrace/ retain the format ID_MAP_SIZE.jpg with diff, nor_gl and arm at 1k except the 2k tiles and wood using col for diffuse. Model sources are ID_1k.gltf and ID.bin. Maps in assets/environments/meridian/ use the same convention with separate branches and leaves. island_tree_01_leaves_alpha_1k.png and shrub_02_alpha_1k.png became ID_alpha.png. The sunset city panorama was rejected to preserve parallax.

## Optional acquisition, excluded from release

No additional download is needed for the playable export. [Renderpeople](https://renderpeople.com/free-3d-people/) free rigged FBX bundle renderpeople_free_rigged_people_FBX.zip required interactive verification. Store it in builds/002a/acquisition/ only after checking its terms. For motion trials use [Mixamo](https://www.mixamo.com/) clips Idle, Walking and Running on Y Bot, FBX Binary, Without Skin, 30 fps, no keyframe reduction, In Place where available. Stage Idle.fbx, Walking.fbx and Running.fbx in builds/002a/acquisition/motion/. Retarget, inspect contacts, align loop phases, confirm redistribution rights and replace keyed cycles only after review. No such files or captured movement are in the release. The CMU 07_01.amc request timed out.
