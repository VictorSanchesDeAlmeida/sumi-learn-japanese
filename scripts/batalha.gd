class_name Batalha extends RefCounted
## Regras da batalha, sem nada de tela. Os turnos seguem: ataque, ataque, defesa.

const CICLO := ["ataque", "ataque", "defesa"]
const ONDAS := 3

var tinta_cheia := 5
var tipo := ""          # só nas fases do caminho sem fim
var info: Dictionary
var mundo: int
var fase: int
var onda := 0
var turno := 0
var vida: int
var vida_max: int
var vida_inimigo: int
var vida_inimigo_max: int
var combo := 0
var maior_combo := 0
var tinta := 0
var cha := 2
var acertos := 0
var erros := 0
var tropecos := {}     # kana errado -> quantas vezes
var novos: Array
var conhecidos: Array
var pergunta := {}
var _voltar := []      # [kana, em quantas perguntas ele volta]
var _ultimas := []

func _init(m: int, f: int) -> void:
	mundo = m
	fase = f
	info = Kana.dados_fase(f)
	tipo = info.get("tipo", "")
	novos = Kana.da_fase(m, f)
	conhecidos = Kana.ate_fase(m, f)
	match tipo:
		"revisao": novos = Jogo.mais_fracos(conhecidos, 10)
		"gemeos": novos = _gemeos()
		"palavras": tinta_cheia = 3
	if novos.is_empty():
		novos = conhecidos.duplicate()
	vida_max = Jogo.vida_maxima()
	vida = vida_max
	_chamar_inimigo()

func inimigo() -> String:
	return info.inimigos[onda]

func _gemeos() -> Array:
	var grupos := Kana.PARECIDOS.filter(func(g): return Kana.eh_katakana(g[0]) == (mundo == 1))
	grupos.shuffle()
	var r := []
	for g in grupos.slice(0, 5):
		for c in g:
			if c not in r:
				r.append(c)
	return r

## Segundos até o bônus de rapidez acabar. Cai aos poucos no caminho sem fim.
func tempo_limite(t: String) -> float:
	var s := 6.0 if t == "ataque" else 8.0
	if Kana.sem_fim(fase):
		s *= 1.0 - 0.3 * _avanco()
	return s * (0.5 if tipo == "relampago" else 1.0)

func _avanco() -> float:
	return 1.0 - exp(-(fase - 11) / 30.0)

## No caminho sem fim os inimigos acompanham o nível que se espera de quem chegou ali.
## Assim o desafio continua para sempre sem ficar impossível.
func _nivel_esperado() -> float:
	return sqrt(9.2 * (fase + 1))

func _escala_vida() -> float:
	if not Kana.sem_fim(fase):
		return 1.0 + 0.055 * fase
	return (1.0 + 0.06 * (_nivel_esperado() - 1.0)) * (1.05 + 0.3 * _avanco())

func _escala_dano() -> float:
	if not Kana.sem_fim(fase):
		return 1.0 + 0.05 * fase
	return (100.0 + 6.0 * (_nivel_esperado() - 1.0)) / 100.0 * (1.0 + 0.25 * _avanco())

func _chamar_inimigo() -> void:
	vida_inimigo_max = int(round((60 + onda * 10) * Kana.INIMIGOS[inimigo()].vida * _escala_vida()))
	vida_inimigo = vida_inimigo_max

func proxima_onda() -> bool:
	if onda + 1 >= ONDAS:
		return false
	onda += 1
	turno = 0
	_chamar_inimigo()
	return true

# ---------- perguntas ----------

func _sortear_kana() -> String:
	for e in _voltar:
		e[1] -= 1
	for e in _voltar:
		if e[1] <= 0 and e[0] not in _ultimas:
			_voltar.erase(e)
			return e[0]
	var base: Array = novos if randf() < 0.7 or conhecidos.size() == novos.size() else conhecidos
	var pesos := []
	var total := 0.0
	for k in base:
		var p := 0.0 if k in _ultimas else 1.0 + (Jogo.DOMINIO_MAX - int(Jogo.dominio.get(k, 0))) * 1.2
		pesos.append(p)
		total += p
	var r := randf() * total
	for i in base.size():
		r -= pesos[i]
		if r < 0.0 and pesos[i] > 0.0:
			return base[i]
	return base.filter(func(k): return k not in _ultimas).pick_random()

func _alternativas(k: String) -> Array:
	var r := [k]
	var sons := [Kana.romaji(k)]
	var fila := []
	if tipo == "gemeos" or int(Jogo.dominio.get(k, 0)) >= 2:
		var p := Kana.parecidos(k).filter(func(c): return c in conhecidos)
		p.shuffle()
		fila.append_array(p.slice(0, 3 if tipo == "gemeos" else 2))
	var a := novos.duplicate()
	a.shuffle()
	var b := conhecidos.duplicate()
	b.shuffle()
	fila.append_array(a)
	fila.append_array(b)
	for c in fila:
		if r.size() == 4:
			break
		# nunca duas alternativas com o mesmo som (じ e ぢ, por exemplo)
		if Kana.romaji(c) not in sons:
			r.append(c)
			sons.append(Kana.romaji(c))
	r.shuffle()
	return r

func proxima_pergunta() -> Dictionary:
	var k := _sortear_kana()
	_ultimas.append(k)
	if _ultimas.size() > 2:
		_ultimas.pop_front()
	var op := _alternativas(k)
	pergunta = {"tipo": CICLO[turno], "kana": k, "opcoes": op, "correta": op.find(k)}
	return pergunta

## rapidez vai de 0 (demorou) a 1 (na hora).
func responder(i: int, rapidez: float) -> Dictionary:
	var k: String = pergunta.kana
	var certo: bool = i == pergunta.correta
	var r := {"certo": certo, "tipo": pergunta.tipo, "dano": 0, "sofrido": 0, "marcada": pergunta.opcoes[i]}
	Jogo.registrar(k, certo)
	if certo:
		acertos += 1
		combo += 1
		maior_combo = maxi(maior_combo, combo)
		tinta = mini(tinta_cheia, tinta + 1)
		var forca := Jogo.ataque() * (1.0 + rapidez * (1.2 if tipo == "relampago" else 0.5) + mini(combo - 1, 10) * 0.05)
		if pergunta.tipo == "defesa":
			forca *= 0.4   # contra-ataque
		r.dano = _ferir(forca)
	else:
		erros += 1
		combo = 0
		tropecos[k] = tropecos.get(k, 0) + 1
		_voltar.append([k, randi_range(2, 3)])
		r.sofrido = int(round((14.0 if pergunta.tipo == "defesa" else 5.0) * _escala_dano()))
		vida = maxi(0, vida - r.sofrido)
	turno = (turno + 1) % CICLO.size()
	return r

func _ferir(f: float) -> int:
	var d := maxi(1, int(round(f * randf_range(0.94, 1.06))))
	vida_inimigo = maxi(0, vida_inimigo - d)
	return d

# ---------- golpe de palavra e chá ----------

func montar_palavra() -> Dictionary:
	var base := conhecidos.duplicate()
	for k in Jogo.vistos:
		if k not in base:
			base.append(k)
	var todas := Kana.palavras_com(base)
	var boas := todas.filter(func(p): return Array(p.split("")).any(func(c): return c in novos))
	var lista: Array = boas if not boas.is_empty() else todas
	var p := ""
	var sentido := ""
	if lista.is_empty():
		var s := novos.duplicate()
		s.shuffle()
		p = "".join(s.slice(0, 3))
		sentido = "Escreva a sequência"
	else:
		p = lista.pick_random()
		sentido = Kana.PALAVRAS[p]
	var pecas := Array(p.split(""))
	var extras := conhecidos.filter(func(c): return c not in pecas and Kana.romaji(c) not in pecas.map(func(x): return Kana.romaji(x)))
	extras.shuffle()
	pecas.append_array(extras.slice(0, 2))
	pecas.shuffle()
	tinta = 0
	return {"palavra": p, "sentido": sentido, "pecas": pecas}

func responder_palavra(p: String, certa: bool) -> int:
	for c in p:
		if certa:
			Jogo.registrar(c, true)
	if certa:
		return _ferir(Jogo.ataque() * (1.8 + 0.3 * p.length()))
	return 0

func tomar_cha() -> int:
	if cha <= 0 or vida >= vida_max:
		return 0
	cha -= 1
	var antes := vida
	vida = mini(vida_max, vida + int(vida_max * 0.4))
	return vida - antes

# ---------- fim ----------

func precisao() -> float:
	return float(acertos) / maxi(1, acertos + erros)

func concluir(venceu: bool) -> Dictionary:
	var f := 0
	if venceu:
		f = 3 if precisao() >= 0.9 else (2 if precisao() >= 0.75 else 1)
		var chave := "%d-%d" % [mundo, fase]
		Jogo.flores[chave] = maxi(f, Jogo.flores_de(mundo, fase))
	Jogo.ver(novos)
	var x := acertos * 8 + (50 if venceu else 0)
	var subiu := Jogo.ganhar_xp(x)
	Jogo.salvar()
	return {"venceu": venceu, "flores": f, "xp": x, "subiu": subiu, "precisao": precisao(),
		"combo": maior_combo, "tropecos": tropecos, "mundo": mundo, "fase": fase}
