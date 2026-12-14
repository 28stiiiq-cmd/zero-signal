shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec3 tint;
void fragment(){
	float rim=pow(1.-abs(dot(VIEW,NORMAL)),2.);
	ALBEDO=tint*.77+vec3(.32,.35,.47)*rim;
	ALPHA=.28+.38*rim;
}
