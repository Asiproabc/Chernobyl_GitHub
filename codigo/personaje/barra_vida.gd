extends Node2D
# Barra de vida sobre la cabeza y otra grande fija arriba a la izquierda

const OCULTAR_A_LOS = 3.0

var visible_durante := 0.0
var vidas := 3
var grande: Control

@onready var jugador = get_parent()


func _ready() -> void:
	z_index = 10
	vidas = jugador.VIDAS_MAXIMAS
	jugador.vidas_cambiadas.connect(mostrar)

	grande = Control.new()
	grande.position = Vector2(16, 16)
	grande.mouse_filter = Control.MOUSE_FILTER_IGNORE  # no tapa los disparos
	grande.draw.connect(dibujar_grande)
	get_tree().current_scene.get_node("HUD").add_child(grande)


func mostrar(nuevas: int) -> void:
	vidas = nuevas
	visible_durante = OCULTAR_A_LOS
	queue_redraw()
	grande.queue_redraw()


# Un tramo por cada vida
func dibujar_grande() -> void:
	grande.draw_rect(Rect2(0, 0, 200, 32), Color("1c1014"))
	grande.draw_rect(Rect2(4, 4, 192, 24), Color("55555c"))
	var tramo: float = 192.0 / jugador.VIDAS_MAXIMAS
	grande.draw_rect(Rect2(4, 4, tramo * vidas, 24), Color("e0313f"))
	grande.draw_rect(Rect2(4, 4, tramo * vidas, 6), Color("ff6a72"))  # brillo
	for i in range(1, jugador.VIDAS_MAXIMAS):
		grande.draw_rect(Rect2(4 + tramo * i - 1, 4, 2, 24), Color("1c1014"))


func _process(delta: float) -> void:
	if visible_durante > 0.0:
		visible_durante -= delta
		if visible_durante <= 0.0:
			queue_redraw()


func _draw() -> void:
	if visible_durante <= 0.0:
		return

	draw_rect(Rect2(-11, -32, 22, 5), Color("1c1014"))
	draw_rect(Rect2(-10, -31, 20, 3), Color("55555c"))
	draw_rect(Rect2(-10, -31, ceil(20.0 * vidas / jugador.VIDAS_MAXIMAS), 3), Color("e0313f"))
