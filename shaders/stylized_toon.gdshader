shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.32, 0.26, 0.42, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.88, 0.62, 1.0);
uniform float rim_power : hint_range(0.5, 8.0) = 3.2;
uniform float rim_strength : hint_range(0.0, 1.5) = 0.42;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_strength : hint_range(0.0, 8.0) = 0.0;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.85;
uniform float wind_strength : hint_range(0.0, 0.4) = 0.0;
uniform float wind_speed : hint_range(0.0, 5.0) = 1.6;
uniform float color_variation : hint_range(0.0, 0.2) = 0.04;

varying vec3 world_pos;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	if (wind_strength > 0.001) {
		float sway = sin(TIME * wind_speed + VERTEX.x * 1.7 + VERTEX.z * 1.3 + MODEL_MATRIX[3].x);
		float height_mask = clamp(VERTEX.y * 0.5 + 0.5, 0.0, 1.5);
		VERTEX.x += sway * wind_strength * height_mask;
		VERTEX.z += cos(TIME * wind_speed * 0.8 + VERTEX.z) * wind_strength * 0.6 * height_mask;
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float grain = (hash12(floor(world_pos.xz * 8.0)) - 0.5) * color_variation;
	ALBEDO = clamp(albedo_color.rgb + vec3(grain), 0.0, 1.0);
	ROUGHNESS = roughness_val;
	METALLIC = 0.02;
	EMISSION = emission_color.rgb * emission_strength;
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	float band1 = smoothstep(-0.12, 0.02, ndotl);
	float band2 = smoothstep(0.32, 0.48, ndotl);
	float cel = mix(0.0, 0.72, band1) + mix(0.0, 0.28, band2);
	cel *= ATTENUATION;

	vec3 lit_tint = mix(shadow_color.rgb * 0.72, vec3(1.05, 1.0, 0.94), cel);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * lit_tint * 0.52;

	float ndotv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - ndotv, rim_power);
	float rim_mask = rim * smoothstep(-0.2, 0.4, ndotl) * ATTENUATION;
	DIFFUSE_LIGHT += rim_color.rgb * rim_mask * rim_strength * LIGHT_COLOR;
}
