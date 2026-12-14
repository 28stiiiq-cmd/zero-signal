shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
uniform sampler2D flow : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color;
uniform float phase;
void fragment() {
	float t = TIME + phase;
	vec2 at = UV;
	at.x += .13*sin(3.*at.y+t*.87)*(1.-at.y);
	float air = textureLod(flow,at*vec2(.34,.48)+vec2(.037,.135)*t,2.4).r;
	float curl = textureLod(flow,at*vec2(.26,.17)+vec2(-.024,.1)*t,2.7).r;
	float fall = 1.-smoothstep(.0,.48,abs(at.x-.5));
	float rise = smoothstep(.01,.87,at.y)*(1.-smoothstep(.87,1.,at.y));
	ALBEDO = tint*fall*rise*smoothstep(.43,.88,air*curl+.32)*.49;
	ALPHA = 1.;
}
