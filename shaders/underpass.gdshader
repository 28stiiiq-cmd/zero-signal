shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
uniform sampler2D drift : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color;
uniform float sign_x;
void fragment(){
	// Light leaking between the overhead grates into suspended rain.
	float u=UV.x+.43*sign_x*(UV.y-.5);
	float fog=textureLod(drift,vec2(u*.38+TIME*.021,UV.y*.23-TIME*.042),3.).r;
	float rays=smoothstep(.15,.23,fract(u*8.))*(1.-smoothstep(.59,.87,fract(u*8.)));
	float cone=max(0.,1.-abs(u-.5)*3.42);
	float fall=smoothstep(.0,.13,UV.y)*(1.-smoothstep(.23,1.,UV.y));
	float fade=smoothstep(.22,2.1,abs(VERTEX.z));
	ALBEDO=tint*cone*fall*(.09+.37*rays)*(.23+fog)*fade;
	ALPHA=1.;
}
