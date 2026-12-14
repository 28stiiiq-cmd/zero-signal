shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D surface_map : filter_linear_mipmap,repeat_enable;
uniform sampler2D shop : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D posters : source_color, filter_linear_mipmap,repeat_disable;
uniform vec3 feet;
uniform bool simple;
uniform vec2 taxis;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float pool(vec2 p){return 1./(1.+dot(p,p));}
// Intersect a reflected camera ray with one of the two corner displays.
vec3 print_light(vec3 ro,vec3 ray,vec3 at,vec2 normal,float width,float half_uv,vec2 ripple){
	float k=dot(at.xz-ro.xz,normal)/min(-.013,dot(ray.xz,normal));
	vec3 hit=ro+ray*k-at;
	vec2 coord=vec2(dot(hit.xz,vec2(normal.y,-normal.x)),-.5*hit.y)/width+ripple;
	float mask=1.-smoothstep(.42,.52,max(abs(coord.x),abs(coord.y)));
	vec2 uv=clamp(coord+.5,vec2(.01),vec2(.99));
	uv.x=.5*uv.x+half_uv;
	return textureLod(posters,uv,3.8).rgb*mask*step(0.,k);
}
void fragment(){
	vec2 p=pos.xz;
	vec3 eye=normalize(CAMERA_POSITION_WORLD-pos);
	vec3 stone=texture(surface_map,p/vec2(4.,2.)).rgb;
	vec3 detail=texture(surface_map,p*vec2(.61,2.4)).rgb;
	float grit=stone.r+detail.r*.56-.78;
	vec2 bend=vec2(grit*.41,grit*.61);
	float wet=smoothstep(.22,.60,stone.r);
	vec3 rose=vec3(1.,.156,.04);
	vec3 ice=vec3(.016,.98,.77);
	vec3 gold=vec3(1.,.51,.075);
	vec3 hue=mix(rose,ice,smoothstep(-2.,2.,p.x));
	vec2 tile=fract((p+.002)*vec2(.5,1.));
	float curb=abs(p.y+3.);
	bool road=curb<2.96;
	vec3 c=vec3(.032,.062,.105)*(1.+grit*.69);
	if(!road){
		c*=1.-.56*max(step(tile.x,.009),step(tile.y,.017));
		c+=stone.b*.15;
		if(abs(p.x)>3.92)c*=1.-.63*stone.g;
		float lane=abs(abs(p.x)-3.64);
		c+=hue*(.18*exp(-lane*6.)+.66*(1.-smoothstep(.02,.047,lane)));
		if(abs(p.x)<.69 && p.y> -16. && p.y<8.){
			float a=abs(fract(p.y*.54-.27*abs(p.x))-.5);
			c+=gold*(1.-smoothstep(.018,.052,a))*(.36+.27*cos(p.y*1.2+TIME*3.));
		}
	}else{
		c*=.51;
		if(abs(p.x)<2.36 && fract(p.y*1.53)>.44)c+=vec3(.22,.27,.36)*(.7+grit);
		if(abs(p.x)>2.58 && curb<.06 && fract(p.x*.31)>.37)c+=gold*.6;
		for(int i=0;i<2;i++){
			vec2 off=p-vec2(taxis[i],-1.6-2.8*float(i));
			c+=mix(ice,rose,float(i))*.61*pool(off*vec2(.66,1.41));
		}
	}
	float band=abs(curb-3.05);
	if(band<.13 && abs(p.x)<6. && fract((p.x+p.y)*2.)>.34)c+=gold*.74;
	float edge=abs(p.x+grit*.52);
	float fade=clamp(1.-eye.y,.09,.89);
	vec3 reflected=hue*exp(-abs(edge-4.33)*.8)*(.74+.26*sin(p.y*.76));
	reflected+=gold*exp(-abs(p.x+grit*.65)*1.12)*smoothstep(1.,17.,-p.y);
	reflected+=ice*.34*pool(vec2(p.x-1.2,(p.y+6.)*.21)+bend);
	reflected+=rose*.35*pool(vec2(p.x+1.94,p.y*.24)+bend);
	if(!simple){
		float f=(p.y+17.7)/max(.1,eye.z);
		vec2 projected=vec2(p.x-eye.x*f,eye.y*f-3.5)+bend;
		vec2 uv=projected/vec2(6.7,-1.37);
		float mask=1.-smoothstep(.36,.6,max(abs(uv.x),abs(uv.y)));
		vec3 ray=eye*vec3(-1.,1.,-1.);
		reflected+=print_light(pos,ray,vec3(-4.32,5.95,-6.84),vec2(.333,.943),3.47,0.,bend*.56);
		reflected+=print_light(pos,ray,vec3(4.43,5.38,-7.76),vec2(-.276,.961),2.87,.5,bend*.56);
		reflected+=textureLod(shop,uv+.5,3.8).rgb*mask*.88;
		vec2 drop=fract(p*2.7)-.5;
		float phase=fract(TIME*1.63+floor(p.x*2.7)*.317+floor(p.y*2.7)*.73);
		float ripple=abs(length(drop)-phase*.41);
		reflected+=vec3(.14,.28,.37)*(1.-phase)*(1.-smoothstep(.001,.022,ripple))*wet;
	}
	c+=reflected*fade*(.14+wet*.83+grit*.82);
	c+=vec3(.16,.33,.41)*fade*fade*(.21+grit*.32);
	c+=vec3(.92,.33,.057)*pool(vec2(p.x+grit*1.78,(p.y-2.)*.63))*wet*.58;
	c*=mix(.12,1.,smoothstep(.06,.68,length((p-feet.xz)*vec2(1.,1.4))));
	ALBEDO=mix(c,vec3(.18,.28,.47),smoothstep(16.,61.,length(pos-CAMERA_POSITION_WORLD)));
}
