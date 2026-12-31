class_name Ui
## Cores, fontes e peças visuais usadas por todas as telas.

# Mundo 0: tinta sobre papel. Mundo 1: ouro sobre papel índigo.
const PALETAS := [
	{"papel": Color("e6e4da"), "tinta": Color("1b2029"), "destaque": Color("c2341d"), "apoio": Color("2f4b73"),
		"certo": Color("3d6b3f"), "suave": Color("5d6269"), "folha": Color("f2f0e8")},
	{"papel": Color("14213c"), "tinta": Color("e6cd86"), "destaque": Color("ee6a4a"), "apoio": Color("93b6d6"),
		"certo": Color("a3cf8c"), "suave": Color("b0ab98"), "folha": Color("1e2f52")},
]
static var cor: Dictionary = PALETAS[0]
static var kana_f: Font = load("res://fontes/KleeOne-SemiBold.ttf")
static var pincel_f: Font = load("res://fontes/YujiBoku-Regular.ttf")
static var ruido: Texture2D = load("res://arte/ruido.png")

static func usar(mundo: int) -> void:
	cor = PALETAS[mundo]

static func material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/tinta.gdshader")
	for c in ["papel", "tinta", "destaque"]:
		m.set_shader_parameter(c, cor[c])
	m.set_shader_parameter("ruido", ruido)
	m.set_shader_parameter("dissolver", 0.0)
	m.set_shader_parameter("clarao", 0.0)
	return m

static func imagem(pai: Node, nome: String, alfa := 1.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://arte/%s.png" % nome)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.material = material()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate.a = alfa
	pai.add_child(t)
	return t

static func texto(pai: Node, t: String, tam: int, c := "tinta", pincel := false, alinhar := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", pincel_f if pincel else kana_f)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor[c])
	l.add_theme_constant_override("line_spacing", 0)
	l.horizontal_alignment = alinhar
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = true  # sem isto a altura mínima do texto quebrado empurra o layout
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(l)
	return l

static func botao(pai: Node, t: String, tipo: String, acao: Callable, atalho := "") -> Botao:
	var b := Botao.new()
	b.rotulo = t
	b.tipo = tipo
	b.atalho = atalho
	b.pressed.connect(func(): Som.tocar("toque"))
	b.pressed.connect(acao)
	pai.add_child(b)
	return b

static func por(c: Control, x: float, y: float, w: float, h: float) -> void:
	if c is Label:
		# garante altura para linhas inteiras; senão o Godot esconde o texto
		var lh: float = c.get_theme_font("font").get_height(c.get_theme_font_size("font_size"))
		var falta := maxf(0, maxf(1, round(h / lh)) * lh + 4 - h)
		y -= falta / 2
		h += falta
	c.position = Vector2(x, y)
	c.size = Vector2(w, h)

static func caixa(fundo: Color, borda := Color.TRANSPARENT, larg := 0, raio := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(larg)
	s.set_corner_radius_all(raio)
	return s

## Flor de cerejeira: cinco pétalas. Cheia = conquistada.
static func flor(alvo: CanvasItem, p: Vector2, r: float, cheia: bool, c: Color) -> void:
	for i in 5:
		var q := p + Vector2.UP.rotated(TAU * i / 5.0) * r * 0.58
		if cheia:
			alvo.draw_circle(q, r * 0.42, c)
		else:
			alvo.draw_arc(q, r * 0.36, 0, TAU, 16, Color(c, 0.45), 1.3, true)
	if cheia:
		alvo.draw_circle(p, r * 0.17, cor.papel)
