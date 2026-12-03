shader_type canvas_item;
// Dialogue background (designer.md 7.3): everything under the veil — the panorama, the people and things standing in
// it, the signs on the stone — blurred and dimmed together, so no sharp figure or mark stays behind a talk.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform vec2 step_uv = vec2(0.0);   // one blur step in screen uv
uniform float dim = 0.0;            // 0..1 darkening

void fragment() {
	vec3 c = vec3(0.0);
	if (step_uv.x > 0.0) {
		for (int i = -2; i <= 2; i++) {
			for (int j = -2; j <= 2; j++) {
				c += texture(screen_tex, SCREEN_UV + vec2(float(i), float(j)) * step_uv).rgb;
			}
		}
		c /= 25.0;
	} else {
		c = texture(screen_tex, SCREEN_UV).rgb;
	}
	COLOR = vec4(c * (1.0 - dim), 1.0);
}
