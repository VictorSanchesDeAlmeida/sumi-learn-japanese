shader_type canvas_item;
uniform vec4 tinta : source_color = vec4(0.1, 0.12, 0.16, 1.0);
uniform sampler2D ruido : repeat_enable, filter_linear;
uniform float p = 0.0;
varying vec2 pos;
void vertex() { pos = VERTEX; }
void fragment() {
	float n = texture(ruido, pos / 900.0).r;
	COLOR = vec4(tinta.rgb, smoothstep(n - 0.06, n + 0.06, p * 1.14 - 0.06));
}
