shader_type canvas_item;

uniform float dmg_progress : hint_range(0.0, 1.0) = 0.0;
uniform float reload_progress : hint_range(0.0, 1.0) = 0.0;

// Hranice mezi hlavou (vlevo = reload) a hlavní (vpravo = DMG)
uniform float split_x : hint_range(0.0, 1.0) = 0.40;
// 0.0 = ostrý pixel-art řez
uniform float blend_softness : hint_range(0.0, 0.1) = 0.0;

uniform vec3 dmg_target_color : source_color = vec3(0.75, 0.15, 1.0);    // fialová (hlaveň)
uniform vec3 reload_target_color : source_color = vec3(0.15, 1.0, 0.35); // zelená (hlava věže)

// Jas tmavších částí (pancíř, tmavší cívky)
uniform float body_brightness : hint_range(0.5, 2.5) = 1.35;
// Prahy: tmavý obrys zůstane nedotčený, bílé cívky a odlesky se jemně obarví
uniform float min_val : hint_range(0.0, 0.5) = 0.20;
uniform float blue_sensitivity : hint_range(0.0, 0.3) = 0.03;
uniform float white_keep : hint_range(0.0, 1.0) = 0.55;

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

	// Zachytí modrošedou, tyrkysovou i bílé svítící pixely; tmavý obrys nechá být
	float is_colored = step(min_val, max_c) * (
		step(blue_sensitivity, blueness) + step(0.80, min_c)
	);
	is_colored = clamp(is_colored, 0.0, 1.0);

	// 0.0 = hlava vlevo (reload -> zelená), 1.0 = hlaveň vpravo (DMG -> fialová)
	float is_barrel = (blend_softness <= 0.001)
		? step(split_x, UV.x)
		: smoothstep(split_x - blend_softness, split_x + blend_softness, UV.x);

	vec3 target_color = mix(reload_target_color, dmg_target_color, is_barrel);
	float strength = mix(reload_progress, dmg_progress, is_barrel);

	// Tmavší pancíř a první cívky lehce zesvětlí; jasné jádro a špička se nepřepálí
	float is_bright = smoothstep(0.55, 0.75, max_c);
	float boost = mix(body_brightness, 1.0, is_bright);

	// Zachová světlý gradient na špičce hlavně a bílý odlesk v jádře
	float white_mix = smoothstep(0.50, 0.98, min_c) * white_keep;
	vec3 recolored = mix(target_color * max_c * boost, vec3(1.0), white_mix);

	vec3 final_rgb = mix(tex.rgb, recolored, strength * is_colored);
	COLOR = vec4(final_rgb, tex.a) * v_modulate;
}
