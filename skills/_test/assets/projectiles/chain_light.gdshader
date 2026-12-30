shader_type canvas_item;

uniform float speed = 1.0;
uniform sampler2D noise_sampler;

float plot(float x, float y)
{
    return smoothstep(0.8,1.0,1.0 - abs(y - x));
}

float noise(vec2 uv)
{
	return texture(noise_sampler,uv).r;
}
void fragment() {
    vec2 uv = vec2(32.0 * UV.x,UV.y);
	
    float wave = noise(vec2(uv.x + uv.y,sin(TIME + uv.x))) * 0.3 + 0.5;
	
	float wave2 = cos(uv.x * 4.0 - 8.0 * speed * TIME * 0.2) * 0.1 + 0.5;
	
	float edges = 0.5 - abs(UV.x - 0.5);
	edges *= 2.0;
	
    float a = plot(wave, uv.y) * edges;
	float b = plot(wave2,uv.y) * edges;
	COLOR.rgb = COLOR.rgb * 0.5 + 0.5 * max(a,b) * COLOR.rgb;
    COLOR.a = a + b;
}