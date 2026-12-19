shader_type canvas_item;
// The evening tone of the painted day (slice-08-spec 4.5, slice enter.light: evening): over the panorama and
// everything standing in it (people, things, patches), under the interface marks (PanoramaView.set_light).
//  - exposure −0.6 stop and a warmer balance, in linear light;
//  - deeper shadow low in the frame and in the corners (the floor and the corners go first);
//  - the light sources keep their brightness: warm bright pixels (lamp glass, shades, fire, candle flames) and their
//    warm halos are kept from the original — a key on warmth × brightness, no mask needed;
//  - day behind a window (bright, bluish or green) is dimmed further to a dusk grey-blue until the eve_* curtains;
//  - nothing is pushed over 1 (no blown highlights).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float amount = 1.0;              // 0 = as painted
uniform float exposure_stops = -1.2;     // spec 4.5: ~0.6 over a day render; the painted rooms are already dim and warm
uniform vec3 warm = vec3(1.10, 0.95, 0.76);
uniform float low_shadow = 0.32;         // extra darkening at the bottom edge of the frame
uniform float window_dim = 0.55;        // cold bright pixels (day behind a window, until the eve_* curtains)
uniform float corner_shadow = 0.28;      // extra darkening in the corners

vec3 to_lin(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
vec3 to_srgb(vec3 c) { return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2)); }

// How much a pixel is a light source or its halo: warm (red over blue) and bright.
float lamp_key(vec3 c) {
	float mx = max(c.r, max(c.g, c.b));
	float warmth = smoothstep(0.04, 0.22, c.r - c.b);
	float core = smoothstep(0.8, 0.96, mx) * warmth;                 // the lamp itself, the fire, a flame
	// the glow round it: bright and strongly warm (a sunlit yellow wall is neither enough to pass)
	float halo = smoothstep(0.7, 0.88, mx) * smoothstep(0.3, 0.5, c.r - c.b) * 0.55;
	return clamp(max(core, halo), 0.0, 1.0);
}

void fragment() {
	vec3 src = texture(screen_tex, SCREEN_UV).rgb;
	vec3 lin = to_lin(src) * exp2(exposure_stops) * warm;
	// day behind the glass: bright and not warm — dimmed further and pulled to a dusk grey-blue
	float mx = max(src.r, max(src.g, src.b));
	float cold = smoothstep(0.5, 0.85, mx) * (1.0 - smoothstep(-0.03, 0.04, src.r - src.b));   // sky/leaves, not white cloth
	float lum = dot(lin, vec3(0.2126, 0.7152, 0.0722));
	lin = mix(lin, vec3(lum) * vec3(0.8, 0.9, 1.15) * (1.0 - window_dim), cold);
	vec2 q = SCREEN_UV * 2.0 - 1.0;
	float low = smoothstep(0.15, 1.0, q.y);                          // q.y = 1 at the bottom
	float corner = smoothstep(0.55, 1.35, length(q * vec2(0.85, 1.0)));
	lin *= (1.0 - low_shadow * low) * (1.0 - corner_shadow * corner);
	vec3 eve = to_srgb(lin);
	// lights keep their own brightness, slightly warmer — never brighter than painted
	vec3 lamp = min(src * vec3(1.0, 0.98, 0.93), vec3(1.0));
	vec3 outc = mix(eve, lamp, lamp_key(src));
	COLOR = vec4(mix(src, clamp(outc, 0.0, 1.0), amount), 1.0);
}
