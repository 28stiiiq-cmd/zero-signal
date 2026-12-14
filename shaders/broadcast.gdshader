shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform bool echo;
uniform float phase;
void fragment(){
	vec2 uv=UV;
	float now=TIME+phase;
	float scan=fract(.24*now);
	float seam=abs(uv.y-scan);
	float interference=step(.992,sin(now*1.63))*step(seam,.024);
	uv.x+=.027*interference;
	vec2 at=clamp(uv,vec2(.006),vec2(.994));
	at.x=at.x*.5+(echo?.5:0.);
	vec3 rgb=texture(atlas,at).rgb;
	vec3 tint=echo?vec3(.11,1.,.82):vec3(1.,.19,.035);
	float frame=min(min(UV.x,1.-UV.x),2.*min(UV.y,1.-UV.y));
	float rows=1.-smoothstep(.001,.0035,fwidth(UV.y));
	rgb*=.93-.16*rows*cos(2010.6*UV.y);
	rgb+=tint*(.08+exp(-57.*seam)*.35+interference*.3);
	rgb=mix(vec3(.021,.031,.072),rgb,smoothstep(.018,.023,frame));
	rgb+=tint*(1.-smoothstep(.003,.008,abs(frame-.007)));
	ALBEDO=rgb;
}
