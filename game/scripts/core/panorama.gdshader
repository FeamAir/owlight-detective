shader_type canvas_item;
// Equirectangular panorama viewer. Same math as scripts/core/pano_math.gd (keep in sync).
// u = 0.5 + yaw/360 (image centre = yaw 0), v = 0.5 - pitch/180.
// «Живая картинка» (fx_on): water ripples and glints, fog drift, swaying crowns, lamp flicker/sway — driven by the
// effect mask of the panorama (assets/pano_fx/<pano>_fx.png: R water, G sky, B tree crowns) and world/ambient_fx.yaml.
// All of it is skipped when fx_on is false (setting «Анимация окружения») or while the view is blurred.

uniform sampler2D pano : source_color, filter_linear, repeat_enable;
uniform float cam_yaw = 0.0;      // radians
uniform float cam_pitch = 0.0;    // radians
uniform float tan_half = 0.4;     // tan(vfov/2)
uniform float aspect = 2.2;
uniform float pannini_d = 0.0;    // generalized Pannini d (0 = rectilinear) — PanoMath.view_projection / screen_to_dir
uniform float pannini_s = 0.0;    // vertical squeeze s (PanoMath.view_mode): Y = tan θ · ((1 − s)·S + s / cos φ)
uniform bool pitch_shift = false; // level camera, the pitch moves the image (PanoMath.view_mode "shift")
uniform float dim = 0.0;          // 0..1 darkening (dialogue background)
uniform float blur = 0.0;         // blur radius in uv units (dialogue background)

uniform bool fx_on = false;
uniform sampler2D fx_mask : filter_linear, repeat_enable;
uniform float fx_time = 0.0;
uniform float water_ripple = 0.0;  // 0..1
uniform float water_glint = 0.0;   // 0..1
uniform float fog_amount = 0.0;    // 0..1 drifting wisps near the horizon
uniform float fog_speed = 1.0;
uniform float fog_lake = 0.0;      // extra fog over water
uniform vec3 fog_color = vec3(0.73, 0.76, 0.76);
uniform float crown_sway = 0.0;    // 0..1
uniform vec4 lamp0 = vec4(0.0);    // yaw, pitch (radians), radius (radians), sway amplitude (radians); radius 0 = off
uniform vec4 lamp1 = vec4(0.0);
uniform float lamp_flicker = 0.0;  // 0..1

vec2 dir_to_uv(vec3 d) {
	float y = atan(d.x, -d.z);
	float p = asin(clamp(d.y, -1.0, 1.0));
	return vec2(0.5 + y / (2.0 * PI), 0.5 - p / PI);
}

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Lamp hanging from a point above it: pixels near the lamp are turned around the pivot by a small swinging angle.
vec2 lamp_sway(vec2 yp, vec4 lamp, float phase) {
	if (lamp.z <= 0.0 || lamp.w <= 0.0) {
		return yp;
	}
	vec2 pivot = vec2(lamp.x, lamp.y + lamp.z * 1.6);
	vec2 v = yp - pivot;
	v.x = mod(v.x + PI, 2.0 * PI) - PI;
	v.x *= cos(pivot.y);
	float r = length(v);
	float reach = lamp.z * 3.2;
	if (r > reach) {
		return yp;
	}
	float a = lamp.w * sin(fx_time * 1.3 + phase) * (1.0 - smoothstep(reach * 0.55, reach, r));
	vec2 w = vec2(v.x * cos(a) - v.y * sin(a), v.x * sin(a) + v.y * cos(a));
	w.x /= max(cos(pivot.y), 0.2);
	return pivot + w;
}

float lamp_glow(vec2 yp, vec4 lamp) {
	if (lamp.z <= 0.0) {
		return 0.0;
	}
	vec2 v = yp - lamp.xy;
	v.x = mod(v.x + PI, 2.0 * PI) - PI;
	v.x *= cos(lamp.y);
	return 1.0 - smoothstep(0.0, lamp.z * 2.5, length(v));
}

void fragment() {
	vec2 ndc = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
	float cp = pitch_shift ? 0.0 : cam_pitch;
	vec3 f = vec3(sin(cam_yaw) * cos(cp), sin(cp), -cos(cam_yaw) * cos(cp));
	vec3 r = vec3(cos(cam_yaw), 0.0, sin(cam_yaw));
	vec3 u = cross(r, f);
	vec2 pp = vec2(ndc.x * tan_half * aspect, ndc.y * tan_half);   // point on the projection plane
	if (pitch_shift) {
		pp.y += tan(cam_pitch);
	}
	vec3 d;
	if (pannini_d > 0.0 || pannini_s > 0.0) {
		// inverse Pannini (PanoMath._pannini_inv): azimuth from X, then height tan θ = Y / Sy
		float c;
		float S;
		if (pannini_d > 0.0) {
			float k = pp.x * pp.x / ((pannini_d + 1.0) * (pannini_d + 1.0));
			c = (-k * pannini_d + sqrt(1.0 + k * (1.0 - pannini_d * pannini_d))) / (k + 1.0);
			c = clamp(c, -1.0, 1.0);
			S = (pannini_d + 1.0) / (pannini_d + c);
		} else {
			c = 1.0 / sqrt(1.0 + pp.x * pp.x);
			S = 1.0 / c;
		}
		float sn = sign(pp.x) * sqrt(max(1.0 - c * c, 0.0));
		float Sy = (1.0 - pannini_s) * S + pannini_s / max(c, 1e-4);
		d = normalize(f * c + r * sn + u * (pp.y / Sy));
	} else {
		d = normalize(f + r * pp.x + u * pp.y);
	}
	vec2 uv = dir_to_uv(d);
	vec4 c;
	if (blur > 0.0) {
		c = vec4(0.0);
		for (int i = -2; i <= 2; i++) {
			for (int j = -2; j <= 2; j++) {
				c += texture(pano, uv + vec2(float(i), float(j)) * blur);
			}
		}
		c /= 25.0;
	} else if (!fx_on) {
		c = texture(pano, uv);
	} else {
		vec3 m = texture(fx_mask, uv).rgb;
		vec2 suv = uv;
		float glow = 0.0;
		// lamps: swing (sample turned around the pivot) and warm flicker
		if (lamp0.z > 0.0 || lamp1.z > 0.0) {
			vec2 yp = vec2((uv.x - 0.5) * 2.0 * PI, (0.5 - uv.y) * PI);
			vec2 yp2 = lamp_sway(lamp_sway(yp, lamp0, 0.0), lamp1, 1.7);
			suv = vec2(0.5 + yp2.x / (2.0 * PI), 0.5 - yp2.y / PI);
			glow = max(lamp_glow(yp, lamp0), lamp_glow(yp, lamp1));
		}
		// tree crowns: slow wind sway (only inside the crown mask, edges stay put)
		if (crown_sway > 0.0 && m.b > 0.05) {
			float wv = vnoise(vec2(uv.x * 90.0 + fx_time * 0.35, uv.y * 40.0));
			suv.x += (wv - 0.5) * 0.0016 * crown_sway * m.b * (0.6 + 0.4 * sin(fx_time * 0.8 + uv.x * 40.0));
		}
		// water: ripples in ground-plane coordinates (perspective-correct), slow drift
		vec2 plane = d.xz / max(-d.y, 0.015);
		float ripple = 0.0;
		if (m.r > 0.02 && d.y < 0.0) {
			vec2 q = plane * vec2(2.2, 6.5);
			ripple = vnoise(q + vec2(fx_time * 0.35, fx_time * 0.15)) * 0.6 + vnoise(q * 2.7 - vec2(fx_time * 0.45, 0.0)) * 0.4;
			suv.y += (ripple - 0.5) * 0.0018 * water_ripple * m.r;
		}
		c = texture(pano, suv);
		if (m.r > 0.02 && d.y < 0.0) {
			float dist_fade = clamp(-d.y * 6.0, 0.3, 1.0);
			c.rgb *= 1.0 + (ripple - 0.5) * 0.12 * water_ripple * m.r * dist_fade;
			// glints: tiny sparkles (a few texels of the panorama) on ripple crests, each lives a fraction of a second
			vec2 cell = floor(uv * vec2(2048.0, 1024.0));
			float g = hash(cell + floor(fx_time * 2.5 + hash(cell) * 7.0));
			float sp = step(0.992, g) * smoothstep(0.55, 0.8, ripple);
			c.rgb += vec3(0.95, 0.93, 0.85) * sp * 0.5 * water_glint * m.r;
		}
		// fog wisps: band around the horizon, over the sky and the water (near walls and ground stay clear)
		if (fog_amount > 0.0) {
			float pitch = asin(clamp(d.y, -1.0, 1.0));
			float band = 1.0 - smoothstep(0.02, 0.22, abs(pitch + 0.02));
			float far = max(m.g, m.r * (0.6 + fog_lake * 0.8));
			float n = vnoise(vec2(uv.x * 22.0 - fx_time * 0.02 * fog_speed, pitch * 10.0))
					* 0.65 + vnoise(vec2(uv.x * 57.0 + fx_time * 0.012 * fog_speed, pitch * 26.0 + fx_time * 0.04)) * 0.35;
			float k = fog_amount * band * far * smoothstep(0.35, 0.9, n) * 0.45;
			c.rgb = mix(c.rgb, fog_color, k);
		}
		if (glow > 0.0) {
			float fl = 0.75 + 0.25 * vnoise(vec2(fx_time * 7.0, 0.5)) * vnoise(vec2(fx_time * 2.3, 3.1));
			c.rgb += vec3(0.95, 0.72, 0.38) * glow * glow * 0.35 * lamp_flicker * fl;
		}
	}
	COLOR = vec4(c.rgb * (1.0 - dim), 1.0);
}
