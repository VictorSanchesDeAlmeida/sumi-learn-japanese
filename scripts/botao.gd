class_name Botao extends Button
## Botão desenhado: "cheio" (pincelada), "folha" (tira de papel) ou "leve" (só texto).

var rotulo := "":
	set(v):
		rotulo = v
		queue_redraw()
var tipo := "folha"
var atalho := ""
var tam := 24
var sub := ""
var cor_fundo := ""        # troca a cor da pincelada ou da folha
var estado := "":          # "certo" ou "errado", depois da resposta
	set(v):
		estado = v
		queue_redraw()
var _cor_ui: Dictionary = Ui.cor
var _pincelada: Texture2D = load("res://arte/pincelada.png")

func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for e in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(e, StyleBoxEmpty.new())
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)

func _draw() -> void:
	var c := _cor_ui
	var r := Rect2(Vector2.ZERO, size)
	var afunda := 2.0 if button_pressed or (is_pressed() and not disabled) else 0.0
	var alfa := 0.5 if disabled and estado == "" else 1.0
	var tinta: Color = c.tinta
	r.position.y += afunda
	match ("folha" if disabled and tipo == "cheio" else tipo):
		"cheio":
			var f: Color = c[cor_fundo] if cor_fundo != "" else c.tinta
			if is_hovered() and not disabled:
				f = f.lerp(c.destaque, 0.35) if cor_fundo == "" else f.lightened(0.1)
			# a pincelada é um desenho em tinta: aqui só interessa a opacidade dela
			draw_texture_rect(_mascara(), r.grow_individual(6, 4, 6, 4), false, Color(f, alfa))
			tinta = c.papel
		"folha":
			var f: Color = c.folha
			var b: Color = c.tinta
			if estado != "":
				f = c.certo if estado == "certo" else c.destaque
				b = f
				tinta = c.papel
			elif is_hovered() and not disabled:
				f = f.lerp(c.tinta, 0.1)
			draw_rect(Rect2(r.position + Vector2(3, 4 - afunda), r.size), Color(0, 0, 0, 0.13 * alfa))
			draw_rect(r, Color(f, alfa))
			draw_rect(r.grow(-0.75), Color(b, 0.85 * alfa), false, 1.5)
		"leve":
			if is_hovered() and not disabled:
				tinta = c.destaque
	tinta.a *= alfa
	var esp := 34.0 if atalho != "" else 12.0
	var larg := size.x - esp * 2
	var t := tam
	while t > 12 and Ui.kana_f.get_string_size(rotulo, 0, -1, t).x > larg:
		t -= 1
	var alt := Ui.kana_f.get_ascent(t) - Ui.kana_f.get_descent(t)
	var y := size.y / 2 + alt / 2 + afunda - (10.0 if sub != "" else 0.0)
	draw_string(Ui.kana_f, Vector2(esp, y), rotulo, HORIZONTAL_ALIGNMENT_CENTER, larg, t, tinta)
	if sub != "":
		draw_string(Ui.kana_f, Vector2(4, size.y - 9 + afunda), sub, HORIZONTAL_ALIGNMENT_CENTER, size.x - 8, 16, Color(tinta, tinta.a * 0.85))
	if atalho != "" and not DisplayServer.is_touchscreen_available():
		draw_string(Ui.kana_f, Vector2(12, 24 + afunda), atalho, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(tinta, tinta.a * 0.7))

static var _masc: ImageTexture
func _mascara() -> Texture2D:
	if _masc == null:
		var im := _pincelada.get_image()
		if im.is_compressed():
			im.decompress()
		im.clear_mipmaps()
		im.convert(Image.FORMAT_RGBA8)
		var d := im.get_data()
		for i in range(0, d.size(), 4):
			d[i] = 255
			d[i + 1] = 255
			d[i + 2] = 255
		_masc = ImageTexture.create_from_image(Image.create_from_data(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8, d))
	return _masc
