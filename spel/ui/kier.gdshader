// SPDX-License-Identifier: GPL-3.0-or-later
// Het doek van `doek gleuf`: alles is donker, op een streep licht na die door een gleuf naar beneden valt. In hele kunstpixels, met een rafelrand.
shader_type canvas_item;

uniform vec2 maat = vec2(360.0, 640.0);      // het doek, in eenheden
uniform float px = 1.333;                    // een kunstpixel
uniform vec4 gleuf = vec4(150.0, 60.0, 210.0, 80.0);   // de gleuf: links, boven, rechts, onder
uniform vec4 voet = vec4(110.0, 330.0, 270.0, 360.0);  // waar het licht op valt
uniform float op : hint_range(0.0, 1.0) = 0.0;         // 0 = dicht, 1 = de hele streep

void fragment() {
	vec2 p = floor(UV * maat / px) * px;
	float t = clamp((p.y - gleuf.y) / max(1.0, voet.y - gleuf.y), 0.0, 1.0);
	float l = mix(gleuf.x, voet.x, t);
	float r = mix(gleuf.z, voet.z, t);
	float m = (l + r) * 0.5;
	float half_ = (r - l) * 0.5 * (0.15 + 0.85 * op);
	float in_ = half_ - abs(p.x - m);                    // zover binnen de streep
	float onder = voet.w - p.y;
	float stip = mod(floor(p.x / px) + floor(p.y / px), 2.0);
	float k = in_ < 0.0 || p.y < gleuf.y || onder < 0.0 ? 0.0 : (min(in_, onder) < 3.0 * px ? 0.5 * stip : 1.0);
	float ver = smoothstep(0.0, 0.25, op * 1.25 - t);    // het licht loopt van boven naar beneden
	float sterk = mix(0.96, 0.74, t) * k * ver;
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.86, 0.55), 0.16 * k * ver);
	COLOR.a *= 1.0 - sterk;
}
