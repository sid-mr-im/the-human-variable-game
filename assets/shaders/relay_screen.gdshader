shader_type spatial;
render_mode unshaded;
void fragment() {
	vec2 p = UV - 0.5;
	float x = p.x*135.0;
	float env = exp(-abs(p.x+0.05)*8.0)+0.55*exp(-abs(p.x-0.24)*23.0);
	float h = 0.007+env*(0.06+0.23*pow(abs(sin(floor(x)*5.0+TIME*2.3)),5.0));
	float pulse = step(abs(p.y),h)*step(0.24,fract(x))*step(abs(p.x),0.44);
	float grid = 0.01*step(0.95,fract(p.x*18.0))+0.01*step(0.94,fract(p.y*9.0));
	float axis = step(abs(p.y),0.006)*step(abs(p.x),0.44);
	ALBEDO = vec3(0.008,0.02,0.021)+vec3(grid)+vec3(0.27,0.91,0.68)*(pulse+axis*0.55);
}
