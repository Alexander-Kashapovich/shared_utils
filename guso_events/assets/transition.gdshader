shader_type canvas_item;

uniform sampler2D prev;
uniform float value = 0.5;

uniform sampler2D noise;
uniform float noise_f = 0.5;

void fragment() {
	vec2 p = UV - 0.5;
	float r = length(p);
	float a = atan(p.y, p.x);
	float k = r * sin(a * 4.0);
	vec2 uv_mutator = vec2(cos(k * 6.28), sin(k * 6.28)) * r * 0.1;

	vec2 uv_prev = UV + value * uv_mutator;
	vec2 uv_cur = UV + (1.0 - value) * uv_mutator;

	vec4 pr = texture(prev,uv_prev);
	vec4 c = texture(TEXTURE,uv_cur);

	float mid = 1.0 - abs(value - 0.5) * 2.0;
	float lp = dot(pr.rgb, vec3(0.299, 0.587, 0.114));
	float lc = dot(c.rgb,  vec3(0.299, 0.587, 0.114));
	float lum = max(lp, lc);
	float val = mix(value, texture(noise, UV).r, mid * noise_f * lum);
	COLOR = mix(pr, c, val);
}
