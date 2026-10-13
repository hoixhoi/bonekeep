shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// Explicit simulation time preserves pause, Perfect holds and deterministic x2.
uniform float phase_time = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float power : hint_range(0.0, 1.0) = 0.0;
uniform float style = 0.0; // 0 flame ribbon, 1 seal, 2 ember
uniform float seed = 0.0;
varying float arena_y;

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

void vertex() {
	if (style < 0.5) {
		float angle = UV.x * 6.2831853;
		float flame = sin(angle * 13.0 - phase_time * 5.0 + seed) * 0.5
			+ sin(angle * 23.0 + phase_time * 3.8 + seed) * 0.25;
		VERTEX.xy += normalize(VERTEX.xy) * UV.y * UV.y * flame * (14.0 + power * 24.0);
	}
	arena_y = -(MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	// Clip to the battlefield: the attack warning and response cards stay legible.
	float arena_mask = smoothstep(412.0, 430.0, arena_y) * (1.0 - smoothstep(925.0, 947.0, arena_y));
	vec3 gold = vec3(1.0, 0.79, 0.17);
	vec3 orange = vec3(1.0, 0.22, 0.008);
	float alpha = opacity * arena_mask;
	vec3 color = gold;
	if (style < 0.5) {
		float run = UV.x * 35.0 - phase_time * 3.7 + seed;
		float n = noise(vec2(run - UV.y * 3.8, UV.y * 4.2 + phase_time * 1.3));
		n = n * 0.68 + noise(vec2(run * 2.1 + UV.y * 4.0, UV.y * 8.0 - phase_time * 1.4)) * 0.32;
		float tongues = 0.24 + pow(n, 1.4) * 1.03;
		float flame = 1.0 - smoothstep(tongues - 0.11, tongues, UV.y);
		float glow = 0.22 * (1.0 - smoothstep(0.15, 1.0, UV.y));
		float core = 1.0 - smoothstep(0.018, 0.065, abs(UV.y - 0.10));
		float inner_edge = smoothstep(0.0, 0.025, UV.y);
		float tail = 0.88 + 0.12 * sin(UV.x * 6.2831853 - phase_time * 2.3 + seed);
		color = mix(orange, gold, clamp(core + (1.0 - UV.y) * n * 0.40, 0.0, 1.0));
		color = mix(vec3(1.0, 0.14, 0.008), color, smoothstep(0.0, 0.65, 1.0 - UV.y));
		alpha *= max(core, max(flame * 0.94, glow)) * inner_edge * tail;
	} else if (style < 1.5) {
		float line = 1.0 - smoothstep(0.20, 0.50, abs(UV.y - 0.5));
		color = mix(orange, gold, line);
		alpha *= line;
	} else {
		vec2 center = UV - vec2(0.5);
		float core = 1.0 - smoothstep(0.16, 0.50, length(center));
		color = mix(orange, vec3(1.0, 0.93, 0.51), core);
		alpha *= core;
	}
	// Bright unshaded output also survives the transparent viewport composite.
	ALBEDO = color * 1.55;
	ALPHA = alpha;
}
