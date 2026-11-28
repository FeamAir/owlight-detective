// Round loupe of the PIER-01 deduce screen: the square picture is cut to a circle, with a brass rim.
shader_type canvas_item;

uniform vec4 rim_color : source_color = vec4(0.753, 0.561, 0.271, 1.0);
uniform float rim = 0.04;

void fragment() {
	float d = distance(UV, vec2(0.5)) * 2.0;
	vec4 c = texture(TEXTURE, UV);
	if (d > 1.0) {
		c.a = 0.0;
	} else if (d > 1.0 - rim) {
		c = rim_color;
	}
	COLOR = c;
}
