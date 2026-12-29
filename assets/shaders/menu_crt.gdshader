shader_type canvas_item;

void fragment() {
	vec2 p = FRAGCOORD.xy;
	float scan = step(3.0, mod(p.y, 6.0)) * 0.20;
	float dith = step(0.5, mod(floor(p.x / 6.0) + floor(p.y / 6.0), 2.0)) * 0.16;
	vec2 q = (UV - vec2(0.5, 0.45)) * vec2(1.2, 0.9);
	float vig = smoothstep(0.55, 1.0, length(q)) * 0.5;
	float a = 1.0 - (1.0 - scan) * (1.0 - dith) * (1.0 - vig);
	COLOR = vec4(0.0, 0.0, 0.0, a);
}