shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D city : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D advert : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D glass : repeat_enable, filter_linear_mipmap;

float seed(vec2 p){
	vec3 a=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}

void fragment() {
	vec2 uv = UV;
	float t = TIME;
	vec2 aspect = vec2(2.28,1.);
	vec2 grid = uv*aspect*vec2(37.,7.);
	float stream = seed(vec2(floor(grid.x),1.));
	grid.y -= t*(.12+stream*stream*.93)+stream*13.;
	vec2 tile = floor(grid);
	vec2 bead = (fract(grid)-.5)*vec2(1.,5.28);
	bead.x += (seed(tile)-.5)*.57;
	float drop = (1.-smoothstep(.04,.134,length(bead)))*step(.28,seed(tile+9.));
	float trail = (1.-smoothstep(.003,.051,abs(bead.x)))*smoothstep(-2.2,-.12,bead.y)*step(bead.y,0.);
	vec2 noise = texture(glass,uv*vec2(1.7,.32)+vec2(0.,-t*.014)).rr;
	vec2 at = uv + bead*.064*drop+vec2(.0013,.0001)*trail+.0015*(noise-.5);
	vec3 rgb = texture(city,at).rgb;
	rgb = max(vec3(0.),rgb-vec3(.016,.047,.03))*vec3(.84,.92,1.31);
	vec2 local = (at-vec2(.317,.473))*vec2(14.8,3.43);
	vec2 light = abs(local);
	float mask = 1.-smoothstep(.47,.51,max(light.x,light.y));
	vec3 poster = texture(advert,local+.5).rgb;
	rgb = mix(rgb,poster*vec3(1.,.87,1.)+.04,mask*.86);
	rgb += vec3(.22,.003,.085)*exp(-dot(local,local)*2.1)*(.84+.16*sin(t*1.64));
	rgb += vec3(.23,.015,.27)*exp(-length((at-vec2(.76,.44))*vec2(6.,4.)));
	// Two high lanes. The white points and their red tails drift at different speeds.
	for (int i=0;i<2;i++){
		float lane = float(i);
		vec2 car = vec2(fract(uv.x*2.7-t*(.11+.045*lane)+lane*.4)-.5,uv.y-.335-.18*lane+.10*uv.x);
		float streak = exp(-abs(car.y)*460.-abs(car.x)*24.);
		rgb += streak*vec3(1.7,.19,.34)+vec3(1.3,1.55,1.6)*exp(-length((car-vec2(.021,0.))*vec2(100.,300.)));
	}
	rgb += vec3(.20,.33,.41)*drop*(.52-bead.y*4.)+.055*trail;
	rgb += vec3(.05,.06,.10)*smoothstep(.54,.94,noise.x);
	ALBEDO = rgb;
}
