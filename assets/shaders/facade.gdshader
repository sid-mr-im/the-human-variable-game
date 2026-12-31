shader_type spatial;
uniform sampler2D masonry : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 panel;
varying vec3 world;
varying vec3 outward;
varying flat vec4 building;
varying float is_roof;

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
	q += dot(q,q.yzx + 33.33);
	return fract((q.x + q.y)*q.z);
}
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	outward = normalize(mat3(MODEL_MATRIX)*NORMAL);
	vec3 size = vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	vec3 local = (VERTEX+0.5)*size;
	panel = vec2(abs(NORMAL.x)>0.5?local.z:local.x,local.y);
	building = INSTANCE_CUSTOM;
	is_roof = abs(NORMAL.y);
}
void fragment() {
	float family = building.x;
	float seed = building.y;
	float pitch = building.z;
	float width = building.w;
	bool corporate = family<0.5;
	bool legacy = family>0.5 && family<1.5;
	bool housing = family>1.5 && family<2.5;
	vec2 uv = panel/vec2(width,pitch);
	vec2 grid = floor(uv);
	vec2 f = fract(uv);
	vec2 edge = min(f,1.0-f);
	vec2 aa = clamp(fwidth(uv)*0.5,vec2(0.002),vec2(0.2));
	// Occupied suites share blinds and lighting across several bays.
	float group = hash(vec2(floor(grid.x/(housing?2.0:4.0))+seed,grid.y));
	float band = hash(vec2(seed,grid.y));
	float bay = hash(vec2(seed,grid.x));
	float height = smoothstep(-48.0,46.0,world.y);
	float pier = corporate?0.029:(legacy?0.105:(housing?0.16:0.055));
	float spandrel = corporate?0.058:(legacy?0.19:(housing?0.135:0.105));
	if (mod(grid.x,6.0)<1.0 && !corporate) pier += 0.07;
	bool service = mod(grid.y+floor(seed),12.0)<1.0;
	if (service) spandrel = 0.31;
	vec2 opening = smoothstep(vec2(pier,spandrel)-aa,vec2(pier,spandrel)+aa,edge);
	float window = opening.x*opening.y;
	vec3 stone = texture(masonry,panel*0.18).rgb;
	vec3 frame = corporate ? vec3(0.062,0.071,0.085) : stone*vec3(1.42,1.58,1.77)*(0.82+0.37*bay);
	if (housing) frame *= 1.54;
	float recess = smoothstep(spandrel,spandrel+0.09,edge.y)*smoothstep(pier,pier+0.065,edge.x);
	float inner = 1.0-smoothstep(0.008,0.018+aa.x,abs(f.x-0.5));
	float slat = 0.71+0.21*cos(uv.y*63.0)*(1.0-smoothstep(0.01,0.055,aa.y));
	vec3 viewdir = normalize(CAMERA_POSITION_WORLD-world);
	vec3 reflected = reflect(-viewdir,outward);
	float sun = max(0.0,dot(normalize(vec3(-0.484,0.19,-1.0)),reflected));
	float edge_glint = exp(-abs(viewdir.x-0.42+0.055*(bay-0.5))*20.0);
	vec3 glass = mix(vec3(0.024,0.040,0.048),vec3(0.125,0.185,0.239),height);
	glass *= (0.28+0.48*group+0.16*band+0.25*bay);
	glass += vec3(0.038,0.034,0.028)*step(f.y,0.04+group*0.64)*slat;
	glass *= (0.49+0.51*recess)*(1.0-0.49*inner);
	vec3 light = vec3(0.98,0.56,0.235)*step(0.868,group)*step(0.26,band)*(0.76+0.61*bay)*slat;
	light += vec3(1.0,0.55,0.19)*height*(0.68*edge_glint+1.75*pow(sun,124.0));
	// Recessed blinds, projecting floor edges and oblique occlusion from
	// neighbouring blocks vary with view direction, not with a screen overlay.
	float louvre = smoothstep(0.05,0.14,abs(f.y-0.64));
	float silhouette = hash(vec2(floor((reflected.x+reflected.z)*17.0),floor(seed)));
	float shade = smoothstep(silhouette*0.27-0.18,silhouette*0.27-0.11,reflected.y);
	glass *= 0.53+shade*0.54;
	glass += vec3(0.044,0.067,0.09)*shade*height;
	float mullion = 1.0-smoothstep(0.016,0.035+aa.x,abs(f.x-0.72));
	
	light *= (1.0-0.68*mullion)*(0.27+0.73*recess)*(0.29+0.71*louvre);
	light *= 0.55+0.43*step(0.56,band);
	light += vec3(0.58,0.38,0.22)*edge_glint*height*shade;
	frame *= 0.66+0.34*smoothstep(0.0,0.18,f.y);
	if (service) {
		glass *= slat*0.48;
		light *= 0.1;
	}
	if (is_roof>0.5) {
		frame = vec3(0.092,0.085,0.078);
		window = 0.0;
	}
	ALBEDO = mix(frame,glass,window);
	ROUGHNESS = mix(0.72,0.35+0.10*band,window);
	METALLIC = mix(corporate?0.64:0.045,0.38+0.32*shade,window);
	EMISSION = window*(light+glass*0.41)*(0.69+0.31*height);
	AO = (0.54+0.46*height)*(0.79+0.21*recess);
}
