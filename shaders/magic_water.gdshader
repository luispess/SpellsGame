shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 shallow_color : source_color = vec4(0.24, 0.84, 0.86, 1.0);
uniform vec4 deep_color : source_color = vec4(0.08, 0.46, 0.62, 1.0);
uniform vec4 foam_color : source_color = vec4(0.92, 0.99, 1.0, 1.0);
uniform vec4 sparkle_color : source_color = vec4(0.58, 0.96, 1.0, 1.0);
uniform float flow_speed : hint_range(0.1, 3.0) = 0.85;
uniform float wave_height : hint_range(0.0, 0.15) = 0.035;
uniform float foam_threshold : hint_range(0.2, 0.95) = 0.72;

varying vec2 v_uv;
varying vec3 v_world;

float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void vertex() {
	v_uv = UV;
	float t = TIME * flow_speed;
	float w1 = sin(VERTEX.x * 2.5 + t * 2.2) * cos(VERTEX.z * 2.0 + t * 1.7);
	VERTEX.y += w1 * wave_height;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 flow_uv1 = v_world.xz * 0.45 + vec2(TIME * flow_speed * 0.25, TIME * flow_speed * 0.55);
	vec2 flow_uv2 = v_world.xz * 0.85 - vec2(TIME * flow_speed * 0.18, TIME * flow_speed * 0.35);

	float n1 = noise2d(flow_uv1 * 3.0);
	float n2 = noise2d(flow_uv2 * 4.5);
	float combined = (n1 + n2) * 0.5;

	float edge_foam = smoothstep(0.36, 0.5, abs(v_uv.x - 0.5));
	float crest_foam = smoothstep(foam_threshold, foam_threshold + 0.14, combined);
	float total_foam = clamp(crest_foam + edge_foam * (0.45 + 0.55 * n2), 0.0, 1.0);

	vec3 water_col = mix(deep_color.rgb, shallow_color.rgb, combined);
	vec3 final_col = mix(water_col, foam_color.rgb, total_foam * 0.85);

	float sparkle = pow(max(combined, 0.0), 6.0) * 1.4;

	ALBEDO = final_col;
	ROUGHNESS = 0.12;
	SPECULAR = 0.85;
	ALPHA = 0.90;
	EMISSION = sparkle_color.rgb * (0.28 + sparkle) + foam_color.rgb * total_foam * 0.22;
}
