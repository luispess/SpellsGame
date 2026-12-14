shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec4 base_color : source_color = vec4(0.68, 0.30, 0.92, 1.0);
uniform vec4 glow_color : source_color = vec4(0.84, 0.52, 1.0, 1.0);
uniform float pulse_speed : hint_range(0.2, 6.0) = 2.0;
uniform float pulse_intensity : hint_range(0.3, 4.0) = 1.65;
uniform float phase_offset : hint_range(0.0, 6.28) = 0.0;
uniform float alpha_val : hint_range(0.5, 1.0) = 0.92;

void fragment() {
	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 2.2);
	float pulse = 0.72 + 0.28 * sin(TIME * pulse_speed + phase_offset);

	ALBEDO = mix(base_color.rgb, glow_color.rgb, fresnel * 0.7);
	ROUGHNESS = 0.14;
	SPECULAR = 0.9;
	METALLIC = 0.15;
	ALPHA = alpha_val;
	EMISSION = glow_color.rgb * (0.55 + fresnel * 1.1) * pulse * pulse_intensity;
}
