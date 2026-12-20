shader_type canvas_item;

uniform float dmg_progress : hint_range(0.0, 1.0) = 0.0;
uniform float reload_progress : hint_range(0.0, 1.0) = 0.0;

uniform vec3 dmg_target_color : source_color = vec3(0.75, 0.15, 1.0);    // fialová (vnitřní elektřina)
uniform vec3 reload_target_color : source_color = vec3(0.15, 1.0, 0.35); // zelená (venkovní okruh)

uniform float outer_brightness : hint_range(0.5, 2.5) = 1.35;
uniform float outer_min_val : hint_range(0.0, 0.5) = 0.18;
uniform float core_min_val : hint_range(0.4, 0.95) = 0.58;
uniform float blue_sensitivity : hint_range(0.0, 0.3) = 0.04;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a <= 0.01) {
		discard;
	}

	float max_c = max(tex.r, max(tex.g, tex.b));
	float min_c = min(tex.r, min(tex.g, tex.b));
	float blueness = tex.b - tex.r;
	float is_not_yellow = 1.0 - step(0.15, tex.r - tex.b);

	// Vnitřní elektřina: světlé azurové a bílé pixely (mimo žluté tyčky)
	float is_core = step(core_min_val, max_c) * is_not_yellow;

	// Venkovní okruh: tmavší modrošedé pixely (bez obrysu, šedého prstence, jádra a tyček)
	float is_outer = (1.0 - is_core)
		* is_not_yellow
		* step(outer_min_val, max_c)
		* step(blue_sensitivity, blueness);

	vec3 final_rgb = tex.rgb;

	if (is_core > 0.5) {
		// Zachová jasné bílé odlesky uvnitř fialové elektřiny
		float white_keep = smoothstep(0.45, 0.98, min_c) * 0.65;
		vec3 core_color = mix(dmg_target_color * max_c, vec3(1.0), white_keep);
		final_rgb = mix(tex.rgb, core_color, dmg_progress);
	} else if (is_outer > 0.5) {
		vec3 outer_color = reload_target_color * max_c * outer_brightness;
		final_rgb = mix(tex.rgb, outer_color, reload_progress);
	}

	COLOR = vec4(final_rgb, tex.a) * v_modulate;
}
