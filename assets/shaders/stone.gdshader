shader_type spatial;
varying vec3 world;
void vertex(){
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec2 p = world.xz / vec2(1.25,1.25);
	vec2 edge = min(fract(p), 1.0-fract(p));
	float d = min(edge.x,edge.y);
	float seam = smoothstep(0.002,0.006+min(0.008,fwidth(d)),d);
	float grain = fract(sin(dot(floor(p),vec2(18.7,22.1)))*154.32);
	ALBEDO = vec3(0.39,0.36,0.31)*(0.92+grain*0.1)*(0.45+0.55*seam);
	ROUGHNESS = 0.48+grain*0.12;
}
