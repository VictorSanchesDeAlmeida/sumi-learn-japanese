extends Tela

var paisagem: TextureRect
var heroi: TextureRect
var nome: Label
var sub: Label
var jogar: Botao
var op: Botao
var sair: Botao

func montar() -> void:
	paisagem = Ui.imagem(self, "paisagem", 0.75)
	paisagem.stretch_mode = TextureRect.STRETCH_SCALE
	heroi = Ui.imagem(self, "heroi")
	nome = Ui.texto(self, "Sumi", 190, "tinta", true)
	sub = Ui.texto(self, "O dragão engoliu a tinta do mundo. Recupere os kana, um golpe de cada vez.", 26)
	jogar = Ui.botao(self, "Continuar" if Jogo.xp > 0 or Jogo.nivel > 1 else "Começar", "cheio", func(): principal.ir("mapa"))
	jogar.cor_fundo = "destaque"
	jogar.tam = 32
	op = Ui.botao(self, "Opções", "leve", func(): principal.ir("opcoes", {"volta": "titulo"}))
	sair = Ui.botao(self, "Sair", "leve", func(): get_tree().quit())
	sair.visible = not OS.has_feature("mobile") and not OS.has_feature("web")
	var t := create_tween().set_loops()
	t.tween_property(heroi, "scale", Vector2(1.0, 1.015), 1.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(heroi, "scale", Vector2.ONE, 1.6).set_trans(Tween.TRANS_SINE)

func arrumar(w: float, h: float, r: bool) -> void:
	if r:
		var a := h * 0.5
		Ui.por(paisagem, -a * 1.7, h - a, a * 3000 / 760, a)
		Ui.por(heroi, w / 2 - 260, h * 0.5, 520, 520)
		Ui.por(nome, 0, h * 0.05, w, 280)
		Ui.por(sub, 60, h * 0.05 + 255, w - 120, 110)
		Ui.por(jogar, w / 2 - 170, h * 0.05 + 385, 340, 84)
		Ui.por(op, w / 2 - 170, h - 90, 160, 56)
		Ui.por(sair, w / 2 + 10, h - 90, 160, 56)
	else:
		var a := h * 0.86
		Ui.por(paisagem, w - a * 3000 / 760, h - a, a * 3000 / 760, a)
		Ui.por(heroi, w * 0.07, h - 575, 540, 540)
		Ui.por(nome, w * 0.47, 8, w * 0.46, 280)
		Ui.por(sub, w * 0.49, 290, w * 0.42, 84)
		Ui.por(jogar, w * 0.70 - 170, 410, 340, 84)
		Ui.por(op, w * 0.70 - 160, 515, 150, 52)
		Ui.por(sair, w * 0.70 + 10, 515, 150, 52)
	if not sair.visible:
		op.position.x += 85
	heroi.pivot_offset = Vector2(heroi.size.x / 2, heroi.size.y * 0.92)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and e.keycode in [KEY_ENTER, KEY_SPACE]:
		principal.ir("mapa")
