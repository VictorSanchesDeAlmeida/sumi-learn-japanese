class_name Barra extends Control
## Barra de vida, de tinta ou de tempo.

var valor := 1.0:
	set(v):
		valor = v
		queue_redraw()
var atraso := 1.0:
	set(v):
		atraso = v
		queue_redraw()
var cor := "tinta"
var gomos := 0
var inverter := false

func ir(v: float) -> void:
	valor = v
	create_tween().tween_property(self, "atraso", v, 0.5).set_delay(0.25)

func _draw() -> void:
	var c: Color = Ui.cor[cor]
	if gomos > 0:
		var w := size.x / gomos
		for i in gomos:
			var r := Rect2(i * w + 2, 0, w - 4, size.y)
			if i < int(round(valor * gomos)):
				draw_rect(r, c)
			else:
				draw_rect(r.grow(-0.75), Color(c, 0.45), false, 1.5)
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(c, 0.16))
	for par in [[atraso, Color(Ui.cor.destaque, 0.55)], [valor, c]]:
		var w: float = size.x * clampf(par[0], 0, 1)
		draw_rect(Rect2(size.x - w if inverter else 0.0, 0, w, size.y), par[1])
