shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 10.0) = 4.5;
uniform vec4 tint_color : source_color = vec4(0.086, 0.125, 0.188, 0.65);

void fragment() {
	vec4 blurred = textureLod(screen_texture, SCREEN_UV, blur_amount);
	COLOR.rgb = mix(blurred.rgb, tint_color.rgb, tint_color.a);
	COLOR.a = 1.0;
}
//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
