shader_type spatial;
render_mode unshaded, cull_back;
uniform bool tower = false;
uniform vec3 coat = vec3(.14,.37,.45);
uniform vec2 yielding;
varying vec3 world;
varying vec3 norm;
void vertex(){
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	norm = MODEL_NORMAL_MATRIX*NORMAL;
}
float hash(vec2 p){
	vec3 a=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
void fragment(){
	vec3 p=world;
	vec3 n=normalize(norm);
	vec3 eye=CAMERA_POSITION_WORLD-p;
	float range=length(eye);
	float rim=1.-abs(dot(n,normalize(eye)));
	vec3 base=COLOR.rgb;
	vec3 blue=vec3(.03,1.,.84);
	vec3 pink=vec3(1.,.15,.048);
	vec3 gold=vec3(1.,.45,.09);
	vec3 neon=mix(pink,blue,smoothstep(-3.,3.,p.x));
	float cross=exp(-abs(p.z+3.)*.28);
	neon=mix(neon,vec3(.035,.38,1.),cross*.65);
	vec3 c;
	if(tower){
		vec2 uv=vec2(abs(n.z)>.65?p.x:p.z,p.y);
		vec2 cell=uv*vec2(.82,.58);
		float light=hash(floor(cell)+floor(p.xz*0.055));
		vec2 q=abs(fract(cell)-.5);
		c=base*vec3(.12,.21,.33);
		c+=vec3(.022,.038,.066)*step(.443,q.y);
		if(n.y<.3 && q.x<.355 && q.y<.28 && light>.61){
			vec3 tint=light>.947?vec3(1.,.43,.17):mix(vec3(.06,.17,.37),vec3(.26,.86,.81),hash(floor(cell*.23)));
			c+=tint*(.28+light*.64)*(.52+.48*step(.038,q.x));
		}
		c+=neon*exp(-abs(p.y-6.)*.56)*.15;
	}else{
		if(distance(base,vec3(.396,.286,.451))<.035) base=coat;
		float bounce=.26+.36*step(.22,n.y)+.24*abs(n.z);
		c=base*vec3(.59,.82,1.)*bounce+neon*.29*smoothstep(.64,.74,rim);
		float side=1./(1.+.66*abs(abs(p.x)-5.8)+.53*abs(p.y-2.95));
		c+=(base+.18)*neon*side*(.72+.52*cos(p.z*1.04));
		c+=(base+.26)*gold*exp(-.39*abs(p.z+18.)-.25*abs(p.y-3.));
		c+=vec3(.9,.25,.068)*(base+.11)*exp(-.51*abs(p.z-2.4)-.41*abs(p.x+5.4))*max(.0,1.3-p.y*.27);
		c*=.32+.68*smoothstep(.015,.6,p.y);
		if(base.r>.93 || base.g>.92 || base.b>.945) c=base;
		if(base.g>.94 && base.r<.25) c=vec3(.08,.98,.85);
		if(base.r>.95 && base.g<.21) c=vec3(1.,.13,.052);
		if(abs(p.y-3.66)<.17 && abs(abs(p.x)-3.44)<.59 && abs(abs(p.z+2.975)-3.025)<.245){
			float stop=p.x<0.?yielding.x:yielding.y;
			float lamp=abs(p.x)-3.44;
			if(length(vec2(abs(lamp)-.41,p.y-3.66))<.16 && abs(n.z)>.94)
				c=mix(vec3(.12,.06,.11),lamp>.0?vec3(1.,.14,.04):vec3(.07,1.,.78),lamp>.0?stop:1.-stop);
		}
	}
	float fog=1.-exp(-.021*max(0.,range-6.));
	vec3 haze=mix(vec3(.04,.22,.35),vec3(.18,.79,.78),smoothstep(6.,32.,p.y));
	haze+=vec3(.53,.074,.025)*exp(-abs(p.x+6.)*.137)*exp(-abs(p.y-4.)*.111);
	ALBEDO=mix(c,haze,fog);
}
