extends Node2D
# Barra de vida sobre la cabeza, como la de los enemigos

const OCULTAR_A_LOS = 3.0

var visible_durante := 0.0
var vidas := 3

@onready var jugador = get_parent()


func _ready() -> void:
	z_index = 10
	vidas = jugador.VIDAS_MAXIMAS
	jugador.vidas_cambiadas.connect(mostrar)


func mostrar(nuevas: int) -> void:
	vidas = nuevas
	visible_durante = OCULTAR_A_LOS
	queue_redraw()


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
