shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
varying float strength;
void vertex(){
	vec3 root=MODEL_MATRIX[3].xyz;
	root.y=mod(root.y-TIME*(6.+4.*INSTANCE_CUSTOM.x),7.);
	root.x+=root.y*.11;
	vec3 v=(VIEW_MATRIX*vec4(root,1.)).xyz;
	v.xy+=vec2(VERTEX.x+.082*VERTEX.y,VERTEX.y);
	POSITION=PROJECTION_MATRIX*vec4(v,1.);
	strength=(.18+.31*INSTANCE_CUSTOM.y)*smoothstep(1.,3.,-v.z);
}
void fragment(){
	ALBEDO=vec3(.49,.81,1.)*strength*(1.-abs(UV.y*2.-1.));
	ALPHA=1.;
}
