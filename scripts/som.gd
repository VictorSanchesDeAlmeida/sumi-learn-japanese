extends Node
## Efeitos, música e voz japonesa do sistema (quando houver uma instalada).

var _tocadores: Array[AudioStreamPlayer] = []
var _musica: AudioStreamPlayer
var _voz := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_tocadores.append(p)
	_musica = AudioStreamPlayer.new()
	_musica.volume_db = -13.0
	add_child(_musica)
	var s: AudioStreamWAV = load("res://audio/musica.wav")
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = int(s.get_length() * s.mix_rate)
	_musica.stream = s
	if OS.get_name() != "Linux" and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		var vozes := DisplayServer.tts_get_voices_for_language("ja")
		if not vozes.is_empty():
			_voz = vozes[0]
	atualizar_musica()

func atualizar_musica() -> void:
	if Jogo.opcoes.musica and not _musica.playing:
		_musica.play()
	elif not Jogo.opcoes.musica:
		_musica.stop()

func tocar(nome: String) -> void:
	if not Jogo.opcoes.efeitos:
		return
	for p in _tocadores:
		if not p.playing:
			p.stream = load("res://audio/%s.wav" % nome)
			p.volume_db = -5.0
			p.play()
			return

func tem_voz() -> bool:
	return _voz != ""

func falar(texto: String, forcar := false) -> void:
	if _voz != "" and (Jogo.opcoes.voz or forcar):
		DisplayServer.tts_stop()
		# o sistema leria "は" isolado como "wa"; em katakana a leitura é sempre a da tabela
		DisplayServer.tts_speak(Kana.para_katakana(texto) if texto.length() == 1 and not Kana.eh_katakana(texto) else texto, _voz, 80, 1.0, 0.85)
