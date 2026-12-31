class_name Kana
## Todo o conteúdo de ensino fica aqui: fases, sons, dicas e palavras.
## Para mudar ou acrescentar conteúdo, basta editar as tabelas abaixo.

const NOMES_MUNDO := ["Hiragana", "Katakana"]

## Linhas da tabela: hiragana e a leitura de cada um (o katakana é calculado).
const LINHAS := {
	"a": ["あいうえお", "a i u e o"],
	"ka": ["かきくけこ", "ka ki ku ke ko"],
	"sa": ["さしすせそ", "sa shi su se so"],
	"ta": ["たちつてと", "ta chi tsu te to"],
	"na": ["なにぬねの", "na ni nu ne no"],
	"ha": ["はひふへほ", "ha hi fu he ho"],
	"ma": ["まみむめも", "ma mi mu me mo"],
	"ra": ["らりるれろ", "ra ri ru re ro"],
	"ya": ["やゆよ", "ya yu yo"],
	"wa": ["わをん", "wa wo n"],
	"ga": ["がぎぐげご", "ga gi gu ge go"],
	"za": ["ざじずぜぞ", "za ji zu ze zo"],
	"da": ["だぢづでど", "da ji zu de do"],
	"ba": ["ばびぶべぼ", "ba bi bu be bo"],
	"pa": ["ぱぴぷぺぽ", "pa pi pu pe po"],
}

const FASES := [
	{"nome": "Vale das Vogais", "linhas": ["a"], "inimigos": ["hitodama", "hitodama", "kasa"],
		"nota": "As cinco vogais são a base de tudo. Os outros kana são uma consoante somada a uma delas."},
	{"nome": "Ponte da Neblina", "linhas": ["ka"], "inimigos": ["hitodama", "kasa", "chochin"],
		"nota": "Agora o som de K se junta às vogais, sempre na ordem a, i, u, e, o."},
	{"nome": "Bosque de Bambu", "linhas": ["sa"], "inimigos": ["kasa", "hitodama", "kitsune"],
		"nota": "Uma surpresa nesta linha: não existe “si”. O som é “shi”, como o nosso “xi”."},
	{"nome": "Vila das Lanternas", "linhas": ["ta"], "inimigos": ["chochin", "chochin", "daruma"],
		"nota": "Duas exceções aqui: “chi” (tchi) e “tsu”."},
	{"nome": "Lago Quieto", "linhas": ["na"], "inimigos": ["hitodama", "kasa", "kitsune"],
		"nota": "Repare bem nas voltinhas do final: elas diferenciam vários kana desta linha."},
	{"nome": "Colina do Vento", "linhas": ["ha"], "inimigos": ["kasa", "chochin", "daruma"],
		"nota": "O H japonês é soprado, parecido com o nosso R no início de “rato”."},
	{"nome": "Praia dos Pinheiros", "linhas": ["ma"], "inimigos": ["hitodama", "kitsune", "oni"],
		"nota": "Sons iguais aos do português. Aproveite para firmar as fases anteriores."},
	{"nome": "Trilha das Raposas", "linhas": ["ra"], "inimigos": ["kitsune", "kitsune", "daruma"],
		"nota": "O R é sempre fraco, como em “caro”. Nunca como em “carro”."},
	{"nome": "Portal Vermelho", "linhas": ["ya", "wa"], "inimigos": ["chochin", "kitsune", "oni"],
		"nota": "Com estes seis você fecha a tabela básica."},
	{"nome": "Pagode dos Ecos", "linhas": ["ga", "za"], "inimigos": ["daruma", "kitsune", "oni"],
		"nota": "Dois risquinhos (゛) deixam o som vibrado: K vira G e S vira Z."},
	{"nome": "Desfiladeiro", "linhas": ["da", "ba", "pa"], "inimigos": ["kasa", "daruma", "oni"],
		"nota": "Com risquinhos (゛), T vira D e H vira B. Com a bolinha (゜), H vira P."},
	{"nome": "Ninho do Dragão", "linhas": [], "inimigos": ["kitsune", "oni", "ryu"],
		"nota": "Nada de novo por aqui: o dragão cobra tudo o que você aprendeu."},
]

## ---------- O caminho sem fim ----------
## Depois do dragão, as fases são criadas na hora, sempre iguais para o mesmo número.
## Os cinco tipos se revezam nesta ordem.
const TIPOS := [
	{"tipo": "revisao", "titulo": "Revisão", "nota": "Dez kana escolhidos para você: os que mais erra e os que não vê há mais tempo."},
	{"tipo": "gemeos", "titulo": "Kana gêmeos", "nota": "Só kana que se parecem, lado a lado nas alternativas. Repare nos detalhes."},
	{"tipo": "palavras", "titulo": "Chuva de palavras", "nota": "A tinta enche com 3 acertos em vez de 5. Escreva muitas palavras."},
	{"tipo": "relampago", "titulo": "Relâmpago", "nota": "O tempo corre em dobro, mas responder rápido causa muito mais dano."},
	{"tipo": "dragao", "titulo": "Dragão", "nota": "O dragão voltou, e mais forte. Todos os kana valem."},
]
const LUGARES := ["Vale", "Ponte", "Bosque", "Templo", "Lago", "Colina", "Trilha", "Portal", "Caverna", "Jardim", "Cachoeira", "Mirante"]
const DETALHES := ["das Corujas", "da Lua Cheia", "dos Vaga-lumes", "da Chuva Fina", "das Carpas", "do Trovão", "da Primeira Neve", "dos Crisântemos", "da Maré Baixa", "das Mil Pedras", "do Vento Norte", "dos Sinos"]

static func sem_fim(fase: int) -> bool:
	return fase >= FASES.size()

## Use sempre esta função em vez de FASES[i]: ela serve para qualquer número de fase.
static func dados_fase(fase: int) -> Dictionary:
	if not sem_fim(fase):
		return FASES[fase]
	var n := fase - FASES.size()
	var t: Dictionary = TIPOS[n % TIPOS.size()]
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 7919 * (fase + 1)
	var comuns := ["hitodama", "kasa", "chochin", "kitsune", "daruma"]
	var fortes := ["kitsune", "daruma", "oni"]
	var ini := [comuns[sorte.randi() % 5], comuns[sorte.randi() % 5], fortes[sorte.randi() % 3]]
	var nome: String = "%s %s" % [LUGARES[(n * 5) % 12], DETALHES[(n * 7 + int(n / 12.0)) % 12]]
	if t.tipo == "dragao":
		ini = [fortes[sorte.randi() % 3], "oni", "ryu"]
		nome = "Retorno do Dragão %d" % (int(n / 5.0) + 1)
	return {"nome": nome, "linhas": [], "inimigos": ini, "nota": t.nota, "tipo": t.tipo, "titulo": t.titulo}

const INIMIGOS := {
	"hitodama": {"nome": "Hitodama", "vida": 0.85, "sobre": "Chama que vaga à noite, dita alma de alguém."},
	"kasa": {"nome": "Kasa-obake", "vida": 1.0, "sobre": "Guarda-chuva velho que ganhou vida."},
	"chochin": {"nome": "Chōchin-obake", "vida": 1.05, "sobre": "Lanterna de papel que rasgou e virou boca."},
	"kitsune": {"nome": "Kitsune", "vida": 1.15, "sobre": "Raposa esperta. Quanto mais caudas, mais poder."},
	"daruma": {"nome": "Daruma", "vida": 1.25, "sobre": "Você pinta um olho ao fazer um pedido e o outro quando ele se realiza."},
	"oni": {"nome": "Oni", "vida": 1.4, "sobre": "Ogro das montanhas, com chifres e um porrete de ferro."},
	"ryu": {"nome": "Ryū", "vida": 2.1, "sobre": "O dragão que engoliu a tinta do mundo."},
}

## Como cada som se aproxima do português do Brasil.
const DICAS := {
	"a": "Como o “a” de “casa”.", "i": "Como o “i” de “vida”.", "u": "Como o “u” de “uva”, com os lábios mais soltos.",
	"e": "Como o “ê” de “você”.", "o": "Como o “ô” de “avô”.",
	"ka": "Como em “casa”.", "ki": "Como o “qui” de “quilo”.", "ku": "Como em “cubo”.", "ke": "Como o “quê”.", "ko": "Como em “coco”, com o “ô” fechado.",
	"sa": "Como em “sapo”.", "shi": "Como o “xi” de “xícara”.", "su": "Como em “suco”. No fim da palavra, o “u” quase some.", "se": "Como em “seda”.", "so": "Como em “sopa”.",
	"ta": "Como em “tatu”.", "chi": "Soa “tchi”, como o “ti” de “tia” em boa parte do Brasil.", "tsu": "Um “t” e um “s” juntos, como em “tsunami”.", "te": "“Tê”, sem virar “tchi”.", "to": "Como em “todo”.",
	"na": "Como em “nada”.", "ni": "Como em “ninho”.", "nu": "Como em “número”.", "ne": "Como em “nenê”.", "no": "Como em “novo”.",
	"ha": "H soprado, parecido com o “ra” de “rato”.", "hi": "H soprado, parecido com o “ri” de “rico”.", "fu": "Um sopro entre “fu” e “ru”, sem encostar os dentes no lábio.", "he": "H soprado, parecido com o “re” de “rede”.", "ho": "H soprado, parecido com o “ro” de “rosto”.",
	"ma": "Como em “mala”.", "mi": "Como em “milho”.", "mu": "Como em “mudo”.", "me": "Como em “mesa”.", "mo": "Como em “moço”.",
	"ra": "R fraco, como em “barato”.", "ri": "R fraco, como em “Maria”.", "ru": "R fraco, como em “Peru”.", "re": "R fraco, como em “parede”.", "ro": "R fraco, como em “caroço”.",
	"ya": "“Iá”, numa sílaba só.", "yu": "“Iú”, numa sílaba só.", "yo": "“Iô”, como em “ioiô”.",
	"wa": "Como o “ua” de “água”.", "wo": "Soa como “ô”. É uma partícula: marca o objeto da frase.", "n": "Um “n” sozinho, que vale uma batida inteira.",
	"ga": "Como em “gato”.", "gi": "Como em “guitarra”.", "gu": "Como em “gula”.", "ge": "Como em “gueixa”.", "go": "Como em “gota”.",
	"za": "Como em “zangado”.", "ji": "Soa “dji”, como o “di” de “dia” em boa parte do Brasil.", "zu": "Como em “azul”.", "ze": "“Zê”, com o “ê” fechado.", "zo": "“Zô”, com o “ô” fechado.",
	"da": "Como em “dado”.", "de": "“Dê”, sem virar “dji”.", "do": "Como em “doce”.",
	"ba": "Como em “bala”.", "bi": "Como em “bico”.", "bu": "Como em “bule”.", "be": "Como em “beco”.", "bo": "Como em “boca”.",
	"pa": "Como em “pato”.", "pi": "Como em “pipa”.", "pu": "Como em “pulo”.", "pe": "Como em “pera”.", "po": "Como em “poço”.",
}
const DICAS_ESPECIAIS := {"ぢ": "Mesmo som de じ, só que bem mais raro.", "づ": "Mesmo som de ず, só que bem mais raro.",
	"ヂ": "Mesmo som de ジ, só que bem mais raro.", "ヅ": "Mesmo som de ズ, só que bem mais raro.", "ヲ": "Soa como “ô”. Quase não aparece em textos de hoje."}

## Grupos que costumam ser confundidos; viram as alternativas mais difíceis.
const PARECIDOS := ["あお", "いりこ", "うつらち", "きさち", "けはほ", "こに", "るろ", "ねれわ", "ぬめあ", "まほも", "しつも", "たに", "すむ", "へく", "のめぬ", "ゆわ",
	"シツン", "ソンノ", "クワケタ", "アマム", "ウワフラ", "コユロ", "ヌスメ", "チテ", "ルレ", "ナメ", "ヲヨ", "セヤ", "エユ", "オホ", "ミシ", "ニコ", "ハヘ", "イト"]

const PALAVRAS := {
	"あい": "amor", "いえ": "casa", "うえ": "em cima", "あお": "azul",
	"かお": "rosto", "えき": "estação", "あき": "outono", "いけ": "lagoa", "あか": "vermelho", "かき": "caqui", "きく": "ouvir", "こえ": "voz", "かう": "comprar", "いく": "ir",
	"すし": "sushi", "さけ": "saquê", "かさ": "guarda-chuva", "しお": "sal", "あさ": "manhã", "いす": "cadeira", "うし": "vaca", "せかい": "mundo", "おかし": "doces", "すいか": "melancia", "あし": "pé",
	"つき": "lua", "くち": "boca", "たこ": "polvo", "うた": "canção", "した": "embaixo", "とけい": "relógio", "そと": "lado de fora", "つくえ": "escrivaninha", "あした": "amanhã", "おと": "som", "たかい": "alto", "くつ": "sapato", "ちかてつ": "metrô",
	"ねこ": "gato", "いぬ": "cachorro", "さかな": "peixe", "にく": "carne", "なつ": "verão", "おかね": "dinheiro", "なに": "o quê", "にし": "oeste", "きのこ": "cogumelo", "おなか": "barriga", "くに": "país",
	"はな": "flor", "ひと": "pessoa", "ほし": "estrela", "ふね": "barco", "はし": "hashi", "ほね": "osso", "へそ": "umbigo", "はこ": "caixa", "はい": "sim", "さいふ": "carteira",
	"うみ": "mar", "みみ": "orelha", "あめ": "chuva", "まち": "cidade", "むし": "inseto", "くも": "nuvem", "もも": "pêssego", "みせ": "loja", "なまえ": "nome", "かみ": "papel", "うま": "cavalo", "あたま": "cabeça", "こめ": "arroz cru",
	"とり": "pássaro", "さくら": "cerejeira", "そら": "céu", "はる": "primavera", "くるま": "carro", "いろ": "cor", "しろ": "branco", "くろ": "preto", "さる": "macaco", "ちから": "força", "りす": "esquilo", "れきし": "história", "ひる": "meio-dia",
	"やま": "montanha", "ゆき": "neve", "よる": "noite", "ほん": "livro", "わたし": "eu", "やさい": "verdura", "ふゆ": "inverno", "ゆめ": "sonho", "さようなら": "adeus", "へや": "quarto", "にほん": "Japão", "おんな": "mulher", "かわ": "rio", "かわいい": "fofo", "てんき": "clima", "せんせい": "professor",
	"かぎ": "chave", "みず": "água", "かぜ": "vento", "ありがとう": "obrigado", "えいが": "filme", "うさぎ": "coelho", "かぞく": "família", "ひざ": "joelho", "ちず": "mapa", "ねずみ": "rato", "にんじん": "cenoura", "ぞう": "elefante", "まんが": "mangá", "おにぎり": "bolinho de arroz", "めがね": "óculos", "ひげ": "barba",
	"たべもの": "comida", "ともだち": "amigo", "でんわ": "telefone", "みどり": "verde", "ぶた": "porco", "こども": "criança", "からだ": "corpo", "まど": "janela", "ゆび": "dedo", "てんぷら": "tempurá", "えんぴつ": "lápis", "かばん": "bolsa", "だいこん": "nabo", "くだもの": "fruta", "さんぽ": "passeio", "どうぶつ": "animal", "ことば": "palavra", "へび": "cobra", "かべ": "parede", "ごはん": "refeição",
	"ケア": "cuidado",
	"アイス": "sorvete", "スイス": "Suíça", "キス": "beijo", "ココア": "chocolate quente", "コアラ": "coala",
	"タイ": "Tailândia", "テスト": "prova", "ネクタイ": "gravata", "テニス": "tênis (esporte)", "ケニア": "Quênia",
	"ナイフ": "faca", "マスク": "máscara", "トマト": "tomate", "アニメ": "anime", "ハム": "presunto", "メモ": "anotação", "サメ": "tubarão",
	"カメラ": "câmera", "ホテル": "hotel", "アメリカ": "Estados Unidos", "ミルク": "leite", "クラス": "turma", "トイレ": "banheiro", "イタリア": "Itália", "ロシア": "Rússia", "タオル": "toalha",
	"ワイン": "vinho", "メロン": "melão", "レモン": "limão-siciliano", "ライオン": "leão", "ワニ": "jacaré", "インク": "tinta", "キウイ": "kiwi",
	"ラジオ": "rádio", "ガラス": "vidro", "ガス": "gás", "ゴム": "borracha", "ゴリラ": "gorila", "オレンジ": "laranja", "ゴルフ": "golfe", "ゼロ": "zero", "アジア": "Ásia", "ヨガ": "ioga",
	"テレビ": "televisão", "バナナ": "banana", "ピアノ": "piano", "ドア": "porta", "パン": "pão", "ペン": "caneta", "ブラジル": "Brasil", "カナダ": "Canadá", "ドイツ": "Alemanha", "インド": "Índia", "バス": "ônibus", "パンダ": "panda", "ズボン": "calça", "リボン": "fita", "ダンス": "dança", "サラダ": "salada", "ビデオ": "vídeo", "ピンク": "cor-de-rosa", "プリン": "pudim", "ベルト": "cinto", "ビル": "prédio",
	"エアコン": "ar-condicionado", "セロリ": "aipo", "ソロ": "solo", "チリ": "Chile", "チキン": "frango", "ヒント": "dica", "ヘリ": "helicóptero", "ヤギ": "cabra", "タイヤ": "pneu", "ユリ": "lírio",
	"グラム": "grama (peso)", "グラス": "taça", "トゲ": "espinho", "ピザ": "pizza", "アマゾン": "Amazônia", "ポスト": "caixa de correio", "ハワイ": "Havaí", "ハイエナ": "hiena", "ハノイ": "Hanói", "アテネ": "Atenas", "カニ": "caranguejo",
	"かんぱい": "saúde! (no brinde)", "ぺこぺこ": "faminto", "ぼうし": "chapéu", "とんぼ": "libélula",
}

static var _romaji := {}

static func _iniciar() -> void:
	for id in LINHAS:
		var sons: PackedStringArray = LINHAS[id][1].split(" ")
		for i in sons.size():
			var h: String = LINHAS[id][0][i]
			_romaji[h] = sons[i]
			_romaji[para_katakana(h)] = sons[i]

static func para_katakana(t: String) -> String:
	var r := ""
	for c in t:
		r += String.chr(c.unicode_at(0) + 0x60)
	return r

static func para_hiragana(c: String) -> String:
	return String.chr(c.unicode_at(0) - 0x60) if eh_katakana(c) else c

static func eh_katakana(c: String) -> bool:
	return c.unicode_at(0) >= 0x30A1

static func romaji(texto: String) -> String:
	if _romaji.is_empty():
		_iniciar()
	var r := ""
	for c in texto:
		r += _romaji.get(c, "")
	return r

static func dica(c: String) -> String:
	return DICAS_ESPECIAIS.get(c, DICAS[romaji(c)])

## Kana novos de uma fase.
static func da_fase(mundo: int, fase: int) -> Array:
	var r := []
	for l in dados_fase(fase).linhas:
		for c in LINHAS[l][0]:
			r.append(para_katakana(c) if mundo == 1 else c)
	return r

## Tudo o que já apareceu no mundo até a fase (inclusive).
static func ate_fase(mundo: int, fase: int) -> Array:
	var r := []
	for i in mini(fase + 1, FASES.size()):
		r.append_array(da_fase(mundo, i))
	return r

static func parecidos(c: String) -> Array:
	var r := []
	for g in PARECIDOS:
		if c in g:
			for o in g:
				if o != c and o not in r:
					r.append(o)
	return r

static func palavras_com(conhecidos: Array) -> Array:
	var r := []
	for p in PALAVRAS:
		if PALAVRAS[p] != "" and Array(p.split("")).all(func(c): return c in conhecidos):
			r.append(p)
	return r

## Uma palavra de exemplo que contenha o kana, de preferência curta.
static func exemplo(c: String) -> String:
	var melhor := ""
	for p in PALAVRAS:
		if PALAVRAS[p] != "" and c in p and (melhor == "" or p.length() < melhor.length()):
			melhor = p
	return melhor
