shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D face : source_color, filter_linear_mipmap, repeat_disable;
uniform bool receiver = false;
uniform float phase = 0.0;

void fragment() {
	vec2 uv = UV;
	float t = TIME + phase;
	float sweep = fract(t*.22);
	float trace = exp(-48.*abs(uv.y-sweep));
	float sync = smoothstep(.994,1.,sin(t*1.6))*step(abs(uv.y-.64),.034);
	uv.x += .018*sync;
	if (receiver) {
		float response = .73+.17*sin(5.*t+uv.x*33.)+.10*cos(8.*t+uv.x*12.);
		uv.y = clamp((uv.y-.52)/response+.52,.16,.835);
	}
	vec3 rgb = texture(face,uv).rgb;
	if (receiver && (UV.y<.17 || UV.y>.83)) rgb = texture(face,UV).rgb;
	float rows = (1.-smoothstep(.002,.006,fwidth(uv.y)))*.12;
	rgb *= 1.-rows*(.5+.5*cos(uv.y*860.));
	rgb += trace*(.06+rgb*.3)+sync*.08;
	if (receiver) rgb += vec3(.08,.51,.55)*exp(-135.*abs(uv.x-fract(t*.61)));
	ALBEDO = rgb;
}
