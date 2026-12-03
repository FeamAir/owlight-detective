shader_type canvas_item;
// Relief over a painted picture (owner notes art v1 п. 3, brief 41): the shapes of this item do not paint a colour,
// they relight the picture under them. COLOR.r × 2 — brightness factor, COLOR.g — warm light added, COLOR.a — cover.
// The screen is copied once before the item (BackBufferCopy of ReliefLayer), so a later shape replaces an earlier
// one where they overlap: shadow → light → face gives a raised sign with a dark and a lit edge (SignDraw.relief).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

void fragment() {
	vec3 bg = texture(screen_tex, SCREEN_UV).rgb;
	vec3 lit = bg * (COLOR.r * 2.0) + vec3(1.0, 0.92, 0.78) * COLOR.g * 0.5;
	COLOR = vec4(clamp(lit, 0.0, 1.0), COLOR.a);
}
