================================================================================
  PSX SUMMER CAMP - PS1 SHADERS
================================================================================

The models look right with plain point filtering. These shaders add the rest of the
PS1 feel while the game runs: wobbling vertices, warped textures and a low-resolution
screen with 15-bit colour.

Which textures need more than the plain material:
  Cut-outs (alpha clip, two-sided):  T_Birch_Branch, T_Bush, T_Dead_Branch, T_Fern, T_Fern_Dry, T_Grass_Tuft, T_Pine_Branch, T_Pine_Branch_B, T_Reeds
  Soft edges (alpha blend):          none in this pack
  See-through (alpha blend):         T_GlassDirty
  Glowing (emissive):                T_Flame, T_Lamp_Glow, T_Lamp_Glow_Orange, T_Window_Lit


1. GODOT 4  (Shaders/Godot4/)
-----------------------------
  psx_lit.gdshader
    - Make a ShaderMaterial, assign the shader, set `albedo_tex` to the model's texture.
    - `snap_resolution` 320 x 240 is the classic wobble; larger numbers calm it down.
    - `affine_amount` warps the textures: 0 = off, 1 = like the console.
    - Cut-outs (leaves, nets, cobwebs): turn on `use_cutout`, they are then seen from both
      sides. Screens, signs and lamps: raise `glow`.
  psx_glass.gdshader
    - The same for glass; `opacity` sets how much you see of the glass itself.
    - Pictures with soft edges: use this one with `opacity` 1.
  psx_screen.gdshader
    - CanvasLayer > ColorRect (Anchors Preset: Full Rect) > ShaderMaterial with this shader.
    - `target_resolution` 320 x 240 to 640 x 480. `dither_strength` adds the console's
      4 x 4 pattern (0 = off).
  Without the shaders: the GLB files already ask for nearest filtering.


2. UNITY  (Shaders/Unity/)
--------------------------
  PSX_Summer_Camp_Lit.shader          for the Universal Render Pipeline and the Built-in pipeline
    - Copy it into your project and choose  PSX_Summer_Camp / PSX Lit  on your materials.
    - `Cut-out` 0.5 and `Faces` Off for the cut-outs, `Glow` 1 for the glowing textures.
  PSX_Summer_Camp_Lit_Glass.shader    the same for glass, and for pictures with soft edges (opacity 1)
  Texture import settings (select them all at once):
        Filter Mode = Point (no filter)
        Compression = None


3. UNREAL ENGINE 5
------------------
  - Import the FBX files (the textures are inside).
  - Select the imported textures, open them in the Property Matrix and set
        Filter = Nearest
        Compression Settings = UserInterface2D (RGBA)
  - Cut-outs: Blend Mode = Masked, Two Sided on. Glass and soft edges:
    Blend Mode = Translucent.
  - Glowing textures: connect the texture to Emissive Color as well.


4. FOG
------
  a cold grey-green (around #66737A) from 7 to 40 m gives the look of the pictures.
  Godot: WorldEnvironment > Fog, mode Depth.  Unity: Lighting > Environment > Fog, Linear.
