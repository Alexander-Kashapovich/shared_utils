shader_type canvas_item;

void fragment() {
    lowp vec2 wave = vec2(
		sin(UV.y*16.0 - TIME * 8.0) * 0.04,
		cos(UV.x*16.0 - TIME * 16.0) * 0.004);
   	lowp vec2 wave_t = vec2(
		cos(UV.y*2.0 - TIME * 4.0) * 0.02,
		sin(UV.x*16.0 - TIME * 2.0) * 0.002);
    COLOR = texture(TEXTURE, fract(UV + wave+wave_t));
    lowp float sum_rgb = dot(COLOR.rgb, vec3(1.0));
    lowp float thr = max(sum_rgb - 1.5, 0.0);
    thr *= thr;

	COLOR *= exp((wave.y*wave.x)*2048.0*thr);
}

void light(){}