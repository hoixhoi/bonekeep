shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// Both choreography and turbulence use the battle-supplied clock, including
// the real-time awakening hold. There is no autonomous shader or particle time.
uniform float phase_time = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float power : hint_range(0.0, 1.0) = 0.0;
uniform float style = 0.0; // plume, lava crack, stone, ember, sweep, floor glow
uniform float seed = 0.0;
varying float arena_y;
varying float facet;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

float turbulence(vec2 p) {
	return noise(p) * 0.62 + noise(p * 2.07 + vec2(7.2, 3.1)) * 0.26
		+ noise(p * 4.13 + vec2(2.3, 9.8)) * 0.12;
}

void vertex() {
	if (style < 0.5) {
		VERTEX.x += sin(UV.y * 7.4 - phase_time * 4.7 + seed) * UV.y * UV.y * (9.0 + power * 6.0);
		VERTEX.z += cos(UV.y * 5.0 - phase_time * 3.7 + seed) * UV.y * 6.0;
	}
	arena_y = -(MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	facet = 0.68 + abs(NORMAL.z) * 0.25 + max(NORMAL.y, 0.0) * 0.07;
}

void fragment() {
	float arena_mask = smoothstep(412.0, 430.0, arena_y) * (1.0 - smoothstep(925.0, 947.0, arena_y));
	vec3 crimson = vec3(1.0, 0.012, 0.036);
	vec3 red = vec3(1.0, 0.075, 0.012);
	vec3 gold = vec3(1.0, 0.65, 0.13);
	vec3 hot = vec3(1.0, 0.92, 0.55);
	vec3 color = crimson;
	float alpha = opacity * arena_mask;
	if (style < 0.5) {
		float lift = UV.y;
		vec2 flow = vec2(UV.x * 3.0 + seed, lift * 5.5 - phase_time * 3.4);
		float n = turbulence(flow);
		float curl = (turbulence(flow * 0.62 + vec2(0.0, phase_time * 0.6)) - 0.5) * 0.85;
		curl += sin(lift * 11.0 - phase_time * 6.0 + seed) * lift * 0.12;
		float lateral = abs((UV.x - 0.5) * 2.0 + curl * lift);
		float edge = 1.0 - smoothstep(0.28, 1.0, lateral);
		float tip = 1.0 - smoothstep(0.62, 1.0, lift + (n - 0.5) * 0.48);
		float core = (1.0 - smoothstep(0.06, 0.64, lateral)) * (1.0 - smoothstep(0.20, 0.87, lift));
		core *= 0.50 + smoothstep(0.20, 0.72, n) * 0.50;
		float vein = pow(max(0.0, 1.0 - abs(n - 0.53) * 5.3), 3.0) * (1.0 - lift);
		color = mix(crimson, red, n * 0.58 + edge * 0.18);
		color = mix(color, gold, clamp(core * (0.72 + power * 0.28) + vein * 0.34, 0.0, 1.0));
		color = mix(color, hot, core * core * 0.46);
		alpha *= edge * tip * (0.47 + smoothstep(0.14, 0.59, n) * 0.52) * smoothstep(0.0, 0.06, lift);
	} else if (style < 1.5) {
		float lateral = abs(UV.y - 0.5) * 2.0;
		float core = 1.0 - smoothstep(0.06, 0.44, lateral);
		float glow = pow(max(0.0, 1.0 - lateral), 1.20);
		float pulse = 0.86 + 0.14 * noise(vec2(UV.x * 17.0, phase_time * 1.3));
		color = mix(crimson, gold, core * 0.78);
		color = mix(color, hot, core * core * 0.70);
		alpha *= glow * pulse * (0.92 + power * 0.08) * (1.0 - smoothstep(0.88, 1.0, UV.x));
	} else if (style < 2.5) {
		float edge = 1.0 - smoothstep(0.015, 0.075, min(min(UV.x, 1.0 - UV.x), UV.y));
		float seam = pow(max(0.0, 1.0 - abs(noise(UV * 7.0) - 0.50) * 17.0), 3.0);
		color = mix(vec3(0.045, 0.018, 0.022) * facet, red * 0.87, clamp(edge * 0.63 + seam * 0.21, 0.0, 1.0));
		alpha *= 0.95;
	} else if (style < 3.5) {
		vec2 p = UV * 2.0 - vec2(1.0);
		float core = pow(max(0.0, 1.0 - length(p)), 1.6);
		color = mix(red, hot, core);
		alpha *= core;
	} else if (style < 4.5) {
		float n = turbulence(vec2(UV.x * 34.0 - phase_time * 7.8 + seed, UV.y * 5.0));
		float lateral = abs(UV.y - 0.5) * 2.0;
		float fire = 1.0 - smoothstep(0.32 + n * 0.30, 0.86 + n * 0.14, lateral);
		float core = 1.0 - smoothstep(0.02, 0.43, lateral + (n - 0.5) * 0.24);
		float turn = fract(UV.x - phase_time * 1.8 - seed * 0.13);
		float arc = smoothstep(0.0, 0.035, turn) * (1.0 - smoothstep(0.22, 0.76, turn));
		color = mix(crimson, gold, fire * 0.48 + core * 0.44);
		color = mix(color, hot, core * 0.84);
		alpha *= fire * (0.76 + n * 0.24) * arc;
	} else {
		float radius = length(UV * 2.0 - vec2(1.0));
		float glow = pow(max(0.0, 1.0 - radius * radius), 2.0);
		color = mix(crimson, red, glow * 0.5);
		alpha *= glow * (0.31 + power * 0.22);
	}
	ALBEDO = color * ((style > 1.5 && style < 2.5) ? 1.0 : 1.26);
	ALPHA = alpha;
}
