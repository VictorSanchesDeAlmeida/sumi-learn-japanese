class_name TracoKana extends Control
## Desenha um kana traço a traço, na ordem certa. Toque para repetir.

const VEL := 0.9  # larguras do quadro por segundo
static var _dados := {}
var _tracos := []
var _comp := []
var _t := 0.0

static func carregar() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string("res://dados/tracos.json"))
	return _dados

func mostrar(k: String) -> void:
	_tracos = []
	_comp = []
	for l in carregar()[k]:
		var p := PackedVector2Array()
		for i in range(0, l.size(), 2):
			p.append(Vector2(l[i], l[i + 1]))
		var d := 0.0
		for i in range(1, p.size()):
			d += p[i].distance_to(p[i - 1])
		_tracos.append(p)
		_comp.append(d)
	repetir()

func repetir() -> void:
	_t = -0.25
	set_process(true)

func quantos() -> int:
	return _tracos.size()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		repetir()

func _process(d: float) -> void:
	_t += d
	queue_redraw()
	var total := 0.0
	for c in _comp:
		total += c / VEL + 0.22
	if _t > total + 0.2:
		set_process(false)

func _draw() -> void:
	var s: float = minf(size.x, size.y)
	var o := (size - Vector2(s, s)) / 2
	var tinta: Color = Ui.cor.tinta
	draw_rect(Rect2(o, Vector2(s, s)), Ui.cor.folha)
	draw_rect(Rect2(o, Vector2(s, s)).grow(-1), Color(tinta, 0.8), false, 2.0)
	draw_dashed_line(o + Vector2(s / 2, 8), o + Vector2(s / 2, s - 8), Color(tinta, 0.22), 1.5, 8)
	draw_dashed_line(o + Vector2(8, s / 2), o + Vector2(s - 8, s / 2), Color(tinta, 0.22), 1.5, 8)
	for t in _tracos:
		_linha(t, 1.0, o, s, Color(tinta.lerp(Ui.cor.folha, 0.87), 1.0))
	var ini := 0.0
	for i in _tracos.size():
		var dur: float = _comp[i] / VEL
		var f := clampf((_t - ini) / dur, 0.0, 1.0)
		if f > 0.0:
			var ativo := f < 1.0
			_linha(_tracos[i], f, o, s, Ui.cor.destaque if ativo else tinta)
		ini += dur + 0.22
	# números na ponta de início de cada traço
	for i in _tracos.size():
		var t: PackedVector2Array = _tracos[i]
		var dir: Vector2 = (t[0] - t[1]).normalized()
		var p := (o + t[0] * s + dir * s * 0.062).clamp(o + Vector2(14, 18), o + Vector2(s - 14, s - 14))
		draw_string(Ui.kana_f, p + Vector2(-5, 6), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Ui.cor.destaque)

func _linha(t: PackedVector2Array, f: float, o: Vector2, s: float, c: Color) -> void:
	# muitos círculos suaves bem juntos: bordas lisas em qualquer placa de vídeo
	var n: float = (t.size() - 1) * f
	var base := s * 0.034
	var passo := 0.12
	var u := 0.0
	while u <= n:
		var i := mini(int(u), t.size() - 2)
		var p := o + t[i].lerp(t[i + 1], u - i) * s
		var fino := 1.0 - 0.45 * smoothstep(0.55, 1.0, u / (t.size() - 1))
		draw_circle(p, base * fino, c, true, -1, true)
		u += passo
