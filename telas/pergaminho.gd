extends Tela
## Tabela completa com o domínio de cada kana.

var voltar: Botao
var titulo: Label
var legenda: Label
var area: ScrollContainer
var grade: Control
var cel := []

func montar() -> void:
	voltar = Ui.botao(self, "Voltar", "leve", func(): principal.ir("mapa"))
	var todos := Kana.ate_fase(Jogo.mundo, Kana.FASES.size() - 1)
	var firmes := todos.filter(func(k): return int(Jogo.dominio.get(k, 0)) >= Jogo.DOMINIO_MAX).size()
	titulo = Ui.texto(self, "%s: %d de %d dominados" % [Kana.NOMES_MUNDO[Jogo.mundo], firmes, todos.size()], 28)
	legenda = Ui.texto(self, "Cada acerto enche a barra embaixo do kana; um erro tira dois pontos. Toque num kana para rever os traços.", 19, "suave")
	area = ScrollContainer.new()
	area.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(area)
	grade = Control.new()
	area.add_child(grade)
	for l in Kana.LINHAS:
		var ks := Array((Kana.LINHAS[l][0] as String).split(""))
		if Jogo.mundo == 1:
			ks = ks.map(func(c): return Kana.para_katakana(c))
		for c in ks.size():
			var k: String = ks[c]
			var b := Ui.botao(grade, k, "folha", func(): principal.ir("estudo", {"fase": 0, "lista": ks, "indice": c}))
			b.tam = 32
			b.sub = Kana.romaji(k)
			b.mouse_filter = MOUSE_FILTER_PASS
			var barra := Barra.new()
			barra.cor = "certo"
			barra.valor = float(Jogo.dominio.get(k, 0)) / Jogo.DOMINIO_MAX
			barra.atraso = 0
			barra.mouse_filter = MOUSE_FILTER_IGNORE
			grade.add_child(barra)
			if k not in Jogo.vistos:
				b.modulate.a = 0.55
			cel.append([b, barra, Kana.LINHAS.keys().find(l), c])

func arrumar(w: float, h: float, r: bool) -> void:
	Ui.por(voltar, 16, 14, 120, 48)
	Ui.por(titulo, 130, 14, w - 260, 48)
	Ui.por(legenda, 40, 62, w - 80, 56 if r else 32)
	var topo := 128.0 if r else 104.0
	Ui.por(area, 0, topo, w, h - topo - 12)
	# no computador, dois blocos lado a lado: básicos à esquerda, com sinais à direita
	var cw := 104.0 if r else 100.0
	var ch := 92.0 if r else maxf(60, (h - topo - 24) / 8 - 13)
	var ox := (w - 5 * (cw + 10)) / 2 if r else w / 2 - 5 * (cw + 10) - 20
	var alt := 0.0
	for c in cel:
		var lin: int = c[2]
		var x: float = ox + c[3] * (cw + 10)
		if not r and lin >= 8:
			x += 5 * (cw + 10) + 40
			lin -= 8
		var y := lin * (ch + (14 if r else 12)) + 4
		Ui.por(c[0], x, y, cw, ch)
		Ui.por(c[1], x, y + ch + 1, cw, 5)
		alt = maxf(alt, y + ch + 8)
	grade.custom_minimum_size = Vector2(w - 16, alt)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and e.keycode == KEY_ESCAPE:
		principal.ir("mapa")
