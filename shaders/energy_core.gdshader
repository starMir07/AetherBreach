shader_type spatial;
render_mode specular_schlick_ggx;

uniform vec4 core_color : source_color = vec4(0.22, 0.88, 1.0, 1.0);
uniform float pulse_speed = 3.0;
uniform float glow_energy = 2.6;

void fragment() {
	float pulse = 0.72 + 0.28 * sin(TIME * pulse_speed);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = core_color.rgb;
	ROUGHNESS = 0.12;
	METALLIC = 0.25;
	EMISSION = core_color.rgb * (glow_energy * pulse + fresnel * 1.5);
}
