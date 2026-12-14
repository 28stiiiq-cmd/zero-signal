shader_type spatial;
render_mode unshaded, cull_front;
void vertex() { VERTEX += NORMAL*0.0032; }
void fragment() { ALBEDO = vec3(.026,.036,.079); }
