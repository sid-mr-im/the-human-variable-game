shader_type spatial;
render_mode unshaded;
varying vec3 world;
void vertex(){
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	float n = fract(sin(dot(floor(world.xz*vec2(0.6,4.0)+vec2(TIME*0.3,0.0)),vec2(4.3,7.2)))*4321.23);
	float line = abs(normalize(world.xz).x + 0.455);
	vec3 c = mix(vec3(0.064,0.148,0.18),vec3(0.34,0.38,0.39),n*0.5);
	ALBEDO = c + vec3(1.5,0.74,0.26)*exp(-line*10.0)*n;
}
