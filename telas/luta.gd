extends Tela
## Tela de batalha. As regras ficam em scripts/batalha.gd; aqui é só o que se vê.

enum M {ESPERA, PERGUNTA, REVISAO, PALAVRA}

var bat: Batalha
var modo := M.ESPERA
var tempo := 0.0
var limite := 6.0

var fundo: TextureRect
var heroi: TextureRect
var inim: TextureRect
var enso: TextureRect
var alvo: Label            # kana ou som perguntado
var instr: Label
var ritmo: Barra
var v_heroi: Barra
var v_inim: Barra
var t_heroi: Label
var t_inim: Label
var t_onda: Label
var t_combo: Label
var fugir: Botao
var opc: Array[Botao] = []
var cha: Botao
var golpe: Botao
var gomos: Barra
var t_tinta: Label
# revisão do erro
var painel: Panel
var r_titulo: Label
var r_texto: Label
var seguir: Botao
# golpe de palavra
var pal := {}
var casas := []
var pecas := []
var usadas := []
var sentido: Label
var limpar: Botao
var pos_h := Vector2.ZERO
var pos_i := Vector2.ZERO
var ret := false

func montar() -> void:
	bat = Batalha.new(Jogo.mundo, dados.fase)
	fundo = Ui.imagem(self, "paisagem", 0.34)
	fundo.stretch_mode = TextureRect.STRETCH_SCALE
	heroi = Ui.imagem(self, "heroi")
	inim = Ui.imagem(self, bat.inimigo())
	enso = Ui.imagem(self, "enso")
	alvo = Ui.texto(self, "", 150)
	alvo.autowrap_mode = TextServer.AUTOWRAP_OFF
	alvo.clip_text = false
	instr = Ui.texto(self, "", 23)
	ritmo = _barra("destaque")
	v_heroi = _barra("apoio")
	v_inim = _barra("destaque")
	v_inim.inverter = true
	t_heroi = Ui.texto(self, "", 20, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	t_inim = Ui.texto(self, "", 20, "tinta", false, HORIZONTAL_ALIGNMENT_RIGHT)
	t_onda = Ui.texto(self, "", 20, "suave")
	t_combo = Ui.texto(self, "", 30, "destaque", true)
	fugir = Ui.botao(self, "Fugir", "leve", func(): principal.ir("mapa", {"fase": dados.fase}))
	fugir.tam = 20
	for i in 4:
		var b := Ui.botao(self, "", "folha", _responder.bind(i), str(i + 1))
		b.pressed.disconnect(b.pressed.get_connections()[0].callable)  # sem o som de toque: a resposta já tem o dela
		opc.append(b)
	cha = Ui.botao(self, "", "folha", _cha, "E")
	cha.tam = 21
	golpe = Ui.botao(self, "Golpe de palavra", "cheio", _abrir_palavra, "Q")
	golpe.cor_fundo = "destaque"
	golpe.tam = 23
	gomos = _barra("tinta")
	gomos.gomos = bat.tinta_cheia
	t_tinta = Ui.texto(self, "Tinta", 18, "suave")
	sentido = Ui.texto(self, "", 46)
	sentido.visible = false
	limpar = Ui.botao(self, "Apagar", "leve", _desfazer)
	limpar.visible = false
	painel = Panel.new()
	painel.add_theme_stylebox_override("panel", Ui.caixa(Ui.cor.folha, Ui.cor.tinta, 2))
	painel.visible = false
	add_child(painel)
	r_titulo = Ui.texto(painel, "", 32, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	r_texto = Ui.texto(painel, "", 22, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	seguir = Ui.botao(painel, "Continuar", "cheio", _continuar)
	_atualizar()
	_entrada()

func _barra(c: String) -> Barra:
	var b := Barra.new()
	b.cor = c
	b.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(b)
	return b

func _espera(s: float) -> void:
	var t := create_tween()
	t.tween_interval(s)
	await t.finished

# ---------- posições ----------

func arrumar(w: float, h: float, r: bool) -> void:
	ret = r
	var cx := w / 2
	var bw := minf(330, w / 2 - 90)
	Ui.por(t_heroi, 28, 12, bw, 31)
	Ui.por(v_heroi, 28, 44, bw, 14)
	Ui.por(t_inim, w - 28 - bw, 12, bw, 30)
	Ui.por(v_inim, w - 28 - bw, 44, bw, 14)
	Ui.por(t_onda, cx - 60, 12, 120, 30)
	Ui.por(fugir, cx - 50, 40, 100, 38)
	var fh := h * (0.42 if r else 0.74)
	var fw := fh * 3000 / 760
	Ui.por(fundo, (w - fw) * pingpong(dados.fase, 11) / 11.0, 70 if r else h * 0.68 - fh * 0.86, fw, fh)
	if r:
		var s := w * 0.47
		pos_h = Vector2(12, 120)
		pos_i = Vector2(w - s - 8, 110)
		heroi.size = Vector2(s, s)
		inim.size = Vector2(s, s)
		Ui.por(enso, cx - 145, 440, 290, 290)
		Ui.por(alvo, cx - 145, 440, 290, 280)
		Ui.por(sentido, 40, 470, w - 80, 70)
		Ui.por(t_combo, w - 190, 480, 170, 60)
		Ui.por(instr, 40, 735, w - 80, 68)
		Ui.por(ritmo, cx - 150, 806, 300, 7)
		var bl := (w - 72) / 2
		for i in 4:
			Ui.por(opc[i], 28 + (i % 2) * (bl + 16), 836 + int(i / 2.0) * 126, bl, 110)
		Ui.por(cha, 28, h - 148, 190, 84)
		Ui.por(golpe, 236, h - 148, w - 264, 84)
		Ui.por(gomos, 246, h - 52, w - 284, 12)
		Ui.por(t_tinta, 28, h - 62, 190, 30)
		Ui.por(painel, 24, 820, w - 48, h - 850)
		Ui.por(r_titulo, 28, 20, w - 104, 50)
		Ui.por(r_texto, 28, 76, w - 104, 170)
		Ui.por(seguir, 28, h - 850 - 108, w - 104, 84)
	else:
		var s := 370.0
		pos_h = Vector2(maxf(10, cx - 620), h - 610)
		pos_i = Vector2(minf(w - s - 10, cx + 250), h - 610)
		heroi.size = Vector2(s, s)
		inim.size = Vector2(s, s)
		Ui.por(enso, cx - 140, h - 632, 280, 280)
		Ui.por(alvo, cx - 140, h - 632, 280, 270)
		Ui.por(sentido, cx - 240, h - 620, 480, 70)
		Ui.por(t_combo, cx - 100, 74, 200, 48)
		Ui.por(instr, cx - 270, h - 352, 540, 66)
		Ui.por(ritmo, cx - 150, h - 284, 300, 7)
		for i in 4:
			Ui.por(opc[i], cx - 412 + i * 208, h - 250, 200, 104)
		Ui.por(cha, cx - 412, h - 112, 200, 68)
		Ui.por(golpe, cx - 196, h - 112, 392, 68)
		Ui.por(gomos, cx - 190, h - 32, 380, 10)
		Ui.por(t_tinta, cx + 212, h - 104, 200, 52)
		Ui.por(painel, cx - 412, h - 262, 824, 236)
		Ui.por(r_titulo, 30, 16, 764, 48)
		Ui.por(r_texto, 30, 66, 764, 100)
		Ui.por(seguir, 584, 160, 212, 60)
	for a in [[heroi, pos_h], [inim, pos_i]]:
		a[0].position = a[1]
		a[0].pivot_offset = a[0].size / 2
	alvo.pivot_offset = alvo.size / 2
	enso.pivot_offset = enso.size / 2
	_arrumar_palavra()

func _atualizar() -> void:
	t_heroi.text = "Nível %d   %d/%d" % [Jogo.nivel, bat.vida, bat.vida_max]
	t_inim.text = "%s   %d/%d" % [Kana.INIMIGOS[bat.inimigo()].nome, bat.vida_inimigo, bat.vida_inimigo_max]
	t_onda.text = "%d de %d" % [bat.onda + 1, Batalha.ONDAS]
	t_combo.text = "%d seguidos" % bat.combo if bat.combo >= 3 else ""
	v_heroi.ir(float(bat.vida) / bat.vida_max)
	v_inim.ir(float(bat.vida_inimigo) / bat.vida_inimigo_max)
	gomos.valor = float(bat.tinta) / bat.tinta_cheia
	cha.rotulo = "Chá (%d)" % bat.cha
	cha.disabled = modo != M.PERGUNTA or bat.cha == 0 or bat.vida >= bat.vida_max
	golpe.disabled = modo != M.PERGUNTA or bat.tinta < bat.tinta_cheia
	t_tinta.text = "Tinta cheia!" if bat.tinta == bat.tinta_cheia else "Tinta %d de %d" % [bat.tinta, bat.tinta_cheia]
	cha.queue_redraw()
	golpe.queue_redraw()

func _mostrar_opcoes(v: bool) -> void:
	for b in opc:
		b.visible = v
	for n in [cha, golpe, gomos, t_tinta]:
		n.visible = v

# ---------- andamento ----------

func _entrada() -> void:
	modo = M.ESPERA
	var d: Dictionary = Kana.INIMIGOS[bat.inimigo()]
	inim.texture = load("res://arte/%s.png" % bat.inimigo())
	var m: ShaderMaterial = inim.material
	m.set_shader_parameter("dissolver", 1.0)
	alvo.text = ""
	enso.visible = false
	ritmo.visible = false
	_mostrar_opcoes(false)
	v_inim.atraso = 1.0
	_atualizar()
	instr.text = "%s. %s" % [d.nome, d.sobre]
	if bat.onda == 0 and bat.tipo != "":
		instr.text = "%s! %s" % [bat.info.titulo, bat.info.nota]
	Som.tocar("golpe")
	var t := create_tween()
	t.tween_property(m, "shader_parameter/dissolver", 0.0, 0.7)
	await _espera(2.3)
	enso.visible = true
	ritmo.visible = true
	_mostrar_opcoes(true)
	_nova_pergunta()

func _nova_pergunta() -> void:
	var p := bat.proxima_pergunta()
	var ataque: bool = p.tipo == "ataque"
	alvo.text = p.kana if ataque else Kana.romaji(p.kana)
	alvo.add_theme_font_size_override("font_size", 150 if ataque else 96)
	alvo.add_theme_color_override("font_color", Ui.cor.tinta if ataque else Ui.cor.destaque)
	enso.material.set_shader_parameter("tinta", Ui.cor.tinta if ataque else Ui.cor.destaque)
	instr.text = "Ataque! Que som é este?" if ataque else "Defenda-se! Qual é o kana deste som?"
	for i in 4:
		var b := opc[i]
		b.estado = ""
		b.disabled = false
		b.rotulo = Kana.romaji(p.opcoes[i]) if ataque else p.opcoes[i]
		b.tam = 40 if ataque else 58
	tempo = 0
	limite = bat.tempo_limite(p.tipo)
	modo = M.PERGUNTA
	_atualizar()
	alvo.scale = Vector2(0.7, 0.7)
	create_tween().tween_property(alvo, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not ataque:
		_pulo(inim, pos_i, Vector2(-26, 0), 0.3)

func _process(d: float) -> void:
	if modo == M.PERGUNTA:
		tempo += d
		ritmo.valor = clampf(1.0 - tempo / limite, 0, 1)
		ritmo.atraso = 0

func _responder(i: int) -> void:
	if modo != M.PERGUNTA:
		return
	modo = M.ESPERA
	var p: Dictionary = bat.pergunta
	var r := bat.responder(i, clampf(1.0 - tempo / limite, 0, 1))
	for b in opc:
		b.disabled = true
	opc[p.correta].estado = "certo"
	if r.certo:
		Som.tocar("acerto%d" % mini(bat.combo - 1, 7))
		Som.falar(p.kana)
		if p.tipo == "defesa":
			instr.text = "Defendeu e contra-atacou!"
		await _golpear(p.kana, r.dano, false)
		await _espera(0.35)
		_depois()
	else:
		opc[i].estado = "errado"
		Som.tocar("erro")
		_atualizar()
		await _apanhar(r.sofrido)
		if bat.vida <= 0:
			await _espera(0.9)
			_fim(false)
			return
		await _espera(0.4)
		_revisar(p, r.marcada)

func _revisar(p: Dictionary, marcada: String) -> void:
	modo = M.REVISAO
	_mostrar_opcoes(false)
	ritmo.visible = false
	instr.text = ""
	alvo.text = p.kana
	alvo.add_theme_font_size_override("font_size", 150)
	r_titulo.text = "%s é “%s”" % [p.kana, Kana.romaji(p.kana)]
	r_texto.text = "%s\nVocê marcou “%s”, que é %s." % [Kana.dica(p.kana), Kana.romaji(marcada), marcada]
	painel.visible = true
	Som.falar(p.kana)

func _continuar() -> void:
	if modo != M.REVISAO:
		return
	painel.visible = false
	ritmo.visible = true
	_mostrar_opcoes(true)
	_nova_pergunta()

func _depois() -> void:
	if bat.vida_inimigo > 0:
		_nova_pergunta()
		return
	modo = M.ESPERA
	instr.text = "%s se desfez em tinta." % Kana.INIMIGOS[bat.inimigo()].nome
	Som.tocar("palavra")
	create_tween().tween_property(inim.material, "shader_parameter/dissolver", 1.0, 0.8)
	await _espera(1.3)
	if bat.proxima_onda():
		_entrada()
	else:
		_fim(true)

func _fim(venceu: bool) -> void:
	principal.ir("resultado", bat.concluir(venceu))

func _cha() -> void:
	if modo != M.PERGUNTA:
		return
	var v := bat.tomar_cha()
	if v > 0:
		_numero("+%d" % v, pos_h + heroi.size * Vector2(0.5, 0.2), "certo", 44)
		_atualizar()

# ---------- golpe de palavra ----------

func _abrir_palavra() -> void:
	if modo != M.PERGUNTA or bat.tinta < bat.tinta_cheia:
		return
	modo = M.PALAVRA
	pal = bat.montar_palavra()
	usadas = []
	_mostrar_opcoes(false)
	enso.visible = false
	ritmo.visible = false
	alvo.text = ""
	sentido.text = pal.sentido
	sentido.visible = true
	limpar.visible = true
	instr.text = "Toque nos kana na ordem para escrever “%s”" % Kana.romaji(pal.palavra)
	for i in pal.palavra.length():
		casas.append(Ui.botao(self, "", "folha", _desfazer))
		casas[i].tam = 44
	for i in pal.pecas.size():
		var b := Ui.botao(self, pal.pecas[i], "folha", _por_peca.bind(i), str(i + 1))
		b.tam = 46
		pecas.append(b)
	_arrumar_palavra()

func _arrumar_palavra() -> void:
	var cx := size.x / 2
	var n := casas.size()
	for i in n:
		var c := minf(84, (size.x - 60) / n - 8) if ret else minf(80, 500.0 / n - 8)
		Ui.por(casas[i], cx - (n * (c + 8) - 8) / 2 + i * (c + 8), 580 if ret else size.y - 520, c, 92)
	var m := pecas.size()
	var col := 4 if ret else m
	var pw := 150.0 if ret else minf(112, 900.0 / maxi(m, 1) - 12)
	for i in m:
		var nl := mini(col, m - int(i / float(col)) * col)
		Ui.por(pecas[i], cx - (nl * (pw + 12) - 12) / 2 + (i % col) * (pw + 12), (840 if ret else size.y - 250) + int(i / float(col)) * 122, pw, 108)
	Ui.por(limpar, cx - 80, size.y - 100 if ret else size.y - 112, 160, 60)

func _por_peca(i: int) -> void:
	if modo != M.PALAVRA or i in usadas or usadas.size() >= casas.size():
		return
	usadas.append(i)
	casas[usadas.size() - 1].rotulo = pal.pecas[i]
	pecas[i].disabled = true
	pecas[i].queue_redraw()
	if usadas.size() == casas.size():
		_conferir()

func _desfazer() -> void:
	if modo != M.PALAVRA or usadas.is_empty():
		return
	var i: int = usadas.pop_back()
	casas[usadas.size()].rotulo = ""
	pecas[i].disabled = false
	pecas[i].queue_redraw()

func _conferir() -> void:
	modo = M.ESPERA
	limpar.visible = false
	var escrita := ""
	for i in usadas:
		escrita += pal.pecas[i]
	var certa: bool = escrita == pal.palavra
	for c in casas:
		c.estado = "certo" if certa else "errado"
	var dano := bat.responder_palavra(pal.palavra, certa)
	if certa:
		Som.tocar("palavra")
		Som.falar(pal.palavra)
		instr.text = "%s, “%s”!" % [pal.palavra, pal.sentido]
		await _espera(0.55)
		await _golpear(pal.palavra, dano, true)
		await _espera(0.8)
	else:
		Som.tocar("erro")
		instr.text = "Era %s (%s)." % [pal.palavra, Kana.romaji(pal.palavra)]
		await _espera(2.4)
	for b in casas + pecas:
		b.queue_free()
	casas = []
	pecas = []
	sentido.visible = false
	enso.visible = true
	ritmo.visible = true
	_mostrar_opcoes(true)
	_depois()

# ---------- animações ----------

func _pulo(n: Control, base: Vector2, d: Vector2, dur: float) -> void:
	var t := create_tween()
	t.tween_property(n, "position", base + d, dur * 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "position", base, dur * 0.65).set_trans(Tween.TRANS_QUAD)

func _golpear(t: String, dano: int, forte: bool) -> void:
	_pulo(heroi, pos_h, Vector2(46, -8), 0.35)
	Som.tocar("pincel")
	var l := Ui.texto(self, t, 120 if not forte else 100, "tinta")
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.clip_text = false
	l.size = Vector2(440, 170)
	l.pivot_offset = l.size / 2
	l.position = heroi.position + heroi.size * Vector2(0.9, 0.4) - l.size / 2
	var fim := pos_i + inim.size * 0.5 - l.size / 2
	var tw := create_tween()
	tw.tween_property(l, "position", fim, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	l.queue_free()
	Som.tocar("golpe")
	for i in (3 if forte else 1):
		_mancha(pos_i + inim.size * Vector2(randf_range(0.3, 0.7), randf_range(0.3, 0.7)), randf_range(230, 300) * (1.25 if forte else 1.0))
	_numero(str(dano), pos_i + inim.size * Vector2(0.5, 0.12), "destaque", 74 if forte else 54)
	_tremer(inim, pos_i, 20.0 if forte else 11.0)
	_atualizar()
	await _espera(0.3)

func _apanhar(dano: int) -> void:
	_pulo(inim, pos_i, Vector2(-90, 0), 0.4)
	await _espera(0.15)
	Som.tocar("dano")
	_numero("-%d" % dano, pos_h + heroi.size * Vector2(0.5, 0.15), "destaque", 54)
	_tremer(heroi, pos_h, 15)
	var m: ShaderMaterial = heroi.material
	m.set_shader_parameter("clarao", 0.8)
	create_tween().tween_property(m, "shader_parameter/clarao", 0.0, 0.45)

func _tremer(n: Control, base: Vector2, f: float) -> void:
	var t := create_tween()
	for i in 6:
		t.tween_property(n, "position", base + Vector2(randf_range(-f, f), randf_range(-f, f) * 0.5) * (1.0 - i / 6.0), 0.04)
	t.tween_property(n, "position", base, 0.05)

func _mancha(p: Vector2, s: float) -> void:
	var m := Ui.imagem(self, "mancha%d" % (randi() % 3))
	m.size = Vector2(s, s)
	m.pivot_offset = m.size / 2
	m.position = p - m.size / 2
	m.rotation = randf() * TAU
	m.scale = Vector2(0.4, 0.4)
	var t := create_tween()
	t.tween_property(m, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_property(m, "modulate:a", 0.0, 0.5)
	t.tween_callback(m.queue_free)

func _numero(s: String, p: Vector2, c: String, tam: int) -> void:
	var l := Ui.texto(self, s, tam, c, true)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.clip_text = false
	l.add_theme_color_override("font_outline_color", Ui.cor.papel)
	l.add_theme_constant_override("outline_size", 14)
	l.size = Vector2(240, 90)
	l.position = p - l.size / 2
	var t := create_tween()
	t.tween_property(l, "position:y", l.position.y - 56, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.5)
	t.tween_callback(l.queue_free)

# ---------- teclado ----------

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo():
		return
	var n: int = e.keycode - KEY_1
	if n < 0 or n > 8:
		n = e.keycode - KEY_KP_1
	match modo:
		M.PERGUNTA:
			if n >= 0 and n < 4:
				_responder(n)
			elif e.keycode == KEY_Q:
				_abrir_palavra()
			elif e.keycode == KEY_E:
				_cha()
		M.REVISAO:
			if e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
				_continuar()
		M.PALAVRA:
			if n >= 0 and n < pecas.size():
				_por_peca(n)
			elif e.keycode == KEY_BACKSPACE:
				_desfazer()
	if e.keycode == KEY_ESCAPE:
		principal.ir("mapa", {"fase": dados.fase})
