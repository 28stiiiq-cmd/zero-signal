shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 hue : source_color;
uniform float power = 1.;
uniform float spread = 1.;
uniform float phase = 0.;
void fragment() {
	vec2 q = abs(UV*2.-1.);
	float fall = max(0.,1.-length(vec2(q.x,max(0.,q.y-1.+spread)/spread)));
	float strength = fall*fall*(.94+.06*sin(TIME*1.7+phase));
	ALBEDO = hue*strength*power;
	ALPHA = 1.;
}
