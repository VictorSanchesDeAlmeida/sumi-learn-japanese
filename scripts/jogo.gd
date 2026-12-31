extends Node
## Progresso do jogador: nível, domínio de cada kana, fases vencidas e opções.

const ARQUIVO := "user://progresso.json"
const DOMINIO_MAX := 5

var nivel := 1
var xp := 0
var dominio := {}      # kana -> 0 a 5
var vistos := []       # kana já estudados
var pratica := {}      # kana -> número do último treino (para achar os esquecidos)
var flores := {}       # "mundo-fase" -> 1 a 3
var opcoes := {"musica": true, "efeitos": true, "voz": true, "liberar": false}
var mundo := 0
var gravar := true

func _ready() -> void:
	carregar()

func xp_para_subir() -> int:
	return 100 + 50 * (nivel - 1)

func vida_maxima() -> int:
	return 100 + (nivel - 1) * 6

func ataque() -> float:
	return 10.0 * (1.0 + 0.06 * (nivel - 1))

## Soma experiência e devolve quantos níveis subiu.
func ganhar_xp(q: int) -> int:
	xp += q
	var subiu := 0
	while xp >= xp_para_subir():
		xp -= xp_para_subir()
		nivel += 1
		subiu += 1
	return subiu

func registrar(k: String, certo: bool) -> void:
	var d := int(dominio.get(k, 0))
	pratica[k] = int(pratica.values().max() if not pratica.is_empty() else 0) + 1
	dominio[k] = clampi(d + 1 if certo else d - 2, 0, DOMINIO_MAX)

func ver(kana: Array) -> void:
	for k in kana:
		if k not in vistos:
			vistos.append(k)

func flores_de(m: int, f: int) -> int:
	return int(flores.get("%d-%d" % [m, f], 0))

func liberada(m: int, f: int) -> bool:
	if opcoes.liberar and f <= Kana.FASES.size():
		return true
	if f == 0:
		return m == 0 or flores_de(0, 4) > 0
	return flores_de(m, f - 1) > 0

func proxima_fase(m: int) -> int:
	var i := 0
	while flores_de(m, i) > 0:
		i += 1
	return i if liberada(m, i) else 0

## Os kana que mais precisam de treino: pouco domínio primeiro, depois os vistos há mais tempo.
func mais_fracos(lista: Array, quantos: int) -> Array:
	var r := lista.duplicate()
	r.shuffle()
	r.sort_custom(func(a, b):
		var da := int(dominio.get(a, 0))
		var db := int(dominio.get(b, 0))
		return da < db if da != db else int(pratica.get(a, 0)) < int(pratica.get(b, 0)))
	return r.slice(0, quantos)

func salvar() -> void:
	if not gravar:
		return
	var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"versao": 1, "nivel": nivel, "xp": xp, "dominio": dominio, "pratica": pratica,
			"vistos": vistos, "flores": flores, "opcoes": opcoes, "mundo": mundo}))

func carregar() -> void:
	if not FileAccess.file_exists(ARQUIVO):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if not d is Dictionary:
		return
	nivel = maxi(1, int(d.get("nivel", 1)))
	xp = int(d.get("xp", 0))
	dominio = d.get("dominio", {})
	pratica = d.get("pratica", {})
	vistos = d.get("vistos", [])
	flores = d.get("flores", {})
	mundo = int(d.get("mundo", 0))
	for k in d.get("opcoes", {}):
		opcoes[k] = d.opcoes[k]

func apagar() -> void:
	nivel = 1
	xp = 0
	dominio = {}
	pratica = {}
	vistos = []
	flores = {}
	mundo = 0
	salvar()
