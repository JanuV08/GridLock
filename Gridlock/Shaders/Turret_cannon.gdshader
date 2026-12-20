shader_type canvas_item;

uniform float dmg_progress : hint_range(0.0, 1.0) = 0.0;
uniform float reload_progress : hint_range(0.0, 1.0) = 0.0;

// Střed kulaté hlavy věže v UV souřadnicích (0.0 až 1.0) a její poloměr v pixelech PNG
uniform vec2 body_center = vec2(0.7, 0.5);
uniform float body_radius_px : hint_range(0.0, 64.0) = 8.0;
// 0.0 = ostrý pixel-art řez, vyšší hodnota = měkčí přechod v pixelech
uniform float blend_softness_px : hint_range(0.0, 10.0) = 0.0;

uniform vec3 dmg_target_color : source_color = vec3(0.75, 0.15, 1.0);    // fialová (hlaveň)
uniform vec3 reload_target_color : source_color = vec3(0.15, 1.0, 0.35); // zelená (tělo věže)

// True = přebarví jen namodralé pixely; False = přebarví celou oblast
uniform bool only_blue_pixels = true;
uniform float blue_sensitivity : hint_range(0.0, 1.0) = 0.08;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a <= 0.01) {
		discard;
	}

	// Převod na skutečné pixely, aby kruh nebyl šiška u obdélníkového obrázku
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	float dist_px = length((UV - body_center) * tex_size);

	// 0.0 = uvnitř kruhu (věž / reload), 1.0 = mimo kruh (hlaveň / DMG)
	float is_barrel = (blend_softness_px <= 0.001)
		? step(body_radius_px, dist_px)
		: smoothstep(body_radius_px - blend_softness_px, body_radius_px + blend_softness_px, dist_px);

	vec3 target_color = mix(reload_target_color, dmg_target_color, is_barrel);
	float strength = mix(reload_progress, dmg_progress, is_barrel);

	float lum = max(tex.r, max(tex.g, tex.b));

	float blue_mask = 1.0;
	if (only_blue_pixels) {
		float blueness = tex.b - tex.r;
		float sat = lum - min(tex.r, min(tex.g, tex.b));
		blue_mask = smoothstep(blue_sensitivity, blue_sensitivity + 0.1, blueness)
			* smoothstep(0.04, 0.15, sat);
	}

	vec3 recolored = target_color * lum;
	vec3 final_rgb = mix(tex.rgb, recolored, strength * blue_mask);
	COLOR = vec4(final_rgb, tex.a) * v_modulate;
}
