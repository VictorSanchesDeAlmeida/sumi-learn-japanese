extends Tela
## Cartões dos kana novos: ordem dos traços, som, dica e uma palavra.

var ks: Array
var i := 0
var titulo: Label
var voltar: Botao
var traco: TracoKana
var som: Label
var dica: Label
var par: Label
var ex_k: Label
var ex_s: Label
var ouvir: Botao
var ant: Botao
var prox: Botao
var minis := []

func montar() -> void:
	ks = dados.get("lista", Kana.da_fase(Jogo.mundo, dados.fase))
	i = dados.get("indice", 0)
	voltar = Ui.botao(self, "Voltar", "leve", _voltar)
	titulo = Ui.texto(self, Kana.dados_fase(dados.fase).nome if not dados.has("lista") else "Pergaminho", 28)
	traco = TracoKana.new()
	traco.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	add_child(traco)
	som = Ui.texto(self, "", 92, "destaque", false, HORIZONTAL_ALIGNMENT_LEFT)
	dica = Ui.texto(self, "", 26, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	par = Ui.texto(self, "", 20, "suave", false, HORIZONTAL_ALIGNMENT_LEFT)
	ex_k = Ui.texto(self, "", 44, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	ex_s = Ui.texto(self, "", 24, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
	ouvir = Ui.botao(self, "Ouvir", "folha", func(): Som.falar(ks[i], true))
	ouvir.visible = Som.tem_voz()
	ant = Ui.botao(self, "Anterior", "folha", func(): _mostrar(i - 1))
	prox = Ui.botao(self, "Próximo", "cheio", _avancar)
	for k in ks.size():
		var b := Ui.botao(self, ks[k], "folha", func(): _mostrar(k))
		b.tam = 30
		minis.append(b)
	_mostrar(i)

func _voltar() -> void:
	principal.ir("pergaminho" if dados.has("lista") else "mapa", {} if dados.has("lista") else {"fase": dados.fase})

func _avancar() -> void:
	if i < ks.size() - 1:
		_mostrar(i + 1)
	elif dados.has("lista"):
		_voltar()
	else:
		principal.ir("luta", {"fase": dados.fase})

func _mostrar(n: int) -> void:
	i = clampi(n, 0, ks.size() - 1)
	var k: String = ks[i]
	if not dados.has("lista"):
		Jogo.ver([k])
	traco.mostrar(k)
	som.text = Kana.romaji(k)
	dica.text = Kana.dica(k)
	par.text = ("Mesmo som do hiragana %s. " % Kana.para_hiragana(k) if Jogo.mundo == 1 else "") + \
		("1 traço" if traco.quantos() == 1 else "%d traços" % traco.quantos()) + ". Toque no desenho para rever."
	var p := Kana.exemplo(k)
	ex_k.text = p
	ex_s.text = "%s, “%s”" % [Kana.romaji(p), Kana.PALAVRAS[p]] if p != "" else ""
	ant.disabled = i == 0
	ant.queue_redraw()
	var fim := i == ks.size() - 1
	prox.cor_fundo = "destaque" if fim else ""
	prox.rotulo = ("Voltar" if dados.has("lista") else "Lutar") if fim else "Próximo"
	for m in minis.size():
		minis[m].tipo = "cheio" if m == i else "folha"
		minis[m].queue_redraw()
	Som.falar(k)

func arrumar(w: float, h: float, r: bool) -> void:
	Ui.por(voltar, 16, 14, 120, 48)
	Ui.por(titulo, 140, 14, w - 280, 48)
	var n := minis.size()
	var x := 0.0
	var y := 0.0
	if r:
		var s := minf(w - 200, h * 0.36)
		Ui.por(traco, (w - s) / 2, 84, s, s)
		y = 84 + s + 14
		x = 60
		Ui.por(som, x, y, 300, 110)
		Ui.por(ouvir, w - 220, y + 26, 160, 60)
		Ui.por(dica, x, y + 112, w - 120, 78)
		Ui.por(par, x, y + 188, w - 120, 60)
		Ui.por(ex_k, x, y + 272, w - 120, 58)
		Ui.por(ex_s, x, y + 328, w - 120, 36)
	else:
		var s := minf(430, h - 270)
		x = maxf(80, w / 2 - 520)
		Ui.por(traco, x, 84, s, s)
		x += s + 64
		var lw := minf(540, w - x - 40)
		Ui.por(som, x, 76, 300, 110)
		Ui.por(ouvir, x + 260, 104, 150, 58)
		Ui.por(dica, x, 190, lw, 76)
		Ui.por(par, x, 268, lw, 58)
		Ui.por(ex_k, x, 350, lw, 60)
		Ui.por(ex_s, x, 408, lw, 40)
	var col := mini(n, 8) if r else n
	var linhas := ceili(float(n) / col)
	var mw := minf(64, (w - 40.0) / col - 8)
	var mx := (w - col * (mw + 8) + 8) / 2
	var my := h - (190 + (linhas - 1) * 66 if r else 168)
	for m in n:
		Ui.por(minis[m], mx + (m % col) * (mw + 8), my + int(m / float(col)) * 66, mw, 58)
	Ui.por(ant, w / 2 - 250, h - (104 if r else 88), 240, 68)
	Ui.por(prox, w / 2 + 10, h - (104 if r else 88), 240, 68)

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed():
		return
	match e.keycode:
		KEY_RIGHT, KEY_SPACE, KEY_ENTER: _avancar()
		KEY_LEFT: _mostrar(i - 1)
		KEY_UP: traco.repetir()
		KEY_ESCAPE: _voltar()

func _draw() -> void:
	if ex_k:
		draw_line(ex_k.position + Vector2(0, -8), ex_k.position + Vector2(ex_k.size.x, -8), Color(Ui.cor.tinta, 0.35), 1.5)
