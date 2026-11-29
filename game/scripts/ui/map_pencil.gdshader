shader_type canvas_item;
// Zone map as Clara's pencil sketch (designer.md 9, круглый стол п. 10): the top view of the 3D blockout in grey
// pencil — edges darkened (Sobel), soft graphite fill — on ivory squared paper.

uniform vec3 paper = vec3(0.933, 0.894, 0.812);
uniform vec3 graphite = vec3(0.23, 0.24, 0.27);
uniform vec3 grid = vec3(0.576, 0.651, 0.671);
uniform float grid_px = 24.0;

float lum(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	float c = lum(texture(TEXTURE, UV).rgb);
	float tl = lum(texture(TEXTURE, UV + px * vec2(-1, -1)).rgb);
	float t = lum(texture(TEXTURE, UV + px * vec2(0, -1)).rgb);
	float tr = lum(texture(TEXTURE, UV + px * vec2(1, -1)).rgb);
	float l = lum(texture(TEXTURE, UV + px * vec2(-1, 0)).rgb);
	float r = lum(texture(TEXTURE, UV + px * vec2(1, 0)).rgb);
	float bl = lum(texture(TEXTURE, UV + px * vec2(-1, 1)).rgb);
	float b = lum(texture(TEXTURE, UV + px * vec2(0, 1)).rgb);
	float br = lum(texture(TEXTURE, UV + px * vec2(1, 1)).rgb);
	float gx = -tl - 2.0 * l - bl + tr + 2.0 * r + br;
	float gy = -tl - 2.0 * t - tr + bl + 2.0 * b + br;
	float edge = clamp(length(vec2(gx, gy)) * 2.2, 0.0, 1.0);
	float shade = (1.0 - smoothstep(0.15, 0.85, c)) * 0.45;
	vec2 fc = FRAGCOORD.xy;
	float g = max(step(mod(fc.x, grid_px), 1.0), step(mod(fc.y, grid_px), 1.0)) * 0.35;
	vec3 col = mix(paper, grid, g);
	col = mix(col, graphite, clamp(shade + edge * 0.85, 0.0, 0.9));
	COLOR = vec4(col, texture(TEXTURE, UV).a);
}
