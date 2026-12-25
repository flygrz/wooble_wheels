# Asset credits

Third-party Minetest Game textures and models in the table are unmodified
copies from the Debian/Ubuntu `luanti-game-minetest` package version
`5.8.0.40.gc7be7c1-4`, whose upstream revision is `c7be7c1` in
[Minetest Game](https://github.com/luanti-org/minetest_game/tree/c7be7c1).
Texture modifiers used at runtime do not change the distributed files.
Relevant upstream notices or excerpts are preserved in [licenses](licenses/).

| Files under `mods/ww_race/` | Upstream source | Credits | License |
| --- | --- | --- | --- |
| `models/carts_cart.b3d` | [carts/models](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/carts/models) | sofar and stujones11 | [CC0 1.0](licenses/CC0-1.0.txt) |
| `textures/carts_cart.png` | [carts/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/carts/textures) | PixelBOX (Gambit) | [CC0 1.0](licenses/CC0-1.0.txt) |
| `models/character.b3d`, `textures/character.png` | [player_api/models](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/player_api/models) | Minetest Game player_api contributors, as listed in the [upstream notice](licenses/minetest_game_player_api.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |
| `textures/default_grass.png`, `default_stone.png`, `default_wood.png`, `default_steel_block.png`, `default_coal_block.png`, `default_river_water.png`, `default_tree.png`, `default_leaves.png`, `default_jungletree.png`, `default_jungleleaves.png`, `default_dirt.png`, `default_desert_stone.png`, `default_dry_grass.png`, `default_sand.png`, `default_desert_sand.png`, `default_dry_shrub.png`, `default_cobble.png`, `default_stone_brick.png`, `default_clay_brick.png`, `default_glass.png`, `default_obsidian.png`, `default_lava.png`, `default_meselamp.png` | [default/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/default/textures) | Minetest Game default contributors, as listed in the [upstream notice](licenses/minetest_game_default.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |
| `textures/default_item_smoke.png` | [default/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/default/textures) | Ferk | [CC0 1.0](licenses/CC0-1.0.txt) |
| `textures/flowers_rose.png`, `flowers_dandelion_yellow.png`, `flowers_geranium.png`, `flowers_viola.png`, `flowers_tulip.png` | [flowers/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/flowers/textures) | RHRhino, Gambit, yyt16384 and paramat, as listed in the [upstream notice](licenses/minetest_game_flowers.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |
| `textures/default_coral_cyan.png`, `default_coral_orange.png`, `default_coral_pink.png`, `default_coral_green.png` | [default/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/default/textures) | Minetest Game default contributors, as listed in the [upstream notice](licenses/minetest_game_default.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |
| `textures/default_glass_detail.png` | [default/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/default/textures) | Minetest Game default contributors, as listed in the [upstream notice](licenses/minetest_game_default.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |
| `textures/ww_direction_arrow.png` | Created for Wobble Wheels | Wobble Wheels contributors | [MIT License](../LICENSE.md) |
| `models/ww_direction_arrow.obj` | Created for Wobble Wheels | Wobble Wheels contributors | [MIT License](../LICENSE.md) |

The Dinosaur Valley volcano and selva reuse the unmodified Minetest Game rock,
lava and jungle textures listed above under CC BY-SA 3.0. Their smoke particles
use the unmodified `default_item_smoke.png` by Ferk under CC0 1.0. No Luanti mod
code is included.

The painted track markings use a single mesh decal with the original Wobble
Wheels arrow texture, mirrored at runtime.

CC0 permits redistribution and modification without conditions. CC BY-SA
3.0 permits redistribution and modification with attribution and
share-alike for adaptations. No upstream endorsement is implied. These
licenses apply to the media, not to the original game code.

`menu/icon.png` is a resized and composited adaptation of the Minetest Game
grass, stone, steel and coal textures, rose and yellow dandelion textures
credited above, and
[`carts_cart_front.png`](https://github.com/luanti-org/minetest_game/blob/c7be7c1/mods/carts/textures/carts_cart_front.png)
by PixelBOX (Gambit), CC0. The composite is licensed under
[CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt).

## Dinosaur models

`models/ww_brontosaurus.obj` is adapted from [Brontosaurus by WeaponGuy](https://opengameart.org/content/brontosaurus)
(2010), under [CC0 1.0](licenses/CC0-1.0.txt). The original Blender mesh was
triangulated, scaled and repositioned for Luanti, with a new texture at
`textures/ww_brontosaurus.png`.

`models/ww_triceratops.obj` and `models/ww_trex.obj` are adapted from
[Quaternius' Animated Dinosaur Pack](https://quaternius.com/packs/animateddinosaurs.html)
under [CC0 1.0](licenses/CC0-1.0.txt), using the static GLB copies distributed
by Mint ([Triceratops](https://mint.gg/free-3d-models/low-poly-triceratops-dinosaur),
[T-Rex](https://mint.gg/free-3d-models/low-poly-t-rex-dinosaur)).
The meshes were converted to OBJ, scaled and repositioned; their original
material colors were baked into `textures/ww_triceratops.png` and
`textures/ww_trex.png`. These are static scenery models.

All three meshes were subsequently voxelized into block-shaped surfaces and
given new pixel-patterned textures based on their existing material colors.
They remain static scenery models.

The adapted models and their newly created textures
(`textures/ww_brontosaurus.png`, `textures/ww_triceratops.png`, and
`textures/ww_trex.png`) are distributed under [CC0 1.0](licenses/CC0-1.0.txt),
matching the original models' license.

## Animalia models

The unmodified files `models/animalia_cat.b3d`, `models/animalia_pig.b3d`,
`models/animalia_frog.b3d`, `models/animalia_clownfish.b3d`,
`models/animalia_angelfish.b3d`, `models/animalia_chicken.b3d`,
`models/animalia_cow.b3d`, `models/animalia_horse.b3d`,
`textures/animalia_cat_1.png`, `textures/animalia_pig_1.png`,
`textures/animalia_tree_frog.png`, `textures/animalia_clownfish.png`,
`textures/animalia_blue_tang.png`, `textures/animalia_angelfish.png`,
`textures/animalia_chicken_1.png`, `textures/animalia_cow_1.png`, and
`textures/animalia_horse_1.png` are from
[Animalia by ElCeejo](https://github.com/ElCeejo/animalia/tree/cd544cbeaf407849ce1c6f443ce3c35de67b4e52),
release 0.7.2, and are distributed under the
[MIT license](licenses/animalia.txt). No Animalia code is included.

## Donkey spectators

The model `models/donkey.gltf` and unmodified texture `textures/texture_donkey.png`
are from [Mobs Andes by ronrob-lu](https://github.com/ronrob-lu/mobs_andes/tree/508be329f67ca6300d26221bc0b879cd57ac4ecf),
release 0.2. The model was adapted by removing its embedded image and texture
references, which Luanti does not support; the external texture is applied
at runtime. The model and texture are by ronrob-lu, under
[CC BY-SA 4.0](licenses/CC-BY-SA-4.0.txt), as specified in the
[upstream README](https://github.com/ronrob-lu/mobs_andes/blob/508be329f67ca6300d26221bc0b879cd57ac4ecf/README.md)
and [license notice](licenses/mobs_andes.md). No Mobs Andes code is included.

## Knight driver

The unmodified files `textures/3d_armor_helmet_steel.png`,
`textures/3d_armor_chestplate_steel.png`,
`textures/3d_armor_leggings_steel.png`, and
`textures/3d_armor_boots_steel.png` are from
[3D Armor](https://github.com/minetest-mods/3d_armor/tree/a4f311cbcf8125b4b83ba884d1d0d12f018021da),
release 2026-07-21. The armor textures are by davidthecreator, under
[CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt); see the
[upstream notice](licenses/3d_armor.txt). They are composited at runtime
over the Minetest Game character texture above, as an adaptation under
CC BY-SA 3.0. No 3D Armor code is included.

## Monster driver and spectators

The unmodified files `models/mobs_mese_monster.b3d`,
`textures/mobs_mese_monster_purple.png` and
`textures/mobs_mese_monster_green.png` are by SirrobZeroone, from
[Mobs Monster](https://codeberg.org/tenplus1/mobs_monster/src/commit/6661b6d74094ef993026af91658e4b4e96a8200f),
release 2026-11-24, under [CC0](licenses/CC0-1.0.txt); see the
[upstream notice](licenses/mobs_monster.txt). No Mobs Monster code is included.

## Audio

The following sound files are unmodified apart from renaming:

| Files under `mods/ww_race/sounds/` | Source and attribution | License |
| --- | --- | --- |
| `ww_music_meadow.ogg` | "A Night of Dizzy Spells" (`01.ogg`) by [Eric Skiff](https://ericskiff.com/music/), from [Resistor Anthems](https://gitlab.com/Astrobe/resistoranthems/-/tree/36601ab59c362aa746f34488f296c5e8737a3ede) by Astrobe | [CC BY 4.0](licenses/resistoranthems.txt) |
| `ww_music_dinosaur.ogg` | "Chibi Ninja" (`03.ogg`) by Eric Skiff, same source | [CC BY 4.0](licenses/resistoranthems.txt) |
| `ww_music_castle.ogg` | "Jumpshot" (`14.ogg`) by Eric Skiff, same source | [CC BY 4.0](licenses/resistoranthems.txt) |
| `ww_music_monster.ogg` | "Searching" (`06.ogg`) by Eric Skiff, same source | [CC BY 4.0](licenses/resistoranthems.txt) |
| `ww_engine.ogg` | `motorboat_engine.ogg` by APercy, from [Motorboat](https://github.com/APercy/motorboat/tree/ae3651044b2ff40892ba66ebec34830c4c1610a7), release 0.43c | [MIT](licenses/motorboat.txt) |
| `ww_note_c.ogg`, `ww_note_e.ogg`, `ww_note_g.ogg` | `mesecons_noteblock_c2.ogg`, `mesecons_noteblock_e2.ogg`, and `mesecons_noteblock_g2.ogg` by Jordach and Mesecons authors, from [Mesecons](https://github.com/minetest-mods/mesecons/tree/aca87dbd448637d2dc80e59e909425932acd6c84), release 2026-09-09; see [upstream notice](licenses/mesecons_noteblock.txt) | [CC BY 3.0](licenses/CC-BY-3.0.txt) |
| `ww_ambience_meadow.ogg`, `ww_ambience_dinosaur.ogg`, `ww_ambience_castle.ogg` | `animalia_bluebird.1.ogg`, `animalia_cardinal.1.ogg`, and `animalia_pig.1.ogg`, respectively, from Animalia by ElCeejo, revision linked above | [MIT](licenses/animalia.txt) |
| `ww_ambience_aquapark.ogg` | `animalia_frog_1.ogg` from Animalia by ElCeejo, revision linked above | [MIT](licenses/animalia.txt) |
| `ww_ambience_farm.ogg` | `animalia_chicken.ogg` from Animalia by ElCeejo, revision linked above | [MIT](licenses/animalia.txt) |
| `ww_ambience_monster.ogg` | `monster_01.ogg` by rubberduck, from [80 CC0 creature SFX](https://opengameart.org/content/80-cc0-creature-sfx) | [CC0 1.0](licenses/CC0-1.0.txt) |
| `ww_lava_bubble.ogg` | `nether_lava_bubble.ogg` by Treer, from [Nether](https://github.com/minetest-mods/nether/tree/c34722d42678a034e3546cbd6ff9774697f5351b), release v3.6.3; see [upstream notice](licenses/nether.md) | [CC BY-SA 4.0](licenses/CC-BY-SA-4.0.txt) |

Astrobe converted and resampled the music from its original recordings.
No code from these mods is included.
