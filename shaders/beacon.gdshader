shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
void fragment() {
	vec2 p=UV-.5;
	float t=TIME;
	p.y+=.038*sin(t*2.);
	float frame=abs(abs(p.x)+abs(p.y)-.32);
	float pulse=.58+.42*cos(t*2.-p.y*6.);
	float bars=step(.49,fract(p.y*58.-t));
	float mark=exp(-frame*72.)+.28*exp(-frame*12.)+(.32+.28*bars)*step(abs(p.x)+abs(p.y),.24);
	float beam=(1.-smoothstep(.0,.32,abs(p.x)))*smoothstep(.12,.55,p.y);
	ALBEDO=vec3(1.,.51,.045)*(mark*(.76+.4*pulse)+beam*.4);
	ALPHA=1.;
}
