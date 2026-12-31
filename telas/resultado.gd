extends Tela

var titulo: Label
var flores: Control
var resumo: Label
var nivel: Label
var rever_t: Label
var rever: Label
var a: Botao
var b: Botao
var heroi: TextureRect
var mostradas := 0

func montar() -> void:
	var v: bool = dados.venceu
	heroi = Ui.imagem(self, "heroi", 0.95 if v else 0.35)
	titulo = Ui.texto(self, ("O dragão fugiu!" if Kana.dados_fase(dados.fase).inimigos[2] == "ryu" else "Tinta recuperada!") if v else "Sua tinta secou", 60, "tinta", true)
	flores = Control.new()
	flores.mouse_filter = MOUSE_FILTER_IGNORE
	flores.draw.connect(func():
		for i in 3:
			Ui.flor(flores, Vector2(60 + i * 110, 55), 46, i < mostradas, Ui.cor.destaque))
	add_child(flores)
	flores.visible = v
	resumo = Ui.texto(self, "%d%% de acerto, maior sequência %d, +%d XP" % [round(dados.precisao * 100), dados.combo, dados.xp], 25)
	nivel = Ui.texto(self, "Você subiu para o nível %d: mais vida e mais ataque." % Jogo.nivel if dados.subiu > 0 else "", 23, "certo")
	var t: Dictionary = dados.tropecos
	var ks := t.keys()
	ks.sort_custom(func(p, q): return t[p] > t[q])
	rever_t = Ui.texto(self, "Vale rever" if not ks.is_empty() else "Nenhum tropeço. Impecável!", 21, "suave")
	rever = Ui.texto(self, "   ".join(ks.slice(0, 5).map(func(k): return "%s %s" % [k, Kana.romaji(k)])), 38)
	a = Ui.botao(self, "Mapa" if v else "Voltar ao mapa", "folha", func(): principal.ir("mapa", {"fase": dados.fase}))
	b = Ui.botao(self, "Próxima fase" if v else "Lutar de novo", "cheio", _seguir)
	b.cor_fundo = "destaque"
	Som.tocar("vitoria" if v else "derrota")
	if v:
		var tw := create_tween()
		tw.tween_interval(0.5)
		for i in int(dados.flores):
			tw.tween_callback(func():
				mostradas += 1
				Som.tocar("acerto%d" % (2 + i * 2))
				flores.queue_redraw())
			tw.tween_interval(0.35)

func _seguir() -> void:
	if dados.venceu:
		var prox: int = dados.fase + 1
		if Kana.da_fase(dados.mundo, prox).is_empty():
			principal.ir("luta", {"fase": prox})
		else:
			principal.ir("estudo", {"fase": prox})
	else:
		principal.ir("luta", {"fase": dados.fase})

func arrumar(w: float, h: float, r: bool) -> void:
	var cx := w / 2 if r else w * 0.64
	var lw := minf(w - 60, 660)
	var y := h * 0.36 if r else h * 0.09
	heroi.size = Vector2(400, 400) if r else Vector2(480, 480)
	heroi.position = Vector2(w / 2 - 200, 40) if r else Vector2(w * 0.03, h * 0.5 - 250)
	Ui.por(titulo, cx - lw / 2, y, lw, 90)
	Ui.por(flores, cx - 170, y + 100, 340, 110)
	Ui.por(resumo, cx - lw / 2, y + 222, lw, 40)
	Ui.por(nivel, cx - lw / 2, y + 264, lw, 36)
	Ui.por(rever_t, cx - lw / 2, y + 322, lw, 32)
	Ui.por(rever, cx - lw / 2, y + 354, lw, 60)
	Ui.por(a, cx - 270, y + 450, 260, 74)
	Ui.por(b, cx + 10, y + 450, 260, 74)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and e.keycode in [KEY_ENTER, KEY_SPACE]:
		_seguir()
	elif e.is_pressed() and e.keycode == KEY_ESCAPE:
		principal.ir("mapa", {"fase": dados.fase})
