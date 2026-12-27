extends Node
# Solo funcionan y se dibujan los enemigos cercanos a la cámara

const NAVEGACION = preload("res://codigo/enemigos/navegacion.gd")
const MARGEN = 160.0
const INTERVALO = 0.2

var espera := 0.0


func _ready() -> void:
	# Calcula las rutas al cargar el nivel y no en plena persecución
	await get_tree().physics_frame
	await get_tree().physics_frame
	var seta := get_node_or_null("../Mundo/Seta1")
	if seta:
		NAVEGACION.obtener(seta, seta.get_node("ColisionCuerpo"))


func _process(delta: float) -> void:
	espera -= delta
	if espera > 0.0:
		return
	espera = INTERVALO

	var vista := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	vista = vista.grow(MARGEN)

	for nodo in get_node("../Mundo").get_children():
		if nodo.has_method("esta_siguiendo"):
			var cerca: bool = vista.has_point(nodo.global_position)
			if cerca != nodo.visible:
				nodo.visible = cerca
				nodo.process_mode = Node.PROCESS_MODE_INHERIT if cerca else Node.PROCESS_MODE_DISABLED
