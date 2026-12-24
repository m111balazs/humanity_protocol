shader_type sky;
// A Kepler-442b ege: narancs törpecsillag, vörös horizont, sötét zenit. A csillag a fő fényforrás irányában áll.

uniform vec3 horizon_color : source_color = vec3(0.62, 0.25, 0.16);
uniform vec3 middle_color : source_color = vec3(0.34, 0.12, 0.14);
uniform vec3 zenith_color : source_color = vec3(0.07, 0.035, 0.08);
uniform vec3 star_color : source_color = vec3(1.0, 0.62, 0.32);
uniform float star_radius = 0.075;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void sky() {
	float height = max(EYEDIR.y, 0.0);
	vec3 color = mix(horizon_color, middle_color, smoothstep(0.0, 0.22, height));
	color = mix(color, zenith_color, smoothstep(0.15, 0.75, height));

	// Vékony, vízszintes ködrétegek a horizont közelében.
	float layers = sin(height * 95.0 + sin(EYEDIR.x * 5.0) * 1.3) * sin(height * 41.0 + EYEDIR.z * 3.0);
	color += horizon_color * layers * 0.09 * smoothstep(0.3, 0.02, height);

	float angle = acos(clamp(dot(EYEDIR, LIGHT0_DIRECTION), -1.0, 1.0));
	color += star_color * (0.55 * exp(-angle * 5.0) + 0.4 * exp(-angle * 18.0));
	float disc = 1.0 - smoothstep(star_radius - 0.0025, star_radius + 0.0025, angle);
	float limb = sqrt(max(1.0 - pow(angle / star_radius, 2.0), 0.0));
	color = mix(color, star_color * (0.9 + 0.8 * limb), disc);

	// Halvány csillagok a zenit felé.
	vec3 cell = floor(EYEDIR * 130.0);
	float point = 1.0 - smoothstep(0.1, 0.28, length(fract(EYEDIR * 130.0) - 0.5));
	float star = step(0.985, hash(cell)) * point * (0.3 + 0.7 * hash(cell + 7.0));
	color += vec3(0.9, 0.85, 1.0) * star * smoothstep(0.25, 0.7, height) * (1.0 - disc);
	COLOR = color;
}
