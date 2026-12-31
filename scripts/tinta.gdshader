shader_type canvas_item;
// As imagens guardam R = tinta, G = cor de destaque, A = opacidade.
// Assim o mesmo desenho serve para qualquer paleta (papel claro ou papel indigo).
uniform vec4 papel : source_color = vec4(0.9, 0.89, 0.85, 1.0);
uniform vec4 tinta : source_color = vec4(0.1, 0.12, 0.16, 1.0);
uniform vec4 destaque : source_color = vec4(0.78, 0.21, 0.12, 1.0);
uniform sampler2D ruido : repeat_enable;
uniform float dissolver = 0.0;
uniform float clarao = 0.0;
varying vec4 cor_no;
void vertex() { cor_no = COLOR; }
void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float r = clamp(t.r, 0.0, 1.0);
	float g = clamp(t.g, 0.0, 1.0 - r);
	vec3 c = papel.rgb * (1.0 - r - g) + tinta.rgb * r + destaque.rgb * g;
	c = mix(c, destaque.rgb, clarao);
	float n = texture(ruido, UV * 0.8).r;
	float d = 1.0 - smoothstep(n - 0.12, n + 0.02, dissolver * 1.14);
	COLOR = vec4(c, t.a * cor_no.a * (dissolver <= 0.0 ? 1.0 : d));
}
