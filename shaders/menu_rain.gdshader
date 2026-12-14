shader_type canvas_item;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment() {
	vec3 rgb = texture(TEXTURE,UV).rgb;
	vec2 q = UV;
	vec2 sky = q-vec2(.56,.6);
	vec3 rose = vec3(.24,.006,.12)*exp(-dot(sky*vec2(4.,2.),sky*vec2(4.,2.)));
	// A travelling spill of light on the buildings, behind the title.
	float lights = smoothstep(.22,.91,rgb.r+.14);
	rgb *= vec3(.94,.94,1.08);
	rgb += lights*(rose+vec3(.03,.02,.08));
	rgb += vec3(.025,.034,.14)*smoothstep(.42,.89,q.y);
	float t = TIME;
	vec2 rain = vec2(q.x+.12*q.y,q.y)*vec2(124.,9.);
	float wind = hash(vec2(floor(rain.x),8.));
	rain.y -= t*(3.2+wind*3.1);
	vec2 local = fract(rain);
	float streak = smoothstep(.92,1.,hash(floor(rain)))*(1.-smoothstep(.0,.075,abs(local.x-.5)));
	streak *= (1.-smoothstep(.0,.27,abs(local.y-.5)));
	rgb += vec3(.26,.46,.53)*streak*smoothstep(.32,.68,q.x);
	COLOR = vec4(rgb,1.);
}
