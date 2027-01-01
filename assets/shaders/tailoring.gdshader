shader_type spatial;
uniform sampler2D cloth : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D detail : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm : filter_linear_mipmap_anisotropic;
uniform sampler2D fabric : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D weave : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fabric_arm : filter_linear_mipmap_anisotropic, repeat_enable;
void fragment() {
	vec3 a = texture(cloth,UV).rgb;
	vec3 mask = texture(orm,UV).rgb;
	float wool = smoothstep(0.0004,0.009,a.b-a.r);
	float gray = dot(a,vec3(0.25,0.6,0.15));
	a = mix(a,gray*vec3(0.66,0.70,0.76),wool);
	a = mix(a,vec3(0.019,0.022,0.028),COLOR.b*smoothstep(0.05,0.11,gray));
	a *= mix(1.0,0.57,COLOR.g);
	// The original mesh only suggests the eyelids. Add a resting gaze in the
	// second UV set, which stores metre coordinates on the front of the head.
	vec2 eye = vec2(abs(UV2.x-0.5)-0.034,UV2.y-0.170);
	vec2 uv = eye/vec2(0.014,0.0043);
	float shape = abs(uv.y-uv.x*0.09)+uv.x*uv.x;
	float eye_mask = 1.0-smoothstep(0.74,1.06,shape);
	float iris = 1.0-smoothstep(0.0044,0.0056,length(eye));
	vec3 gaze = mix(vec3(0.36,0.285,0.22),vec3(0.051,0.039,0.026),iris);
	gaze *= mix(0.38,1.0,smoothstep(0.0015,0.0035,length(eye)));
	gaze += 0.38*(1.0-smoothstep(0.0004,0.001,length(eye-vec2(0.0014,0.0016))));
	a *= 0.34+0.66*smoothstep(0.77,1.56,shape);
	a *= mix(vec3(1.0),vec3(0.96,0.88,0.78),COLOR.g);
	a = mix(a,gaze,eye_mask);
	a *= 0.35+0.65*smoothstep(0.0034,0.007,length(vec2(eye.x*0.25,eye.y-0.014+eye.x*eye.x*7.0)));
	float back = step(UV2.y,-1.5);
	float chest = mix(UV2.y+1.5,-UV2.y-0.5,back);
	float jacket = smoothstep(0.75,0.88,chest)*(1.0-smoothstep(1.48,1.53,chest));
	jacket *= (1.0-smoothstep(0.09,0.18,gray))*(1.0-COLOR.g);
	vec2 cloth_uv = vec2(UV2.x,chest)/0.273;
	vec3 thread = texture(fabric,cloth_uv).rgb;
	vec3 pattern = texture(fabric_arm,cloth_uv).rgb;
	vec3 coat = a*(0.74+2.12*thread)+thread*vec3(0.082,0.084,0.09);
	float seam = abs(abs(UV2.x-0.5)-0.098+0.027*sin(7.0*chest));
	coat *= 1.0-back*0.37*(1.0-smoothstep(0.001,0.003,seam));
	a = mix(a,coat,jacket);
	ALBEDO = mix(a,a*vec3(0.09,0.11,0.13),COLOR.r);
	AO = mix(1.0,pattern.r,jacket);
	ROUGHNESS = clamp(mask.g + wool*0.19,0.69,0.93);
	METALLIC = min(0.12,mask.b);
	ROUGHNESS = mix(ROUGHNESS,0.46+pattern.g*0.41,jacket);
	NORMAL_MAP = texture(detail,UV).rgb;
	NORMAL_MAP.xy += (texture(weave,cloth_uv).xy-0.5)*jacket*0.59;
	NORMAL_MAP_DEPTH = 0.68;
}
