shader_type canvas_item;
uniform vec4 papel : source_color = vec4(0.9, 0.89, 0.85, 1.0);
uniform sampler2D textura : repeat_enable, filter_linear;
uniform float forca = 0.16;
varying vec2 pos;
void vertex() { pos = VERTEX; }
void fragment() {
	float t = texture(textura, pos / 512.0).r - 0.5;
	COLOR = vec4(papel.rgb + t * forca, 1.0);
}
