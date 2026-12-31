shader_type sky;
uniform sampler2D panorama : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 light_dir;
uniform float night = 0.0;
void sky() {
	vec3 d = normalize(light_dir);
	float azimuth = atan(EYEDIR.x,-EYEDIR.z)-atan(d.x,-d.z);
	float altitude = asin(clamp(EYEDIR.y,-1.0,1.0));
	// The bright patch is at (1255,485) in the 2048 x 1024 sky. Keep its centre
	// on the key light, compress only the empty strip below it near the horizon.
	float elevation = asin(d.y);
	float h = mix(0.002,0.083,smoothstep(-0.10,elevation,altitude))+max(0.0,altitude-elevation);
	vec2 uv = vec2(0.6128+azimuth/TAU,0.5-h/PI);
	vec3 photo = textureLod(panorama,uv,0.0).rgb;
	float energy = dot(photo,vec3(0.25,0.60,0.15));
	vec3 sky = mix(vec3(energy),photo,0.52)*vec3(1.12,0.92,0.83);
	float dist = length(EYEDIR-d);
	sky = 0.85*sky/(1.0+0.34*energy);
	sky += vec3(3.4,1.4,0.35)*exp(-dist*8.2);
	sky += vec3(12.0,9.5,6.4)*(1.0-smoothstep(0.016,0.018,dist));
	vec3 daylight = mix(vec3(0.19,0.18,0.17),sky,smoothstep(-0.32,-0.01,altitude));
	vec3 midnight = vec3(0.018,0.035,0.078) + 0.08*photo*vec3(0.21,0.38,0.6);
	COLOR = mix(daylight,midnight,night);
}
