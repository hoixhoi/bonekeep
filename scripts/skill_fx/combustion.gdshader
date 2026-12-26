shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// A turbulent flame envelope complements the sphere, orbit trails and embers.
uniform float elapsed;
uniform float travel;
uniform bool impact;

float hash(vec2 v) {
	vec3 h = fract(v.xyx * vec3(0.1031, 0.103, 0.0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.x+h.y)*h.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.0),f.x),f.y);
}

float billow(vec2 p) {
	float v = 0.0;
	float a = 0.52;
	for (int i=0; i<4; i++) {
		v += a * noise(p);
		p = mat2(vec2(1.5,1.36), vec2(-1.36,1.5))*p + 12.31;
		a *= 0.51;
	}
	return v;
}

void fragment() {
	vec2 p = (UV-0.5)*vec2(2., -2.);
	float t = elapsed;
	float density = 0.;
	float opacity = 1.;
	float hot = 0.;
	if (impact) {
		p.y -= .24*t*t;
		float radius = .075+.52*(1.-exp(-6.5*t));
		vec2 field = p*vec2(4.6,3.3) - vec2(0.,t*2.9);
		vec2 warp = vec2(billow(field+13.), billow(field*1.21))-.5;
		vec2 q = p + .19*warp;
		float clouds = billow(field*1.6+warp*4.);
		float range = length(q*vec2(1.,1.02));
		density = (radius - range)*2.25 + (clouds-.49)*1.4;
		float hollow = smoothstep(.16,.65,t)*(.58+.4*smoothstep(.0,.9,t));
		density -= hollow * (1.-smoothstep(.05,radius,range)) + t*.27;
		density -= max(0.,-p.y-.19)*2.3;
		opacity = (1.-smoothstep(.51,1.3,t)) * (1.-smoothstep(.76,.98,length(p)));
		hot = .55*(1.-smoothstep(.1,.68,t))-.11*t;
	} else {
		// UV.x=1 is the moving core. Curl the wake toward the top of the screen.
		float d = 1.-UV.x;
		float h = p.y-.26*d*d;
		vec2 field = vec2(d*3.7-t*8., h*3.2-t*.82);
		float distortion = billow(field*1.1+9.8)-.5;
		float flame = billow(field+vec2(h+distortion,distortion*3.2));
		density = .79-abs(h+distortion*.43)*1.7-d*.84 + (flame-.52)*1.24;
		opacity = (1.-smoothstep(.7,1.,d)) * (1.-smoothstep(.78,.99,abs(p.y)));
		opacity *= 1.-smoothstep(max(0.,travel-.15),max(.02,travel),d);
		hot = .2-d*.17;
	}
	float s = density+hot;
	vec3 color = mix(vec3(.72,.024,.008),vec3(1.,.21,.012),smoothstep(.01,.25,s));
	color = mix(color,vec3(1.,.67,.025),smoothstep(.25,.55,s));
	color = mix(color,vec3(1.,.94,.44),smoothstep(.54,.86,s));
	color = mix(color,vec3(1.,1.,.92),smoothstep(.81,1.2,s));
	ALBEDO = color;
	ALPHA = opacity*(.42*smoothstep(-.4,.12,density)+.57*smoothstep(-.018,.064,density));
}
