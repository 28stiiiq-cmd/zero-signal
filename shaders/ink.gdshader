shader_type spatial;
render_mode unshaded, cull_back;
uniform float signal_strength = 0.;
varying vec3 world_normal;
void vertex() {
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec3 n = normalize(world_normal);
	float light = dot(n, normalize(vec3(0.52,0.76,-0.45)));
	float edge = 1.0-max(0.,dot(normalize(NORMAL),VIEW));
	vec3 shade = mix(vec3(.63,.62,.75),vec3(.85,.90,.98),smoothstep(-.21,-.18,light));
	shade += vec3(.19,.13,.06)*smoothstep(.59,.62,light);
	vec3 rgb = COLOR.rgb * shade;
	rgb += vec3(.18,.48,.56)*smoothstep(.45,.5,edge)*max(0.,-n.x);
	rgb += vec3(.82,.43,.13)*smoothstep(.61,.65,edge)*max(0.,n.x);
	rgb += vec3(.16,.62,.65)*signal_strength*step(.4,COLOR.g-COLOR.r);
	if (!OUTPUT_IS_SRGB) { rgb = pow(rgb,vec3(2.2)); }
	ALBEDO = rgb;
}
