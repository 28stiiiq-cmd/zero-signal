shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
varying vec3 tint;
void vertex() {
	// INSTANCE_CUSTOM stores one persistent phase, size and speed per speck.
	float phase = INSTANCE_CUSTOM.x * 6.28318;
	float t = TIME*INSTANCE_CUSTOM.y+phase;
	vec3 at = MODEL_MATRIX[3].xyz;
	at += vec3(.24*sin(t),.27*cos(t*.85+phase),.13*sin(t*.4));
	tint = mix(vec3(1.,.21,.33),vec3(.2,.72,1.),smoothstep(-2.,2.,at.x));
	tint *= (.43+.37*sin(t*2.7))*smoothstep(.85,2.,distance(CAMERA_POSITION_WORLD,at));
	vec3 v = (VIEW_MATRIX*vec4(at,1.)).xyz;
	v.xy += VERTEX.xy*INSTANCE_CUSTOM.z;
	POSITION = PROJECTION_MATRIX*vec4(v,1.);
}
void fragment() {
	float a = 1.-smoothstep(.05,.5,length(UV-.5));
	ALBEDO = tint*a;
	ALPHA = 1.;
}
