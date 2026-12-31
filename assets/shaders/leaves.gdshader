shader_type spatial;
render_mode cull_disabled;
uniform sampler2D base_map : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D bump : hint_normal;
uniform sampler2D packed_map;
uniform sampler2D cutout;
uniform bool shrub = false;
void vertex(){
	vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	float phase = TIME*1.23+dot(p.xz,vec2(1.37,0.64));
	float gust = sin(phase)+0.43*sin(phase*2.1+p.y*4.5);
	VERTEX.x += gust*0.006*max(0.0,VERTEX.y);
	VERTEX.z += sin(phase*1.3)*0.007;
}
void fragment(){
	if (texture(cutout,UV).r < 0.29) discard;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	vec3 leaf = texture(base_map,UV).rgb;
	ALBEDO = leaf*vec3(0.64,0.76,0.63);
	BACKLIGHT = leaf*vec3(0.88,0.76,0.39);
	NORMAL_MAP = texture(bump,UV).rgb;
	NORMAL_MAP_DEPTH = 0.44;
	ROUGHNESS = clamp(texture(packed_map,UV).g,0.48,0.89);
	AO = texture(packed_map,UV).r;
}
