shader_type spatial;
render_mode specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.14, 0.16, 0.22, 1.0);
uniform vec4 trim_color : source_color = vec4(0.18, 0.78, 0.95, 1.0);
uniform float grid_scale = 0.5;
uniform float trim_strength : hint_range(0.0, 2.0) = 0.45;
uniform float roughness_val : hint_range(0.05, 1.0) = 0.48;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 g = abs(fract(world_pos * grid_scale - 0.5) - 0.5) / fwidth(world_pos * grid_scale);
	float line = 1.0 - min(min(g.x, g.y), g.z);
	float edge = clamp(line, 0.0, 1.0);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = mix(base_color.rgb, trim_color.rgb * 0.45, edge * 0.35);
	METALLIC = 0.55;
	ROUGHNESS = roughness_val;
	EMISSION = trim_color.rgb * (edge * 0.22 + fresnel * trim_strength);
}
