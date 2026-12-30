shader_type canvas_item;

// Full-screen effect for Godot 4: low resolution and 15-bit colour, with the console's 4 x 4 dither if you want it.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec2 target_resolution = vec2(427.0, 240.0);
uniform float colour_steps : hint_range(4.0, 256.0) = 32.0;
uniform float dither_strength : hint_range(0.0, 1.0) = 0.0;

const float PATTERN[16] = {
	-4.0, 0.0, -3.0, 1.0,
	2.0, -2.0, 3.0, -1.0,
	-3.0, 1.0, -4.0, 0.0,
	3.0, -1.0, 2.0, -2.0
};

void fragment() {
	vec2 cell = floor(SCREEN_UV * target_resolution);
	vec3 c = texture(screen_tex, (cell + 0.5) / target_resolution).rgb;
	ivec2 p = ivec2(cell) % 4;
	c += PATTERN[p.y * 4 + p.x] / 8.0 / colour_steps * dither_strength;
	COLOR = vec4(round(clamp(c, 0.0, 1.0) * (colour_steps - 1.0)) / (colour_steps - 1.0), 1.0);
}
