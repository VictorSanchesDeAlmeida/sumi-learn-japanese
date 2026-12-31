extends Node
## Confere o conteúdo e simula batalhas. Rode com:
##   Godot --headless --path . res://testes/regras.tscn

func _ready() -> void:
	var J := Jogo
	J.gravar = false
	var falhas := 0
	for m in 2:
		var todos: Array = Kana.ate_fase(m, 11)
		if todos.size() != 71: falhas += 1; print("total errado ", todos.size())
		for k in todos:
			if Kana.romaji(k) == "" or not TracoKana.carregar().has(k) or Kana.dica(k) == "": falhas += 1; print("falta ", k)
			if Kana.exemplo(k) == "": print("sem exemplo: ", k)
		for f in 11:
			J.vistos = []
			var ps: Array = Kana.palavras_com(Kana.ate_fase(m, f)).filter(func(p): return Kana.da_fase(m, f).any(func(k): return k in p))
			print(Kana.NOMES_MUNDO[m], " fase ", f + 1, ": ", ps.size(), " palavras")
	for p in Kana.PALAVRAS:
		for c in p:
			if Kana.romaji(c) == "": falhas += 1; print("kana desconhecido em ", p)
	for prec in [0.95, 0.8, 0.6]:
		for m in 2:
			var linha := ""
			J.nivel = 1; J.xp = 0; J.dominio = {}; J.vistos = []; J.flores = {}
			for f in 12:
				var v := 0; var q := 0; var N := 30
				var guarda := [J.nivel, J.xp]
				for n in N:
					J.nivel = guarda[0]; J.xp = guarda[1]
					var b := Batalha.new(m, f)
					while true:
						var p := b.proxima_pergunta()
						q += 1
						var sons: Array = p.opcoes.map(func(c): return Kana.romaji(c))
						if p.opcoes.size() != 4 or p.correta < 0 or sons.count(Kana.romaji(p.kana)) != 1: falhas += 1; print("alternativas ruins ", p)
						b.responder(p.correta if randf() < prec else (p.correta + 1) % 4, 0.55)
						if b.vida < b.vida_max * 0.35: b.tomar_cha()
						if b.vida <= 0: break
						if b.tinta == 5 and b.vida_inimigo > 0:
							var w := b.montar_palavra()
							if not Array(w.palavra.split("")).all(func(c): return c in w.pecas): falhas += 1
							b.responder_palavra(w.palavra, randf() < prec)
						if b.vida_inimigo <= 0 and not b.proxima_onda():
							v += 1
							break
					b.concluir(b.vida > 0)
				linha += " %d%%/%d" % [100 * v / N, q / N]
			print("precisao ", prec, " mundo ", m, " vitorias/perguntas por fase:", linha, "  nivel ", J.nivel)
	# caminho sem fim: o desafio precisa continuar vencível e do mesmo tamanho
	for prec in [0.95, 0.8, 0.6]:
		J.nivel = 9; J.xp = 0; J.dominio = {}; J.pratica = {}
		var vit := {}; var perg := {}
		for f in range(12, 512):
			var nome: Dictionary = Kana.dados_fase(f)
			if nome != Kana.dados_fase(f): falhas += 1
			var b := Batalha.new(f % 2, f)
			var q := 0
			while true:
				var p := b.proxima_pergunta(); q += 1
				if p.opcoes.size() != 4 or p.opcoes.map(func(c): return Kana.romaji(c)).count(Kana.romaji(p.kana)) != 1: falhas += 1
				b.responder(p.correta if randf() < prec else (p.correta + 1) % 4, 0.5)
				if b.vida < b.vida_max * 0.35: b.tomar_cha()
				if b.vida <= 0: break
				if b.tinta == b.tinta_cheia and b.vida_inimigo > 0:
					b.responder_palavra(b.montar_palavra().palavra, randf() < prec)
				if b.vida_inimigo <= 0 and not b.proxima_onda(): break
			var faixa: int = (f - 12) / 100
			vit[faixa] = vit.get(faixa, 0) + int(b.vida > 0)
			perg[faixa] = perg.get(faixa, 0) + q / 100.0
			b.concluir(b.vida > 0)
			J.flores.erase("%d-%d" % [f % 2, f])
		print("sem fim, precisao ", prec, " vitorias% por 100 fases ", vit.values(), " perguntas ", perg.values().map(func(x): return roundi(x)), " nivel ", J.nivel)
	print("FALHAS: ", falhas)
	get_tree().quit(1 if falhas else 0)
