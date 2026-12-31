extends Control
## Troca de telas, papel de fundo e orientação da janela.

const TELAS := {
	"titulo": preload("res://telas/titulo.gd"), "mapa": preload("res://telas/mapa.gd"),
	"estudo": preload("res://telas/estudo.gd"), "luta": preload("res://telas/luta.gd"),
	"resultado": preload("res://telas/resultado.gd"), "pergaminho": preload("res://telas/pergaminho.gd"),
	"opcoes": preload("res://telas/opcoes.gd"),
}
var papel: ColorRect
var cortina: ColorRect
var tela: Tela
var trocando := false

func _ready() -> void:
	papel = ColorRect.new()
	papel.material = ShaderMaterial.new()
	papel.material.shader = load("res://scripts/papel.gdshader")
	papel.material.set_shader_parameter("textura", load("res://arte/papel.png"))
	papel.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(papel)
	cortina = ColorRect.new()
	cortina.material = ShaderMaterial.new()
	cortina.material.shader = load("res://scripts/transicao.gdshader")
	cortina.material.set_shader_parameter("ruido", Ui.ruido)
	cortina.material.set_shader_parameter("p", 0.0)
	cortina.z_index = 100
	cortina.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(cortina)
	get_window().size_changed.connect(_orientar)
	get_window().min_size = Vector2i(360, 360)
	_orientar()
	Ui.usar(Jogo.mundo)
	_abrir("titulo", {})

func _orientar() -> void:
	var w := get_window()
	var base := Vector2i(720, 1280) if w.size.y > w.size.x else Vector2i(1280, 720)
	if w.content_scale_size != base:
		w.content_scale_size = base

func ir(nome: String, dados := {}) -> void:
	if trocando:
		return
	trocando = true
	cortina.mouse_filter = MOUSE_FILTER_STOP
	cortina.material.set_shader_parameter("tinta", Color("0d1017"))
	Som.tocar("pincel")
	var t := create_tween()
	t.tween_property(cortina.material, "shader_parameter/p", 1.0, 0.28)
	t.tween_callback(_abrir.bind(nome, dados))
	t.tween_interval(0.05)
	t.tween_property(cortina.material, "shader_parameter/p", 0.0, 0.32)
	t.parallel().tween_callback(func():
		trocando = false
		cortina.mouse_filter = MOUSE_FILTER_IGNORE)

func _abrir(nome: String, dados: Dictionary) -> void:
	if tela:
		remove_child(tela)
		tela.queue_free()
	papel.material.set_shader_parameter("papel", Ui.cor.papel)
	papel.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	cortina.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tela = TELAS[nome].new()
	tela.principal = self
	tela.dados = dados
	add_child(tela)
	move_child(cortina, -1)

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e.keycode == KEY_F11:
		var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN)
