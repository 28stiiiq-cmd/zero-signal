shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){
	ALBEDO=vec3(.006,.009,.023);
	ALPHA=.77*(1.-smoothstep(.06,.5,length(UV-.5)));
}
