// PSX-style surface shader for The Fighter: vertex snapping to a low-res
// grid, affine (perspective-uncorrected) texture mapping, 5-bit color
// quantization with 4x4 Bayer dithering, nearest-neighbour filtering.
// Apply as a ShaderMaterial override on low-poly meshes; pair with
// unshaded/flat lighting for the full retro look.
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;

// --- texture ---
uniform sampler2D albedo_tex : source_color, filter_nearest, repeat_enable;
uniform vec4 modulate : source_color = vec4(1.0);
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.5;

// --- vertex snap (PSX rendered at ~320x240) ---
uniform bool snap_enabled = true;
uniform vec2 snap_resolution = vec2(320.0, 240.0);

// --- affine texture mapping ---
uniform bool affine_mapping = true;

// --- color depth / dithering ---
uniform float color_levels : hint_range(2.0, 64.0) = 32.0; // 32 = 5-bit PSX
uniform float dither_strength : hint_range(0.0, 1.0) = 1.0;

// 4x4 Bayer matrix as columns, normalized to [0, 1).
const mat4 BAYER4 = mat4(
	vec4(0.0, 12.0, 3.0, 15.0),
	vec4(8.0, 4.0, 11.0, 7.0),
	vec4(2.0, 14.0, 1.0, 13.0),
	vec4(10.0, 6.0, 9.0, 5.0)
) / 16.0;

varying vec3 v_uv_w; // xy = UV * clip.w, z = clip.w

void vertex() {
	vec4 view_pos = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 clip_pos = PROJECTION_MATRIX * view_pos;

	if (snap_enabled && clip_pos.w > 0.0) {
		// Snap NDC to the virtual pixel grid, then undo the projection
		// for xy so lighting/normals stay consistent with the new position.
		vec2 snapped = floor(clip_pos.xy / clip_pos.w * snap_resolution + 0.5)
				/ snap_resolution * clip_pos.w;
		view_pos.xy = snapped / vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1]);
		VERTEX = (inverse(MODELVIEW_MATRIX) * view_pos).xyz;
		clip_pos = PROJECTION_MATRIX * view_pos;
	}

	if (affine_mapping) {
		v_uv_w = vec3(UV * clip_pos.w, clip_pos.w);
	} else {
		v_uv_w = vec3(UV, 1.0);
	}
}

void fragment() {
	vec2 uv = v_uv_w.xy / v_uv_w.z;
	vec4 tex = texture(albedo_tex, uv) * modulate;
	if (tex.a < alpha_scissor) {
		discard;
	}

	// Quantize with ordered dithering to hide banding, PSX-style.
	ivec2 bp = ivec2(mod(FRAGCOORD.xy, 4.0));
	float d = (BAYER4[bp.x][bp.y] - 0.5) * dither_strength;
	vec3 col = floor(tex.rgb * (color_levels - 1.0) + 0.5 + d) / (color_levels - 1.0);

	ALBEDO = clamp(col, 0.0, 1.0);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
}
