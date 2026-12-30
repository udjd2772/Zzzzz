shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.55, 0.60, 0.64, 1.0);
uniform vec3 window_color : source_color = vec3(0.55, 0.78, 0.96);
uniform float night_factor : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 grid = UV * vec2(9.0, 15.0);
	vec2 cell = fract(grid);
	float pane = step(0.12, cell.x) * step(cell.x, 0.88);
	pane *= step(0.10, cell.y) * step(cell.y, 0.90);
	float seed = fract(sin(dot(floor(grid), vec2(12.9898, 78.233))) * 43758.5453);
	float lit = step(0.57, seed) * night_factor;
	ALBEDO = mix(base_color.rgb, window_color * 0.40, pane * 0.72);
	EMISSION = window_color * pane * lit * 0.75;
	ROUGHNESS = 0.72;
}
