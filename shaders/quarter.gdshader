shader_type spatial;
render_mode unshaded, cull_back;
uniform bool tower = false;
uniform vec3 coat = vec3(.14,.37,.45);
uniform bool glass = false;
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
	vec3 blue=vec3(.04,.77,1.);
	vec3 pink=vec3(1.,.04,.34);
	vec3 gold=vec3(1.,.45,.09);
	vec3 neon=mix(pink,blue,smoothstep(-3.,3.,p.x));
	vec3 c;
	if(tower){
		vec2 uv=vec2(abs(n.z)>.65?p.x:p.z,p.y);
		vec2 cell=uv*vec2(.82,.58);
		float light=hash(floor(cell)+floor(p.xz*0.055));
		vec2 q=abs(fract(cell)-.5);
		c=base*vec3(.22,.37,.51);
		c+=vec3(.022,.038,.066)*step(.443,q.y);
		if(n.y<.3 && q.x<.355 && q.y<.28 && light>.48){
			vec3 tint=light>.947?vec3(1.,.43,.17):mix(vec3(.08,.25,.68),vec3(.32,.93,1.),hash(floor(cell*.23)));
			c+=tint*(.28+light*.64)*(.52+.48*step(.038,q.x));
		}
		c+=neon*exp(-abs(p.y-6.)*.56)*.15;
	}else{
		if(distance(base,vec3(.396,.286,.451))<.035) base=coat;
		float bounce=.49+.24*n.y+.18*abs(n.z);
		c=base*vec3(.59,.82,1.)*bounce+neon*.29*pow(max(0.,rim),3.);
		float side=1./(1.+.66*abs(abs(p.x)-5.8)+.53*abs(p.y-2.95));
		c+=(base+.18)*neon*side*(.83+.28*cos(p.z*1.04));
		c+=(base+.26)*gold*exp(-.39*abs(p.z+18.)-.25*abs(p.y-3.));
		if(base.r>.93 || base.g>.92 || base.b>.945) c=base;
	}
	float fog=1.-exp(-.021*max(0.,range-6.));
	vec3 haze=mix(vec3(.115,.19,.38),vec3(.24,.5,.75),smoothstep(6.,32.,p.y));
	haze+=vec3(.19,.035,.15)*exp(-abs(p.x+8.)*.057);
	ALBEDO=mix(c,haze,fog);
}
