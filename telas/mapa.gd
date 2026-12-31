extends Tela
## O caminho das fases, num rolo de pintura que se arrasta para os lados.

const PASSO := 250.0
const LARG_IMG := 3090.0
# O caminho não tem fim: só existem botões para o trecho visível, e eles vão sendo reaproveitados.
const NOS_VISIVEIS := 18
var rolo: Control
var paisagens := []
var primeiro := 0
var total := 0
var trilha: Control
var nos := []
var faixa: ColorRect
var nivel: Label
var barra: Barra
var abas := []
var perg: Botao
var op: Botao
var painel: Panel
var p_nome: Label
var p_nota: Label
var p_kana: Label
var estudar: Botao
var lutar: Botao
var escolhida := 0
var arrasto := 0.0
var arrastando := false
var topo_rolo := 0.0
var altura_rolo := 500.0

func montar() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	rolo = Control.new()
	rolo.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(rolo)
	total = maxi(Kana.FASES.size(), Jogo.proxima_fase(Jogo.mundo) + 1) + 3
	total = maxi(total, int(dados.get("fase", 0)) + 4)
	for i in 3:
		var p := Ui.imagem(rolo, "paisagem", 0.85)
		p.stretch_mode = TextureRect.STRETCH_SCALE
		paisagens.append(p)
	trilha = Control.new()
	trilha.mouse_filter = MOUSE_FILTER_IGNORE
	trilha.draw.connect(_desenhar_trilha)
	rolo.add_child(trilha)
	for s in mini(NOS_VISIVEIS, total):
		var b := Button.new()
		b.flat = true
		b.focus_mode = FOCUS_NONE
		b.mouse_filter = MOUSE_FILTER_PASS
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		for e in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(e, StyleBoxEmpty.new())
		b.draw.connect(_desenhar_no.bind(b, s))
		b.pressed.connect(func():
			if absf(arrasto) < 12:
				Som.tocar("toque")
				_escolher(primeiro + s))
		rolo.add_child(b)
		nos.append(b)
	faixa = ColorRect.new()
	faixa.color = Color(Ui.cor.papel, 0.0)
	faixa.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(faixa)
	nivel = Ui.texto(self, "Nível %d" % Jogo.nivel, 26, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	barra = Barra.new()
	barra.cor = "apoio"
	barra.valor = float(Jogo.xp) / Jogo.xp_para_subir()
	barra.atraso = 0
	add_child(barra)
	for m in 2:
		var b := Ui.botao(self, Kana.NOMES_MUNDO[m], "cheio" if m == Jogo.mundo else "leve", _trocar.bind(m))
		b.tam = 26
		abas.append(b)
	perg = Ui.botao(self, "Pergaminho", "leve", func(): principal.ir("pergaminho"))
	op = Ui.botao(self, "Opções", "leve", func(): principal.ir("opcoes", {"volta": "mapa"}))
	painel = Panel.new()
	painel.add_theme_stylebox_override("panel", Ui.caixa(Ui.cor.folha, Ui.cor.tinta, 2))
	add_child(painel)
	p_nome = Ui.texto(painel, "", 32, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	p_nota = Ui.texto(painel, "", 20, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	p_kana = Ui.texto(painel, "", 34, "apoio", false, HORIZONTAL_ALIGNMENT_LEFT)
	estudar = Ui.botao(painel, "Estudar", "folha", func(): principal.ir("estudo", {"fase": escolhida}))
	lutar = Ui.botao(painel, "Lutar", "cheio", func(): principal.ir("luta", {"fase": escolhida}))
	lutar.cor_fundo = "destaque"
	_escolher(int(dados.get("fase", Jogo.proxima_fase(Jogo.mundo))), false)

func _trocar(m: int) -> void:
	if m != Jogo.mundo:
		Jogo.mundo = m
		Jogo.salvar()
		Ui.usar(m)
		principal.ir("mapa")

func _escolher(i: int, animar := true) -> void:
	escolhida = i
	var f: Dictionary = Kana.dados_fase(i)
	var livre := Jogo.liberada(Jogo.mundo, i)
	var ks := Kana.da_fase(Jogo.mundo, i)
	p_nome.text = "%d. %s" % [i + 1, f.nome]
	if livre:
		p_nota.text = f.nota
	elif i == 0:
		p_nota.text = "O katakana se abre quando você vencer a fase 5 do hiragana. Já sabe hiragana? Libere tudo em Opções."
	else:
		p_nota.text = "Vença a fase anterior para abrir esta."
	p_kana.text = " ".join(ks) if not ks.is_empty() else f.get("titulo", "Todos os kana")
	p_kana.add_theme_font_size_override("font_size", 34 if ks.size() <= 10 else 25)
	var novo: bool = livre and not ks.is_empty() and not ks.all(func(k): return k in Jogo.vistos)
	estudar.disabled = not livre or ks.is_empty()
	lutar.disabled = not livre
	# numa fase nova, o caminho sugerido é estudar antes
	estudar.tipo = "cheio" if novo else "folha"
	estudar.cor_fundo = "destaque" if novo else ""
	lutar.tipo = "folha" if novo else "cheio"
	estudar.queue_redraw()
	lutar.queue_redraw()
	for n in nos:
		n.queue_redraw()
	if animar:
		create_tween().tween_property(rolo, "position:x", _limite(size.x / 2 - _ponto(i).x), 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _ponto(i: int) -> Vector2:
	return Vector2(170 + i * PASSO, altura_rolo * (0.60 + 0.11 * sin(i * 1.9 + 0.6)))

func _limite(x: float) -> float:
	return clampf(x, minf(0, size.x - (340 + PASSO * (total - 1))), 0)

func arrumar(w: float, h: float, r: bool) -> void:
	var larg := 340 + PASSO * (total - 1)
	var alt_p := 300.0 if r else 176.0
	topo_rolo = 150.0 if r else 84.0
	altura_rolo = h - topo_rolo - alt_p - (30 if r else 22)
	var img_h := LARG_IMG * 760 / 3000
	Ui.por(rolo, 0, topo_rolo, larg, altura_rolo)
	for p in paisagens:
		Ui.por(p, 0, altura_rolo * 0.62 - img_h * 0.6 if r else altura_rolo - img_h + alt_p * 0.25, LARG_IMG, img_h)
	Ui.por(trilha, 0, 0, larg, altura_rolo)
	rolo.position.x = _limite(w / 2 - _ponto(escolhida).x)
	_reciclar(true)
	Ui.por(faixa, 0, 0, w, topo_rolo)
	Ui.por(nivel, 28, 14, 160, 34)
	Ui.por(barra, 28, 52, 160, 8)
	if r:
		Ui.por(op, w - 130, 14, 110, 48)
		Ui.por(perg, w - 290, 14, 160, 48)
		Ui.por(abas[0], w / 2 - 200, 82, 190, 54)
		Ui.por(abas[1], w / 2 + 10, 82, 190, 54)
		Ui.por(painel, 20, h - alt_p - 16, w - 40, alt_p)
		Ui.por(p_nome, 24, 14, w - 90, 44)
		Ui.por(p_kana, 24, 58, w - 90, 50)
		Ui.por(p_nota, 24, 108, w - 90, 84)
		Ui.por(estudar, 24, alt_p - 92, (w - 104) / 2, 70)
		Ui.por(lutar, 40 + (w - 104) / 2, alt_p - 92, (w - 104) / 2, 70)
	else:
		Ui.por(abas[0], w / 2 - 200, 14, 190, 54)
		Ui.por(abas[1], w / 2 + 10, 14, 190, 54)
		Ui.por(op, w - 130, 16, 110, 48)
		Ui.por(perg, w - 290, 16, 160, 48)
		var pw := minf(w - 40, 1240)
		Ui.por(painel, (w - pw) / 2, h - alt_p - 16, pw, alt_p)
		Ui.por(p_nome, 28, 14, pw - 520, 44)
		Ui.por(p_kana, 28, 56, pw - 520, 50)
		Ui.por(p_nota, 28, 106, pw - 520, 58)
		Ui.por(estudar, pw - 462, 50, 200, 76)
		Ui.por(lutar, pw - 236, 50, 208, 76)

func _process(_d: float) -> void:
	_reciclar(false)

## Leva os botões e as paisagens para o trecho que está na tela.
func _reciclar(forcar: bool) -> void:
	var x := -rolo.position.x
	var t := int(x / LARG_IMG)
	for k in 3:
		paisagens[k].position.x = (t + k) * LARG_IMG
		paisagens[k].flip_h = (t + k) % 2 == 1   # espelhada, a emenda some
	var p := clampi(int((x - 170) / PASSO) - 2, 0, total - nos.size())
	if p == primeiro and not forcar:
		return
	primeiro = p
	for s in nos.size():
		var q := _ponto(primeiro + s)
		Ui.por(nos[s], q.x - 58, q.y - 58, 116, 136)
		nos[s].queue_redraw()
	trilha.queue_redraw()

func _desenhar_trilha() -> void:
	var c: Color = Ui.cor.tinta
	for i in range(primeiro, mini(primeiro + nos.size(), total) - 1):
		var a := _ponto(i)
		var b := _ponto(i + 1)
		var aberta := Jogo.liberada(Jogo.mundo, i + 1)
		var n := 9
		for k in range(2, n - 1):
			var p := a.lerp(b, float(k) / n) + Vector2(0, sin(PI * k / n) * 14)
			trilha.draw_circle(p, 5.0 if aberta else 3.0, Color(c, 0.9 if aberta else 0.45))

func _desenhar_no(b: Button, s: int) -> void:
	var i := primeiro + s
	var c: Dictionary = Ui.cor
	var p := Vector2(58, 58)
	var livre := Jogo.liberada(Jogo.mundo, i)
	var fl := Jogo.flores_de(Jogo.mundo, i)
	var raio := 42.0 if b.is_hovered() and livre else 39.0
	if i == escolhida:
		b.draw_arc(p, 52, 0.5, TAU + 0.2, 48, c.destaque, 5.0, true)
	b.draw_circle(p, raio + 3, c.papel, true, -1, true)
	var simb: String = "竜" if Kana.dados_fase(i).inimigos[2] == "ryu" else (str(i + 1) if Kana.sem_fim(i) else Kana.da_fase(Jogo.mundo, i)[0])
	var fundo: Color = c.folha
	var letra: Color = Color(c.tinta, 0.5)
	if fl > 0:
		fundo = c.tinta
		letra = c.papel
	elif livre:
		fundo = c.destaque
		letra = c.papel
	b.draw_circle(p, raio, fundo, true, -1, true)
	if not livre:
		b.draw_arc(p, raio - 1, 0, TAU, 40, Color(c.tinta, 0.5), 2.0, true)
	b.draw_string(Ui.kana_f, p + Vector2(-raio, 16), simb, HORIZONTAL_ALIGNMENT_CENTER, raio * 2, 44 if simb.length() < 3 else 34, letra)
	if fl > 0:
		b.draw_style_box(Ui.caixa(c.papel, Color.TRANSPARENT, 0, 13), Rect2(14, 104, 88, 27))
		for k in 3:
			Ui.flor(b, Vector2(32 + k * 26, 118), 12, k < fl, c.destaque)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			arrastando = e.pressed
			if e.pressed:
				arrasto = 0
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
			rolo.position.x = _limite(rolo.position.x + (90 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -90))

func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		arrasto = 0
		arrastando = e.position.y > topo_rolo and e.position.y < topo_rolo + altura_rolo
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		arrastando = false
	elif e is InputEventMouseMotion and arrastando:
		arrasto += e.relative.x
		rolo.position.x = _limite(rolo.position.x + e.relative.x)

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed():
		return
	match e.keycode:
		KEY_RIGHT: _escolher(mini(escolhida + 1, total - 1))
		KEY_LEFT: _escolher(maxi(escolhida - 1, 0))
		KEY_ENTER, KEY_SPACE:
			if estudar.tipo == "cheio" and not estudar.disabled:
				principal.ir("estudo", {"fase": escolhida})
			elif not lutar.disabled:
				principal.ir("luta", {"fase": escolhida})
		KEY_ESCAPE: principal.ir("titulo")
