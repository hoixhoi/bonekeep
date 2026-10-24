shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// Curved mesh flames run entirely on the sampled combat clock.
uniform float phase_time = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float power : hint_range(0.0, 1.0) = 0.0;
uniform float style = 0.0; // 0 rising volume, 1 floor crown, 2 warm floor glow
uniform float seed = 0.0;
varying float arena_y;
varying float facet;

float hash(vec2 point) {
	return fract(sin(dot(point, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = fract(point);
	blend = blend * blend * (3.0 - 2.0 * blend);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), blend.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), blend.x), blend.y);
}

float turbulence(vec2 point) {
	return noise(point) * 0.64 + noise(point * 2.07 + vec2(3.1, 7.8)) * 0.25
		+ noise(point * 4.11 + vec2(9.7, 2.3)) * 0.11;
}

void vertex() {
	if (style < 0.5) {
		float sway = sin(UV.y * 7.0 - phase_time * 4.2 + seed);
		VERTEX.x += sway * UV.y * UV.y * (7.0 + 5.0 * power);
		VERTEX.z += cos(UV.y * 5.0 - phase_time * 3.4 + seed) * UV.y * 6.0;
	} else if (style < 1.5) {
		VERTEX.y += sin(UV.x * 106.0 - phase_time * 5.6) * UV.y * UV.y * 7.0;
	}
	arena_y = -(MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	facet = 0.80 + abs(NORMAL.z) * 0.20;
}

void fragment() {
	float arena_mask = smoothstep(412.0, 430.0, arena_y) * (1.0 - smoothstep(925.0, 947.0, arena_y));
	vec3 outer_fire = vec3(1.0, 0.095, 0.003);
	vec3 orange = vec3(1.0, 0.31, 0.015);
	vec3 gold = vec3(1.0, 0.78, 0.22);
	vec3 hot = vec3(1.0, 0.94, 0.66);
	vec3 color = orange;
	float alpha = opacity * arena_mask;
	if (style < 0.5) {
		float lift = UV.y;
		vec2 flow = vec2(UV.x * 3.2 + seed, lift * 5.5 - phase_time * 2.6);
		float n = turbulence(flow);
		float curl = (turbulence(flow * 0.63 + vec2(0.0, phase_time * 0.3)) - 0.5) * 0.58;
		float lateral = abs((UV.x - 0.5) * 2.0 + curl * lift);
		float edge = 1.0 - smoothstep(0.39, 1.0, lateral);
		float tip = 1.0 - smoothstep(0.70, 1.0, lift + (n - 0.5) * 0.22);
		float folds = smoothstep(0.16, 0.58, n + (1.0 - lift) * 0.23);
		float core = (1.0 - smoothstep(0.08, 0.61, lateral))
			* (1.0 - smoothstep(0.25, 0.81, lift)) * (0.74 + n * 0.26);
		float veins = pow(max(0.0, 1.0 - abs(n - 0.52) * 4.7), 3.0) * (1.0 - lift);
		color = mix(outer_fire, orange, edge * (0.36 + n * 0.55));
		color = mix(color, gold, clamp(core * 1.22 + veins * 0.40, 0.0, 1.0));
		color = mix(color, hot, core * core * 0.69);
		alpha *= edge * tip * (0.34 + folds * 0.61) * smoothstep(0.0, 0.065, lift);
	} else if (style < 1.5) {
		float n = turbulence(vec2(UV.x * 52.0 - phase_time * 0.65, UV.y * 3.6 - phase_time * 2.9));
		float tongue = 0.17 + pow(n, 1.45) * 1.11;
		float shape = 1.0 - smoothstep(tongue - 0.15, tongue + 0.07, UV.y);
		float core = (1.0 - smoothstep(0.04, 0.25, UV.y)) * (0.61 + n * 0.39);
		color = mix(outer_fire, gold, core * 0.9 + (1.0 - UV.y) * n * 0.21);
		alpha *= shape * (0.46 + core * 0.26) * smoothstep(0.0, 0.06, UV.y);
	} else {
		float radius = length(UV * 2.0 - vec2(1.0));
		float glow = pow(max(0.0, 1.0 - radius * radius), 2.1);
		color = mix(outer_fire, orange, glow * 0.35);
		alpha *= glow * 0.21;
	}
	ALBEDO = color * facet * 1.35;
	ALPHA = alpha;
}
