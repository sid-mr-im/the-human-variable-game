shader_type spatial;
uniform sampler2D base_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D packed_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform float period = 2.0;
uniform float strength = 0.6;
uniform float gloss = 0.0;
uniform float metal = 0.0;
uniform bool steel = false;
uniform bool paving = false;
varying vec3 world;
varying vec3 surface_normal;

void vertex(){
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	surface_normal = normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	// Box projection in metres. Reconstruct OpenGL tangent normals in world space.
	vec3 n = normalize(surface_normal);
	vec3 t = abs(n.y)>0.64 ? vec3(1,0,0) : normalize(cross(vec3(0,1,0),n));
	vec3 b = normalize(cross(n,t));
	vec2 st = vec2(dot(world,t),-dot(world,b))/period;
	vec3 albedo = texture(base_map,st).rgb*tint;
	vec3 packed_data = texture(packed_map,st).rgb;
	vec2 bump = texture(normal_map,st).xy*2.0-1.0;
	float dirt = 1.0;
	if(paving){
		vec2 tile = floor(st*3.0);
		float mottling = sin(dot(tile,vec2(105.74,37.123)));
		float edges = smoothstep(0.0,0.6,min(10.0-abs(world.x),7.5-abs(world.z)));
		dirt = (0.81+0.19*edges)*(1.0+0.055*mottling);
	}
	if(steel){
		float scratch = sin(st.y*1638.0+sin(st.y*748.0))*(1.0-smoothstep(0.0004,0.002,fwidth(st.y)));
		albedo *= 1.0+0.08*scratch;
	}
	ALBEDO = albedo*dirt;
	NORMAL = normalize(mat3(VIEW_MATRIX)*(n+strength*(t*bump.x+b*bump.y)));
	ROUGHNESS = clamp((steel ? packed_data.r : packed_data.g)*0.66+0.22-gloss,0.28,0.96);
	METALLIC = metal;
	AO = steel ? 1.0 : packed_data.r;
}
