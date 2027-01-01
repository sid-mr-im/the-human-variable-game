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
	// Reuse the existing photographic cloud field and its brighter edges.
	float cloud = smoothstep(0.12,0.9,energy);
	vec3 midnight = vec3(0.014,0.028,0.068) + vec3(0.033,0.055,0.085)*cloud;
	// Directional positions stay stable across all cameras and the sky cubemap.
	vec3 moon_dir = normalize(vec3(-0.24,0.21,-1.0));
	float radius = distance(EYEDIR,moon_dir);
	float moon = 1.0-smoothstep(0.019,0.0205,radius);
	float shade = smoothstep(0.015,0.017,distance(EYEDIR,moon_dir+vec3(0.011,0.0,0.0)));
	midnight += vec3(0.11,0.16,0.24)*exp(-radius*19.0);
	midnight += vec3(0.12,0.16,0.2)*cloud*exp(-radius*3.0);
	midnight += vec3(1.4,1.55,1.7)*moon*shade*smoothstep(0.7,0.94,night);
	vec2 grid = vec2(atan(EYEDIR.x,-EYEDIR.z),altitude)*65.0;
	vec2 cell = floor(grid);
	vec2 seed = fract(sin(vec2(dot(cell,vec2(47.3,17.7)),dot(cell,vec2(21.8,91.4))))*43758.54);
	float point = length(fract(grid)-mix(vec2(0.2),vec2(0.8),seed));
	float star = (1.0-smoothstep(0.035,0.095,point))*step(0.91,seed.x);
	midnight += vec3(0.54,0.65,0.85)*star*smoothstep(0.04,0.2,altitude)*(1.0-moon)*(1.0-cloud*0.85);
	COLOR = mix(daylight,midnight,night);
	COLOR *= 1.0-0.75*smoothstep(0.22,0.7,night)*exp(-dist*10.0);
}
