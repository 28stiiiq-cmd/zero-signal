shader_type spatial;
render_mode unshaded, cull_back;
uniform bool simple = false;
uniform bool landing = false;
uniform vec3 feet;
uniform sampler2D finish_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D left_light : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D right_light : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D skyline : source_color, repeat_disable, filter_linear_mipmap;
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

// Single-plane reflection of backlit signage. No second viewport on mobile.
vec3 mirror_panels(vec3 p, vec3 eye, float grain) {
	float k = (p.z+3.36)/max(.08,eye.z);
	vec2 at = vec2(p.x-k*eye.x,k*eye.y);
	at += vec2(.09,.47)*grain;
	vec2 panel = vec2((at.x-(at.x>0.?2.48:-2.32))/1.32,(at.y-1.66)/2.31);
	vec2 uv = panel*vec2(1.,-1.)+.5;
	float edge = 1.-smoothstep(.42,.56,max(abs(panel.x),abs(panel.y)));
	vec3 ad = at.x<0. ? textureLod(left_light,clamp((uv-.5)*vec2(.54,.95)+vec2(.25,.5),vec2(.004),vec2(.496,.996)),3.8).rgb : textureLod(right_light,uv,3.8).rgb;
	float frame = abs(abs(at.x)-1.21);
	vec3 arch = vec3(.01,.78,1.)*exp(-frame*15.)*(1.-smoothstep(2.4,3.,at.y));
	return edge*ad+arch;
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
	vec3 pink = vec3(1.,.122,.048);
	vec3 ice = vec3(.015,.87,.94);
	color *= landing ? vec3(.40,.50,.70) : vec3(.51,.6,.81);
	if (landing) {
		color += (.13+base)*pink*pool(vec3(-2.51,1.56,-2.36)-p,n)*3.1;
		color += (.15+base)*ice*pool(vec3(2.51,1.56,-2.36)-p,n)*2.8;
		color += (p.x<0.?pink:ice)*(.086+base)*pool(vec3(sign(p.x)*2.91,1.24,p.z)-p,n)*1.75;
	} else {
		color += (.13+base)*pink*pool(vec3(-3.64,1.92,.17)-p,n)*3.25;
		color += (.14+base)*ice*pool(vec3(3.77,1.89,-1.65)-p,n)*2.3;
		color += (.12+base)*pink*pool(vec3(-1.51,1.6,-2.98)-p,n)*1.84;
		color += vec3(.085,.01,.095)*max(0.,-n.z);
	}
	float bevel = pow(clamp(1.-abs(dot(n,view)),0.,1.),4.);
	color += vec3(.12,.21,.28)*bevel*(.73+.27*n.y);
	float corner = min(4.5-abs(p.x),3.49-abs(p.z));
	color *= .72+.28*smoothstep(.04,.44,corner);
	if (p.y < .078 && n.y > .48) {
		vec3 map = texture(finish_map,p.xz/vec2(2.4,1.2)).rgb;
		float grain = map.r-.48;
		float shine = clamp(.58+grain*.52-map.g*.31,.14,.95);
		float ao = 1.;
		color *= vec3(.54,.65,.76)+grain*.19;
		color += map.b*.095;
		color *= 1.-map.g*.71;
		if (landing) {
			if (!simple) color += mirror_panels(p,view,grain)*shine*.88;
			float rail = abs(abs(p.x)-1.47);
			color += ice*.49*exp(-rail*9.);
			float stripe = abs(abs(p.x)-2.87+grain*.22);
			color += (p.x<0.?pink:ice)*shine*.62*exp(-stripe*2.35);
			if(p.y>.011 && abs(p.x)<.8){
				float tick = .5+.5*cos(p.z*2.31+TIME*4.);
				color = mix(vec3(.03,.16,.28),vec3(.28,.99,1.),tick*tick*tick);
			}
		}
		if(!landing){
			ao *= .33+.67*contact(p.xz-vec2(-2.87,-1.85),vec2(.98,1.29));
			ao *= .42+.58*contact(p.xz-vec2(2.6,-2.75),vec2(1.14,.39));
			ao *= .4+.6*smoothstep(.37,.79,length(p.xz-vec2(-3.73,.38)));
			vec2 uv = vec2(p.x-.33*p.z,p.z);
			color += (.7+.3*sin(uv.y*5.2))*vec3(.04,.079,.12)*(1.-smoothstep(1.35,2.4,abs(uv.x+.39)));
			color += .15*honey*exp(-abs(p.x+3.6)*2.2);
			color += .16*teal*exp(-abs(p.x-2.67)*2.6);
			float k = (p.z+3.418)/max(.08,view.z);
			vec2 glass = vec2(p.x-k*view.x+.61,k*view.y-1.975);
			glass.y += grain*.63;
			vec2 uv2 = glass/vec2(5.85,-2.56);
			float shape = 1.-smoothstep(.43,.58,max(abs(uv2.x),abs(uv2.y)));
			if (!simple) color += shine*shape*textureLod(skyline,uv2+.5,3.4).rgb*vec3(.29,.48,.72);
			float box = abs(p.x+2.87);
			color += pink*exp(-abs(p.z+.5)*3.)*.52*(1.-smoothstep(.85,1.26,box));
			color += pink*shine*exp(-abs(p.x+3.84+grain*.53)*1.14)*.69;
			color += ice*shine*.44*exp(-abs(p.x-3.49+grain*.41)*1.11);
			vec2 dial = p.xz-vec2(0.,.62);
			float radius=length(dial);
			if (radius<1.53 && p.y>.022){
				float turn = atan(dial.y,dial.x+.00001);
				float arc = smoothstep(.08,.15,fract(turn*1.59+TIME*.031));
				float rim = 1.-smoothstep(.005,.017,abs(radius-1.365));
				color += vec3(.12,.85,1.)*arc*rim;
				color += vec3(.13,.74,1.)*exp(-abs(radius-1.37)*18.)*.55;
				float ticks = step(.67,fract(turn*18.46))*step(1.11,radius)*step(radius,1.18);
				color += (turn>1.3?pink:ice)*ticks*.7;
			}
		}
		vec2 foot = p.xz-feet.xz;
		float dist = length(foot*vec2(1.,1.62));
		ao *= .29+.71*smoothstep(.09,.504,dist);
		ao *= .63+.37*smoothstep(.01,.5,length((foot-vec2(.16,.29))*vec2(1.,.56)));
		color *= ao;
	} else {
		color *= .66+.34*smoothstep(.0,.5,p.y);
		if (!simple && (abs(p.x)>4.12 || abs(p.z)>3.10)) {
			vec2 uv = vec2(abs(n.z)>.65?p.x:p.z,p.y);
			vec3 sheet = texture(finish_map,uv/vec2(1.68,2.38)).rgb;
			color = color*(.83+.31*sheet.r-.48*sheet.g)+sheet.b*.066;
			color += (p.x<0.?pink:ice)*.29*exp(-abs(p.y-.289)*7.);
		}
	}
	if (base.r>.97 && base.g<.19) color = base;
	if ((base.r>.974 && base.g>.63) || (base.g>.974 && base.b>.89)) color = base;
	if(landing && abs(p.x)>2.98 && base.r>.95 && base.b<.34)
		color = p.x<0. ? vec3(1.,.18,.44) : vec3(.19,.94,1.);
	// Shafts through the blind slats, interrupted beneath the sill.
	if(!landing && base.r<.95 && base.g<.95){
		float beam=p.x-.54*p.z+.48*p.y;
		float occlusion=1.-smoothstep(2.12,2.2,abs(beam-.22));
		float stripe=fract(beam*.97);
		float slat=smoothstep(.08,.104,stripe)*(1.-smoothstep(.69,.718,stripe));
		color*=vec3(.87,.86,.92);
		color+=(base+.09)*vec3(.04,.44,.47)*slat*occlusion*max(0.,n.y-.49*n.z);
	}
	if (!OUTPUT_IS_SRGB) color = pow(color,vec3(2.2));
	ALBEDO = color;
}
