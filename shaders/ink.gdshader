shader_type spatial;
render_mode unshaded, cull_back;
uniform float signal_strength = 0.;
varying vec3 world_normal;
void vertex() {
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec3 n=normalize(world_normal);
	float light=dot(n,normalize(vec3(.65,.78,-.42)));
	float edge=1.-max(0.,dot(normalize(NORMAL),VIEW));
	vec3 base=COLOR.rgb;
	bool skin=distance(base,vec3(1.,.75,.56))<.035;
	// Flat shadow shapes, with a warmer terminator on skin and an inked core.
	vec3 shade=mix(vec3(.27,.29,.49),vec3(.86,.91,1.),smoothstep(-.075,-.047,light));
	shade+=vec3(.27,.19,.09)*smoothstep(.56,.59,light);
	vec3 rgb=base*shade;
	if(skin){
		rgb=mix(vec3(.59,.218,.235),vec3(1.,.758,.52),smoothstep(.032,.056,light));
		rgb+=vec3(.08,.11,.17)*smoothstep(.635,.66,light);
	} else if(base.r>.88 && base.g>.86 && base.b>.74){
		rgb=base*mix(vec3(.52,.63,.76),vec3(1.1),smoothstep(-.16,-.12,light));
	}
	float gloss=smoothstep(.38,.404,n.y)*(1.-smoothstep(.54,.56,n.y));
	rgb+=vec3(.052,.15,.23)*gloss*step(base.r,.32);
	float rim=smoothstep(.425,.459,edge);
	vec3 lit=mix(vec3(1.,.16,.045),vec3(.11,1.,.98),step(0.,n.x));
	rgb+=lit*rim*(.34+.61*abs(n.x));
	rgb+=vec3(.25,.026,.097)*smoothstep(.62,.67,-n.x);
	rgb+=vec3(.16,.62,.65)*signal_strength*step(.4,base.g-base.r);
	if (!OUTPUT_IS_SRGB) { rgb = pow(rgb,vec3(2.2)); }
	ALBEDO = rgb;
}
