shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;

// Fire flows in object space across the rotating sphere, including its silhouette.
uniform float age;
uniform float heat;
varying vec3 p;
void vertex() {
	p = VERTEX;
}

float hash(vec3 cell) {
	vec3 h = fract(cell * vec3(.1031, .1030, .0973));
	h += dot(h, h.yxz + 33.33);
	return fract((h.x+h.y)*h.z);
}

float noise(vec3 v) {
	vec3 c = floor(v);
	vec3 f = fract(v);
	f = f*f*(3.0-2.0*f);
	vec2 k = vec2(0., 1.);
	return mix(mix(mix(hash(c), hash(c+k.yxx), f.x), mix(hash(c+k.xyx), hash(c+k.yyx), f.x), f.y),
		mix(mix(hash(c+k.xxy), hash(c+k.yxy), f.x), mix(hash(c+k.xyy), hash(c+1.0), f.x), f.y), f.z);
}

void fragment() {
	vec3 coord = p*2.6 + vec3(1.7*age, -age, 0.);
	float n = noise(coord) + .52*noise(coord*2.4+age) + .27*noise(coord*5.3);
	float rim = clamp(dot(NORMAL, VIEW), 0., 1.);
	float v = n*.82 + rim*.63 - .33;
	vec3 ember = mix(vec3(.70,.05,.01),vec3(1.,.37,.015),smoothstep(.25,.69,v));
	ember = mix(ember, vec3(1.,.88,.21), smoothstep(.61,.89,v));
	ALBEDO = mix(ember,vec3(1.,.99,.85),smoothstep(.9,1.1,v));
	ALPHA = heat;
}
