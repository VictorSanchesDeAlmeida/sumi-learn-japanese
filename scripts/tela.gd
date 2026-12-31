class_name Tela extends Control
## Base das telas. montar() cria as peças; arrumar() posiciona e roda de novo
## quando a janela muda de tamanho ou o celular gira.

var principal: Node
var dados := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	montar()
	resized.connect(_ajustar)
	_ajustar()

func _ajustar() -> void:
	if size.x > 0:
		arrumar(size.x, size.y, size.y > size.x)

func montar() -> void:
	pass

func arrumar(_w: float, _h: float, _retrato: bool) -> void:
	pass
