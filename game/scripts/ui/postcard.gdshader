shader_type canvas_item;
// «Иллюстрированная открытка» (designer.md 6.1): one look for every intro slide, drawn over what is under it
// (renders of the 3D blockout and the 2D composition in code). Posterize to ~6 tones and tone (warm sepia for the
// office and the letter, cold fog for the lake), INK hatching in the shadows (two diagonal families), paper grain
// and a vignette. `fade` darkens to black (skip / end).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0, 0.85, 0.62);
uniform float tint_amount = 0.55;
uniform float levels = 6.0;
uniform vec3 ink = vec3(0.141, 0.192, 0.247);
uniform float hatch_px = 9.0;
uniform float hatch_amount = 0.5;
uniform float grain = 0.05;
uniform float vignette = 0.5;
uniform float fade = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float line_mask(float v, float period) {
	float d = abs(mod(v, period) - period * 0.5);
	return 1.0 - smoothstep(0.6, 1.6, d);
}

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 toned = mix(c, clamp(l * tint * 1.18, 0.0, 1.0), tint_amount);
	toned = floor(toned * levels + 0.5) / levels;
	vec2 px = FRAGCOORD.xy;
	float h1 = line_mask(px.x + px.y, hatch_px) * (1.0 - smoothstep(0.22, 0.36, l));
	float h2 = line_mask(px.x - px.y, hatch_px) * (1.0 - smoothstep(0.10, 0.22, l));
	toned = mix(toned, ink, clamp((h1 + h2) * hatch_amount, 0.0, 0.85));
	toned += (hash(floor(px * 0.75)) - 0.5) * grain;
	vec2 q = SCREEN_UV - 0.5;
	float vig = 1.0 - vignette * smoothstep(0.25, 0.75, length(q * vec2(1.25, 1.0)));
	toned *= vig;
	COLOR = vec4(mix(toned, vec3(0.0), fade), 1.0);
}
