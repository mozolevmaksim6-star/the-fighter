shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_never, diffuse_lambert, specular_disabled, shadows_disabled;

// PS1-style glass for Godot 4: the same vertex snapping and texture warp as psx_lit, blended.

uniform sampler2D albedo_tex : source_color, filter_nearest, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float opacity : hint_range(0.0, 1.0) = 0.45;
uniform vec2 snap_resolution = vec2(320.0, 240.0);
uniform float snap_amount : hint_range(0.0, 1.0) = 1.0;
uniform float affine_amount : hint_range(0.0, 1.0) = 0.5;

varying vec3 warped;

// Moves a vertex to the nearest point of a coarse screen grid. It slides along its own face on the way,
// so papers, labels and stains stay in front of what they lie on.
vec4 wobble(vec3 view, vec3 normal, mat4 projection) {
	vec4 clip = projection * vec4(view, 1.0);
	if (clip.w > 0.05) {
		vec2 ndc = clip.xy / clip.w;
		vec2 snapped = (floor((ndc * 0.5 + 0.5) * snap_resolution + 0.5) / snap_resolution) * 2.0 - 1.0;
		vec3 moved = view;
		moved.xy += (snapped - ndc) * snap_amount * clip.w / vec2(projection[0][0], projection[1][1]);
		float along = dot(normal, moved);
		if (projection[3][3] < 0.5 && abs(along) > 0.0001) {
			moved *= clamp(dot(normal, view) / along, 0.9, 1.1);
		}
		clip = projection * vec4(moved, 1.0);
	}
	return clip;
}

void vertex() {
	vec4 clip = wobble((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, MODELVIEW_NORMAL_MATRIX * NORMAL, PROJECTION_MATRIX);
	POSITION = clip;
	float w = max(clip.w, 0.05);
	warped = vec3(UV * w, w);
}

void fragment() {
	vec2 uv = mix(UV, warped.xy / warped.z, affine_amount);
	vec4 tex = texture(albedo_tex, uv) * tint;
	ALBEDO = tex.rgb * COLOR.rgb;
	ALPHA = opacity * tex.a;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
}
