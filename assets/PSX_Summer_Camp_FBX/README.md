# PSX Summer Camp

A 1980s children's camp at a forest lake, out of season, with fog on the water: Camp Mourning Dove on Loon Hollow Lake, in the style of late-90s survival horror. Build log cabins, a mess hall and an office from one snapping kit, lay out road, trails, lawns and the shore with its jetty, and fill the woods with spruces and birches. The lights are still on, but one cabin has been nailed shut from the outside, and somebody has hung paper masks along the trail.

**177 low-poly models** (88,142 triangles in total), **310 PS1-style textures**, 41 moving parts, PS1 shaders for Godot 4 and Unity and a ready-made example level.

## Contents

- **Building Kit (55):** Log walls and barn-red board walls, both panelled inside, with doors, windows, corners, posts, gables and mossy, weathered or broken versions; partitions; a shingle roof with eaves, slopes, verges and ridge; roof trusses, floors, foundation, a covered porch with railings, steps, and doors and windows to fit, whole, broken, boarded up or lit from inside.
- **Terrain Kit (28):** Ground tiles that join on all sides: forest floor in two versions, lawn (plain and with bare patches) with edges and corners, footpath with curve, fork and end, gravel road, lake shore with both corners, lake bed, water, and a slope of 1.12 m with corners and steps.
- **Trail and Jetty Kit (10):** Rail fence with posts and a gate that opens, and a jetty with decks (one with broken planks), posts, ladder and ramp.
- **Trees and Plants (18):** Spruces in four sizes, a dead one and a fallen one, three birches, bush, fern, reeds, grass, a mossy log, a stump and rocks.
- **Landmarks (8):** A walk-in cabin as one piece, the camp gate, a lookout tower with stairs to the top, a post carved with four animals, a school bus with a door and wheels that move, a rowing boat with motor, a rack of canoes and a phone box.
- **Cabins and Office (14):** Bunk bed, bunks piled up as a barricade, mattress, sleeping bag, footlocker, backpack, chair, wood stove, ranger's desk, radio set, map board, first-aid box and lanterns, lit and dead.
- **Mess Hall and Kitchen (8):** Long tables and benches, serving counter, range, fridge, pantry shelf, a big pot and enamel mugs.
- **Lake (4):** Canoe, paddle, life vest and a post with a lifebuoy.
- **Grounds (14):** Picnic table, log bench, fire ring cold and burning, tent whole and slashed, swings, tyre swing, archery target, bow, flagpole, notice board, yard light and trash can.
- **Tools and Firewood (4):** Firewood stack, axe, chainsaw and fuel can.
- **Masks (4):** Paper masks of a fox, an owl and a stag, and a post they are nailed to.
- **Signs (10):** Signpost, name boards for four cabins, mess hall and office, No Swimming, Closed, and a poster for someone who is missing.
- **Example level:** The whole camp at the lake: gate and gravel road with the school bus, camp office with radio desk and porch, mess hall with kitchen, three cabins built from the kit and the one-piece cabin, the lawn with campfire, flagpole and swings, jetty and boats, archery range, tents, and the trail with the masks that ends at the lookout tower. As `Example_Level/PSX_Summer_Camp_Example_Level.glb` and `.fbx`, and as a second scene with lights and cameras in the Blender file. The sky comes as a picture in `Textures`: set it as the background in your engine.

## Building with the kit

Everything snaps to a 2 x 2 m grid. Walls are 2.80 m high and 0.16 m thick, partitions 0.12 m. Door openings are 1.00 x 2.24 m, window openings 1.00 x 1.12 m, the wide opening 2.00 x 2.24 m. Floors lie 0.32 m above the ground on the foundation; the steps are one tread of 0.16 m, so you go up ground, step, floor. The roof rises 1.12 m on every 2 m, for buildings 4 or 8 m deep and as long as you like. Ground tiles are 4 x 4 and 8 x 8 m: lawn and forest floor of 4 m are close to level, so that buildings stand well on them, those of 8 m roll a little; the lake surface lies 0.30 m below the ground, the lake bed 0.80 m.

- **Walls:** the origin is on the floor at the left end, the piece runs 2 m to the right and is centred on the grid line. Fronts face -Y in Blender and +Z in glTF.
- **Floors and ceilings:** the origin is a corner of the tile. The top of a floor and the underside of a ceiling are at height 0, so a ceiling goes to the wall height.
- **Corner posts and columns** stand on the grid points and cover the joints between walls.
- **Props** have their origin on the ground, on the wall behind them or on the ceiling above them, depending on where they belong (`stands_on` in `asset_manifest.json`).

## Moving parts

Doors, drawers, lids, wheels and the like are child objects with their origin on the hinge, the runner or the axle, so you can turn or slide them as they are. In the GLB files every part carries its range as custom data (glTF `extras`): `open_deg` with `axis`, or `slide` in metres. The same list is in `asset_manifest.json`.

## Engines

- **Godot 4:** copy the `GLB` folder into your project and drag the models into your scene. Textures are inside, sharp pixel filtering is already on, and every moving part is a node of its own. `Example_Level/PSX_Summer_Camp_Example_Level.glb` opens as one scene; add your own lights. The PS1 materials and the low-resolution screen are in `Shaders/Godot4`. For collision, choose a physics shape in the import settings of the model.
- **Unity:** use the FBX files, set the textures to Point and no compression, and take the materials from `Shaders/Unity` (Universal Render Pipeline and Built-in).
- **Everything else:** any engine or program that reads GLB, FBX or OBJ.

## Technical details

- **Formats:** GLB (textures inside), FBX (textures embedded), OBJ + MTL, and a Blender 5 `.blend` with every model marked as an asset for the Asset Browser.
- **Scale:** 1 unit = 1 metre.
- **Textures:** 175 model textures, 38 shared ones for screens, signs, glass and cut-outs, and 97 tileable materials for your own walls, floors and props. 64 to 1024 pixels, up to 48 colours each, as PNG.
- **Look:** use point / nearest filtering and no texture compression. All materials are matte.
- **Cut-outs** (alpha clip / masked, two-sided): `T_Birch_Branch`, `T_Bush`, `T_Dead_Branch`, `T_Fern`, `T_Fern_Dry`, `T_Grass_Tuft`, `T_Pine_Branch`, `T_Pine_Branch_B`, `T_Reeds`.
- **See-through** (alpha blend): `T_GlassDirty`.
- **Glowing** (emissive): `T_Flame`, `T_Lamp_Glow`, `T_Lamp_Glow_Orange`, `T_Window_Lit`.
- **Buildings:** walls stand on the grid lines, on top of the foundation. The log corner with its crossed ends goes on outer corners; the plain post closes inner corners, T joints and free ends. The one board post does all of these.
- **Roof:** one row of eaves for a building 4 m deep, eaves and one row of slopes on each side for 8 m, then the ridge. The verge pieces cover the open roof edge over the gables, the ridge end closes the ridge.
- **Where the pieces go:** doors and windows have their origin in the middle of the opening, at floor height. Porch decks, posts, beams and rails go at floor height too. Eaves, eave verges and gables sit at wall height, 2.80 m above the floor; slopes and slope verges 1.12 m higher; the ridge 1.12 m above wall height on a building 4 m deep, 2.24 m on one 8 m deep.
- **Porch:** leave out `KIT_Foundation` on the side where a porch deck joins the wall; the deck takes its place.
- **Faces in one plane:** if your engine shows two faces flickering at the roof, move the ridge and its end pieces 7 mm along the ridge and lift log gables by 2 mm.
- **Trees and plants** use cut-out leaves with hard edges, seen from both sides, so they need no blending.
- **Fog:** a cold grey-green (around #66737A) from 7 to 40 m gives the look of the pictures.
- **Shaders:** `Shaders/` holds PS1-style materials with wobbling vertices and warped textures and a low-resolution 15-bit screen effect. See `Shaders/README_Shaders.txt`.

## Asset list

### Building Kit (55)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `KIT_Board_Gable_4m` | 64 | 4.00 x 0.17 x 1.12 | - |
| `KIT_Board_Gable_8m` | 256 | 8.00 x 0.26 x 2.24 | - |
| `KIT_Board_Post` | 28 | 0.24 x 0.24 x 2.80 | - |
| `KIT_Board_Wall_A` | 164 | 2.00 x 0.17 x 2.80 | - |
| `KIT_Board_Wall_Door` | 340 | 2.00 x 0.17 x 2.80 | - |
| `KIT_Board_Wall_Half` | 164 | 1.00 x 0.17 x 2.80 | - |
| `KIT_Board_Wall_Opening_4m` | 340 | 4.00 x 0.17 x 2.80 | - |
| `KIT_Board_Wall_Torn` | 664 | 2.00 x 0.18 x 2.80 | - |
| `KIT_Board_Wall_Weathered` | 488 | 2.00 x 0.19 x 2.80 | - |
| `KIT_Board_Wall_Window` | 352 | 2.00 x 0.17 x 2.80 | - |
| `KIT_Door_Barn` | 632 | 2.16 x 0.33 x 2.31 | 2 leaves |
| `KIT_Door_Double` | 960 | 2.16 x 0.31 x 2.31 | 2 leaves |
| `KIT_Door_Nailed_Shut` | 780 | 1.45 x 0.29 x 2.31 | - |
| `KIT_Door_Plank` | 640 | 1.16 x 0.31 x 2.31 | leaf |
| `KIT_Floor_Boards_A` | 12 | 2.00 x 2.00 x 0.06 | - |
| `KIT_Floor_Boards_Broken` | 280 | 2.00 x 2.00 x 0.21 | - |
| `KIT_Floor_Boards_Stained` | 12 | 2.00 x 2.00 x 0.06 | - |
| `KIT_Foundation` | 296 | 2.00 x 0.17 x 0.32 | - |
| `KIT_Foundation_Half` | 152 | 1.00 x 0.17 x 0.32 | - |
| `KIT_Foundation_Post` | 156 | 0.56 x 0.56 x 0.32 | - |
| `KIT_Inner_Post` | 28 | 0.19 x 0.19 x 2.80 | - |
| `KIT_Inner_Wall` | 12 | 2.00 x 0.12 x 2.80 | - |
| `KIT_Inner_Wall_Door` | 44 | 2.00 x 0.12 x 2.80 | - |
| `KIT_Inner_Wall_Half` | 12 | 1.00 x 0.12 x 2.80 | - |
| `KIT_Log_Corner` | 532 | 0.55 x 0.54 x 2.80 | - |
| `KIT_Log_Gable_4m` | 84 | 4.00 x 0.18 x 1.12 | - |
| `KIT_Log_Post` | 28 | 0.24 x 0.24 x 2.80 | - |
| `KIT_Log_Wall_A` | 208 | 2.00 x 0.18 x 2.80 | - |
| `KIT_Log_Wall_Broken` | 1040 | 2.00 x 0.18 x 2.80 | - |
| `KIT_Log_Wall_Door` | 428 | 2.00 x 0.18 x 2.80 | - |
| `KIT_Log_Wall_Half` | 208 | 1.00 x 0.18 x 2.80 | - |
| `KIT_Log_Wall_Mossy` | 340 | 2.00 x 0.18 x 2.80 | - |
| `KIT_Log_Wall_Window` | 440 | 2.00 x 0.18 x 2.80 | - |
| `KIT_Porch_Beam` | 28 | 2.00 x 0.17 x 0.17 | - |
| `KIT_Porch_Deck` | 128 | 2.00 x 2.00 x 0.32 | - |
| `KIT_Porch_Deck_Half` | 88 | 2.00 x 1.00 x 0.32 | - |
| `KIT_Porch_Post` | 52 | 0.92 x 0.16 x 2.65 | - |
| `KIT_Porch_Rail` | 168 | 2.00 x 0.07 x 0.79 | - |
| `KIT_Porch_Rail_Half` | 104 | 1.00 x 0.07 x 0.79 | - |
| `KIT_Porch_Rail_Post` | 28 | 0.12 x 0.12 x 1.02 | - |
| `KIT_Roof_Eave` | 124 | 2.00 x 2.51 x 1.60 | - |
| `KIT_Roof_Ridge` | 20 | 2.00 x 0.48 x 0.19 | - |
| `KIT_Roof_Ridge_End` | 92 | 0.62 x 0.48 x 0.52 | - |
| `KIT_Roof_Slope` | 60 | 2.00 x 2.00 x 1.38 | - |
| `KIT_Roof_Slope_Hole` | 364 | 2.00 x 2.00 x 1.38 | - |
| `KIT_Roof_Verge_Eave_Left` | 104 | 0.42 x 2.51 x 1.70 | - |
| `KIT_Roof_Verge_Eave_Right` | 104 | 0.42 x 2.51 x 1.70 | - |
| `KIT_Roof_Verge_Slope_Left` | 72 | 0.42 x 2.00 x 1.41 | - |
| `KIT_Roof_Verge_Slope_Right` | 72 | 0.42 x 2.00 x 1.41 | - |
| `KIT_Steps` | 80 | 1.30 x 0.36 x 0.16 | - |
| `KIT_Truss_8m` | 152 | 8.00 x 0.13 x 2.15 | - |
| `KIT_Window` | 384 | 1.24 x 0.41 x 1.29 | sash |
| `KIT_Window_Boarded` | 816 | 1.41 x 0.41 x 1.29 | sash |
| `KIT_Window_Broken` | 456 | 1.24 x 0.41 x 1.29 | sash |
| `KIT_Window_Lit` | 384 | 1.24 x 0.41 x 1.29 | sash |

### Terrain Kit (28)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `TER_Bank_4m` | 346 | 4.00 x 4.00 x 1.42 | - |
| `TER_Bank_Corner_In` | 296 | 4.00 x 4.00 x 1.42 | - |
| `TER_Bank_Corner_Out` | 302 | 4.00 x 4.00 x 1.42 | - |
| `TER_Bank_Steps` | 734 | 4.00 x 4.00 x 1.42 | - |
| `TER_Forest_4m` | 142 | 4.00 x 4.00 x 0.31 | - |
| `TER_Forest_8m` | 318 | 8.00 x 8.00 x 0.43 | - |
| `TER_Forest_Mossy_8m` | 434 | 8.00 x 8.00 x 0.82 | - |
| `TER_Grass_4m` | 78 | 4.00 x 4.00 x 0.30 | - |
| `TER_Grass_8m` | 222 | 8.00 x 8.00 x 0.38 | - |
| `TER_Grass_Corner_In_4m` | 142 | 4.00 x 4.00 x 0.31 | - |
| `TER_Grass_Corner_Out_4m` | 142 | 4.00 x 4.00 x 0.32 | - |
| `TER_Grass_Edge_4m` | 142 | 4.00 x 4.00 x 0.31 | - |
| `TER_Grass_Patchy_4m` | 78 | 4.00 x 4.00 x 0.31 | - |
| `TER_Lake_Bed_8m` | 346 | 8.00 x 8.00 x 0.77 | - |
| `TER_Path_Curve` | 344 | 4.00 x 4.00 x 0.48 | - |
| `TER_Path_End` | 344 | 4.00 x 4.00 x 0.50 | - |
| `TER_Path_Fork` | 338 | 4.00 x 4.00 x 0.49 | - |
| `TER_Path_Straight` | 338 | 4.00 x 4.00 x 0.52 | - |
| `TER_Path_To_Grass` | 220 | 4.00 x 4.00 x 0.46 | - |
| `TER_Road_Curve` | 222 | 4.00 x 4.00 x 0.37 | - |
| `TER_Road_End` | 306 | 4.00 x 4.00 x 0.53 | - |
| `TER_Road_Straight` | 188 | 4.00 x 4.00 x 0.37 | - |
| `TER_Road_To_Path` | 306 | 4.00 x 4.00 x 0.66 | - |
| `TER_Shore_4m` | 436 | 4.00 x 4.00 x 1.10 | - |
| `TER_Shore_Corner_In` | 346 | 4.00 x 4.00 x 1.17 | - |
| `TER_Shore_Corner_Out` | 342 | 4.00 x 4.00 x 1.10 | - |
| `TER_Water_4m` | 12 | 4.00 x 4.00 x 0.02 | - |
| `TER_Water_8m` | 12 | 8.00 x 8.00 x 0.02 | - |

### Trail and Jetty Kit (10)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `KIT_Fence_Gate` | 376 | 1.92 x 0.14 x 0.86 | leaf |
| `KIT_Fence_Post` | 76 | 0.16 x 0.16 x 1.16 | - |
| `KIT_Fence_Rail` | 84 | 2.00 x 0.10 x 0.66 | - |
| `KIT_Fence_Rail_Half` | 84 | 1.00 x 0.10 x 0.66 | - |
| `KIT_Jetty_Deck` | 116 | 2.00 x 2.00 x 1.16 | - |
| `KIT_Jetty_Deck_Broken` | 288 | 2.00 x 2.00 x 1.16 | - |
| `KIT_Jetty_Deck_Half` | 116 | 2.00 x 1.00 x 1.16 | - |
| `KIT_Jetty_Ladder` | 220 | 0.58 x 0.48 x 1.97 | - |
| `KIT_Jetty_Post` | 410 | 0.30 x 0.25 x 2.02 | - |
| `KIT_Jetty_Ramp` | 108 | 2.00 x 2.00 x 0.29 | - |

### Trees and Plants (18)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `NAT_Birch_Dead` | 360 | 3.00 x 2.32 x 6.40 | - |
| `NAT_Birch_Large` | 1176 | 6.20 x 6.93 x 9.33 | - |
| `NAT_Birch_Young` | 644 | 3.11 x 2.29 x 3.96 | - |
| `NAT_Boulder_Large` | 214 | 3.04 x 2.17 x 1.44 | - |
| `NAT_Bush` | 196 | 1.89 x 2.03 x 1.31 | - |
| `NAT_Fern` | 206 | 1.44 x 1.33 x 0.48 | - |
| `NAT_Grass_Tuft` | 48 | 0.55 x 0.55 x 0.45 | - |
| `NAT_Log_Mossy` | 418 | 3.02 x 0.76 x 0.56 | - |
| `NAT_Reeds` | 52 | 1.11 x 1.45 x 1.72 | - |
| `NAT_Rock_Medium` | 110 | 1.15 x 0.90 x 0.69 | - |
| `NAT_Rocks_Small` | 176 | 0.70 x 0.48 x 0.22 | - |
| `NAT_Spruce_Dead` | 536 | 3.97 x 3.45 x 7.50 | - |
| `NAT_Spruce_Fallen` | 906 | 8.13 x 3.09 x 2.03 | - |
| `NAT_Spruce_Giant` | 1224 | 6.24 x 5.91 x 13.15 | - |
| `NAT_Spruce_Large` | 1140 | 4.68 x 4.77 x 9.10 | - |
| `NAT_Spruce_Medium` | 856 | 3.29 x 3.34 x 6.24 | - |
| `NAT_Spruce_Young` | 448 | 1.92 x 2.04 x 3.47 | - |
| `NAT_Stump` | 152 | 0.66 x 0.89 x 0.56 | - |

### Landmarks (8)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `HERO_Cabin` | 6124 | 5.06 x 7.74 x 4.52 | door, 3 sashes |
| `HERO_Camp_Gate` | 2262 | 6.90 x 1.11 x 3.92 | barrier |
| `HERO_Canoe_Rack` | 1864 | 1.96 x 4.61 x 2.06 | - |
| `HERO_Carved_Animal_Post` | 2220 | 1.96 x 1.12 x 3.76 | - |
| `HERO_Lookout_Tower` | 2872 | 5.16 x 5.16 x 11.79 | - |
| `HERO_Phone_Box` | 1108 | 1.06 x 1.06 x 2.38 | door |
| `HERO_Rowing_Boat_Motor` | 2814 | 1.43 x 4.01 x 1.01 | motor |
| `HERO_School_Bus` | 5984 | 2.77 x 7.82 x 2.78 | door, 2 wheel fronts, 2 wheel rears |

### Cabins and Office (14)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `FURN_Bunk_Bed` | 864 | 2.02 x 0.96 x 1.72 | - |
| `FURN_Bunks_Barricade` | 642 | 2.11 x 1.89 x 1.21 | - |
| `FURN_Chair` | 300 | 0.40 x 0.43 x 0.90 | - |
| `FURN_Mattress` | 166 | 1.90 x 0.81 x 0.12 | - |
| `FURN_Ranger_Desk` | 1208 | 1.50 x 0.72 x 0.77 | 6 drawers |
| `FURN_Wood_Stove` | 1078 | 0.98 x 0.90 x 2.31 | door |
| `PROP_Backpack` | 808 | 0.44 x 0.33 x 0.61 | - |
| `PROP_First_Aid_Box` | 292 | 0.34 x 0.15 x 0.29 | door |
| `PROP_Footlocker` | 492 | 0.89 x 0.46 x 0.41 | lid |
| `PROP_Lantern_Dead` | 474 | 0.18 x 0.16 x 0.35 | bail |
| `PROP_Lantern_Lit` | 522 | 0.18 x 0.16 x 0.35 | bail |
| `PROP_Map_Board` | 256 | 1.10 x 0.03 x 0.85 | - |
| `PROP_Radio_Set` | 546 | 0.51 x 0.47 x 0.62 | - |
| `PROP_Sleeping_Bag` | 248 | 1.91 x 0.75 x 0.20 | - |

### Mess Hall and Kitchen (8)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `FURN_Fridge` | 788 | 0.72 x 0.72 x 1.63 | door |
| `FURN_Mess_Bench` | 196 | 2.30 x 0.31 x 0.46 | - |
| `FURN_Mess_Table` | 644 | 2.41 x 0.77 x 0.74 | - |
| `FURN_Pantry_Shelf` | 1612 | 1.30 x 0.38 x 1.90 | - |
| `FURN_Range` | 1572 | 1.12 x 0.78 x 1.30 | 2 ovens |
| `FURN_Serving_Counter` | 660 | 2.40 x 0.92 x 1.34 | - |
| `PROP_Enamel_Mug` | 272 | 0.12 x 0.09 x 0.09 | - |
| `PROP_Pot_Large` | 392 | 0.45 x 0.37 x 0.31 | lid |

### Lake (4)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `PROP_Canoe` | 676 | 0.88 x 4.61 x 0.58 | - |
| `PROP_Life_Vest` | 248 | 0.41 x 0.64 x 0.11 | - |
| `PROP_Lifebuoy_Post` | 804 | 0.68 x 0.37 x 1.70 | - |
| `PROP_Paddle` | 120 | 1.45 x 0.04 x 0.16 | - |

### Grounds (14)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `FURN_Log_Bench` | 120 | 1.90 x 0.52 x 0.42 | - |
| `FURN_Picnic_Table` | 528 | 1.81 x 1.67 x 0.76 | - |
| `LIGHT_Yard_Light` | 398 | 0.59 x 1.33 x 5.40 | - |
| `PROP_Archery_Target` | 728 | 1.19 x 1.58 x 1.67 | - |
| `PROP_Bow` | 194 | 1.50 x 0.22 x 0.04 | - |
| `PROP_Fire_Ring` | 726 | 1.54 x 1.48 x 0.38 | - |
| `PROP_Fire_Ring_Lit` | 1096 | 1.54 x 1.48 x 0.72 | - |
| `PROP_Flagpole` | 416 | 1.29 x 0.65 x 7.11 | flag |
| `PROP_Notice_Board` | 558 | 1.99 x 0.76 x 2.23 | - |
| `PROP_Swing_Set` | 708 | 3.44 x 1.75 x 2.47 | 2 swings |
| `PROP_Tent` | 668 | 2.33 x 4.11 x 1.38 | - |
| `PROP_Tent_Slashed` | 840 | 2.40 x 4.11 x 1.38 | - |
| `PROP_Trash_Can` | 612 | 0.65 x 0.60 x 0.79 | lid |
| `PROP_Tyre_Swing` | 480 | 0.70 x 0.22 x 2.43 | - |

### Tools and Firewood (4)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `PROP_Axe` | 108 | 0.75 x 0.20 x 0.03 | - |
| `PROP_Chainsaw` | 424 | 0.87 x 0.20 x 0.26 | - |
| `PROP_Firewood_Stack` | 1560 | 2.03 x 0.56 x 1.28 | - |
| `PROP_Fuel_Can` | 320 | 0.28 x 0.18 x 0.36 | - |

### Masks (4)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `PROP_Mask_Fox` | 368 | 0.26 x 0.16 x 0.34 | - |
| `PROP_Mask_Owl` | 312 | 0.27 x 0.10 x 0.33 | - |
| `PROP_Mask_Post` | 1522 | 0.57 x 0.49 x 2.18 | - |
| `PROP_Mask_Stag` | 460 | 0.41 x 0.13 x 0.53 | - |

### Signs (10)

| Model | Tris | Size W x D x H (m) | Moving parts |
| --- | ---: | --- | --- |
| `PROP_Signpost` | 376 | 1.23 x 0.52 x 2.42 | - |
| `SIGN_Cabin_Heron` | 100 | 0.67 x 0.04 x 0.20 | - |
| `SIGN_Cabin_Loon` | 100 | 0.67 x 0.04 x 0.20 | - |
| `SIGN_Cabin_Marten` | 100 | 0.67 x 0.04 x 0.20 | - |
| `SIGN_Cabin_Otter` | 100 | 0.67 x 0.04 x 0.20 | - |
| `SIGN_Camp_Office` | 140 | 1.63 x 0.04 x 0.45 | - |
| `SIGN_Closed` | 188 | 1.03 x 0.12 x 1.35 | - |
| `SIGN_Mess_Hall` | 140 | 2.03 x 0.04 x 0.55 | - |
| `SIGN_No_Swimming` | 188 | 0.93 x 0.12 x 1.45 | - |
| `SIGN_Poster_Missing` | 156 | 0.30 x 0.02 x 0.33 | - |

## Licence

Commercial and personal use, no attribution needed. No resale or redistribution of the raw files. See `LICENSE.txt`.
