shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	ALBEDO = vec3(0.005, 0.009, 0.014);
	ALPHA = 0.58 * pow(max(0.0, 1.0-dot(p,p)), 2.5);
}
