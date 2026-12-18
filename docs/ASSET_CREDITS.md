# Asset credits

The Minetest Game textures and models in the table are unmodified copies from
the Debian/Ubuntu `luanti-game-minetest` package version `5.8.0.40.gc7be7c1-4`, whose
upstream revision is `c7be7c1` in
[Minetest Game](https://github.com/luanti-org/minetest_game/tree/c7be7c1).
Texture modifiers used at runtime do not change the distributed files.
The relevant original upstream notices are preserved in [licenses](licenses/).

| Files under `mods/ww_race/` | Upstream source | Credits | License |
| --- | --- | --- | --- |
| `models/carts_cart.b3d` | [carts/models](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/carts/models) | sofar and stujones11 | [CC0 1.0](licenses/CC0-1.0.txt) |
| `textures/carts_cart.png` | [carts/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/carts/textures) | PixelBOX (Gambit) | [CC0 1.0](licenses/CC0-1.0.txt) |
| `models/character.b3d`, `textures/character.png` | [player_api/models](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/player_api/models) | Minetest Game player_api contributors, as listed in the [upstream notice](licenses/minetest_game_player_api.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |
| `textures/default_grass.png`, `default_stone.png`, `default_wood.png`, `default_steel_block.png`, `default_coal_block.png`, `default_river_water.png`, `default_tree.png`, `default_leaves.png`, `default_jungletree.png`, `default_jungleleaves.png`, `default_dirt.png`, `default_desert_stone.png`, `default_dry_grass.png`, `default_sand.png`, `default_desert_sand.png`, `default_dry_shrub.png`, `default_cobble.png`, `default_stone_brick.png`, `default_clay_brick.png`, `default_glass.png` | [default/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/default/textures) | Minetest Game default contributors, as listed in the [upstream notice](licenses/minetest_game_default.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |
| `textures/flowers_rose.png`, `flowers_dandelion_yellow.png`, `flowers_geranium.png`, `flowers_viola.png`, `flowers_tulip.png` | [flowers/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/flowers/textures) | RHRhino, Gambit, yyt16384 and paramat, as listed in the [upstream notice](licenses/minetest_game_flowers.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |
| `textures/sfinv_crafting_arrow.png` | [sfinv/textures](https://github.com/luanti-org/minetest_game/tree/c7be7c1/mods/sfinv/textures) | paramat, as listed in the [upstream notice](licenses/minetest_game_sfinv.txt) | [CC BY-SA 3.0](licenses/CC-BY-SA-3.0.txt) |

The painted track markings are adaptations of the arrow texture, recolored,
resized, divided into tiles and mirrored at runtime, under CC BY-SA 3.0.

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

## Animalia models

The unmodified files `models/animalia_cat.b3d`, `models/animalia_pig.b3d`,
`textures/animalia_cat_1.png`, and `textures/animalia_pig_1.png` are from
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
