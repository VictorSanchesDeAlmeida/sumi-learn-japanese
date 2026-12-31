extends Tela

const ITENS := [["musica", "Música"], ["efeitos", "Efeitos sonoros"], ["voz", "Voz em japonês"], ["liberar", "Liberar todas as fases"]]
var titulo: Label
var linhas := []
var nota: Label
var voltar: Botao
var apagar: Botao
var cred: Label
var confirmar := false

func montar() -> void:
	titulo = Ui.texto(self, "Opções", 44)
	for it in ITENS:
		var l := Ui.texto(self, it[1], 26, "tinta", false, HORIZONTAL_ALIGNMENT_LEFT)
		var b := Ui.botao(self, "", "folha", func(): pass)
		b.pressed.connect(func():
			Jogo.opcoes[it[0]] = not Jogo.opcoes[it[0]]
			Jogo.salvar()
			Som.atualizar_musica()
			_pintar())
		linhas.append([l, b, it[0]])
	nota = Ui.texto(self, "" if Som.tem_voz() else "Este aparelho não tem voz em japonês. No Windows: Configurações, Hora e idioma, Fala, Adicionar vozes, Japonês. Depois, reabra o jogo.", 19, "suave", false, HORIZONTAL_ALIGNMENT_LEFT)
	apagar = Ui.botao(self, "Apagar progresso", "folha", _apagar)
	voltar = Ui.botao(self, "Voltar", "cheio", _voltar)
	cred = Ui.texto(self, "Ordem dos traços: KanjiVG, de Ulrich Apel (CC BY-SA 3.0). Fontes: Klee One e Yuji Boku (OFL).", 16, "suave")
	_pintar()

func _pintar() -> void:
	for l in linhas:
		var on: bool = Jogo.opcoes[l[2]]
		l[1].rotulo = "Ligado" if on else "Desligado"
		l[1].tipo = "cheio" if on else "folha"
		if l[2] == "voz" and not Som.tem_voz():
			l[1].disabled = true
			l[1].tipo = "folha"
			l[1].rotulo = "Indisponível"

func _apagar() -> void:
	if not confirmar:
		confirmar = true
		apagar.tipo = "cheio"
		apagar.cor_fundo = "destaque"
		apagar.rotulo = "Apagar tudo mesmo?"
		return
	Jogo.apagar()
	Ui.usar(0)
	principal.ir("titulo")

func _voltar() -> void:
	principal.ir(dados.get("volta", "titulo"))

func arrumar(w: float, h: float, _r: bool) -> void:
	var lw := minf(620, w - 60)
	var x := (w - lw) / 2
	var y := 100.0 if h < 800 else 220.0
	Ui.por(titulo, 0, y - 80, w, 60)
	for l in linhas:
		Ui.por(l[0], x, y, lw - 210, 56)
		Ui.por(l[1], x + lw - 190, y, 190, 56)
		y += 72
	Ui.por(nota, x, y, lw, 90)
	Ui.por(apagar, x, y + 100, (lw - 20) / 2, 64)
	Ui.por(voltar, x + (lw + 20) / 2, y + 100, (lw - 20) / 2, 64)
	Ui.por(cred, 30, h - 64, w - 60, 48)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and e.keycode == KEY_ESCAPE:
		_voltar()
