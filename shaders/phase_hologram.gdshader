shader_type spatial;
render_mode blend_add, depth_draw_opaque, cull_disabled, unshaded;

uniform vec4 holo_color : source_color = vec4(0.68, 0.34, 1.0, 1.0);
uniform float active_alpha : hint_range(0.05, 1.0) = 0.78;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float scan = 0.65 + 0.35 * sin(world_pos.y * 12.0 + TIME * 5.0);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.8);
	ALBEDO = holo_color.rgb * (1.2 + fresnel);
	ALPHA = clamp((scan * 0.55 + fresnel * 0.55) * active_alpha, 0.08, 0.95);
}
