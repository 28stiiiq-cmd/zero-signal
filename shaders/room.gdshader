shader_type spatial;
render_mode unshaded, cull_back;
uniform bool landing = false;
uniform vec3 feet;
varying vec3 pos;
varying vec3 wn;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	wn = MODEL_NORMAL_MATRIX * NORMAL;
}

float pool(vec3 relative, vec3 n) {
	float power = dot(relative, relative);
	float incidence = max(0., dot(n, relative)*inversesqrt(power+.01));
	return (.17+incidence)/(1.+power);
}

float contact(vec2 p, vec2 extent) {
	vec2 d = max(abs(p)-extent,vec2(0.));
	return smoothstep(0.,.48,length(d));
}

void fragment() {
	vec3 base = COLOR.rgb;
	vec3 n = normalize(wn);
	vec3 p = pos;
	vec3 view = normalize(CAMERA_POSITION_WORLD-p);
	vec3 color = base*(vec3(.39,.48,.64)+.19*n.y);
	vec3 teal = vec3(.08,.84,1.);
	vec3 honey = vec3(1.,.44,.095);
	vec3 cyan_light = landing ? vec3(0.,2.2,-2.61) : vec3(2.6,1.66,-2.03);
	vec3 bulb = landing ? vec3(0.,2.,2.65) : vec3(-3.64,1.93,-2.7);
	color += (base+.078)*teal*pool(cyan_light-p,n)*2.1;
	color += (base+.083)*honey*pool(bulb-p,n)*3.65;
	if (!landing) {
		color += (base+.087)*honey*pool(vec3(3.88,1.76,1.46)-p,n)*1.95;
		vec3 sky = vec3(clamp(p.x,-2.75,1.65),2.32,-3.16);
		color += (base+.18)*vec3(.37,.74,1.)*pool(sky-p,n)*2.3;
		color += (base+.1)*vec3(.89,.46,.17)*pool(vec3(2.3,1.75,2.7)-p,n)*2.;
	} else {
		color += (base+.065)*vec3(1.,.46,.19)*pool(vec3(sign(p.x)*2.92,1.7,p.z)-p,n)*2.6;
		color += base*vec3(.13,.21,.39)*max(0.,n.y);
	}
	float bevel = pow(1.-abs(dot(n,view)),4.);
	color += vec3(.12,.21,.28)*bevel*(.73+.27*n.y);
	float corner = min(4.5-abs(p.x),3.49-abs(p.z));
	color *= .72+.28*smoothstep(.04,.44,corner);
	if (p.y < .078 && n.y > .48) {
		float ao = 1.;
		if(!landing){
			ao *= .33+.67*contact(p.xz-vec2(-2.87,-1.85),vec2(.98,1.29));
			ao *= .42+.58*contact(p.xz-vec2(2.6,-2.75),vec2(1.14,.39));
			ao *= .4+.6*smoothstep(.37,.79,length(p.xz-vec2(-3.73,.38)));
			vec2 uv = vec2(p.x-.33*p.z,p.z);
			color += (.7+.3*sin(uv.y*5.2))*vec3(.04,.079,.12)*(1.-smoothstep(1.35,2.4,abs(uv.x+.39)));
			color += .15*honey*exp(-abs(p.x+3.6)*2.2);
			color += .11*teal*exp(-abs(p.x-2.67)*2.6);
		}
		vec2 foot = p.xz-feet.xz;
		float dist = length(foot*vec2(1.,1.62));
		ao *= .29+.71*smoothstep(.09,.504,dist);
		ao *= .63+.37*smoothstep(.01,.5,length((foot-vec2(.16,.29))*vec2(1.,.56)));
		color *= ao;
	} else {
		color *= .66+.34*smoothstep(.0,.5,p.y);
	}
	if ((base.r>.974 && base.g>.63) || (base.g>.974 && base.b>.89)) color = base;
	if (!OUTPUT_IS_SRGB) color = pow(color,vec3(2.2));
	ALBEDO = color;
}
