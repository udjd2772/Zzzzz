shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec3 road_tint : source_color = vec3(0.105, 0.12, 0.135);

void fragment() {
	vec2 grain_uv = floor(UV * vec2(420.0, 42.0));
	float grain = fract(sin(dot(grain_uv, vec2(127.1, 311.7))) * 43758.5453);
	vec3 asphalt = road_tint * (0.88 + grain * 0.18);

	float center_line = 1.0 - smoothstep(0.006, 0.014, abs(UV.y - 0.5));
	float dash_pattern = step(0.56, fract(UV.x * 52.0));
	center_line *= dash_pattern;
	float edge_left = 1.0 - smoothstep(0.004, 0.010, abs(UV.y - 0.055));
	float edge_right = 1.0 - smoothstep(0.004, 0.010, abs(UV.y - 0.945));
	float edge_lines = max(edge_left, edge_right);

	vec3 lane_color = vec3(0.78, 0.76, 0.63);
	asphalt = mix(asphalt, lane_color, max(center_line, edge_lines) * 0.88);
	ALBEDO = mix(asphalt, asphalt * vec3(0.48, 0.57, 0.70), wetness * 0.30);
	ROUGHNESS = mix(0.94, 0.20, wetness);
	METALLIC = 0.02 + wetness * 0.06;
	SPECULAR = 0.30 + wetness * 0.52;
}
