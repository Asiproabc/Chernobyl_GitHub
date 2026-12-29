extends Sprite2D

const TEXTURA = preload("res://recursos/personaje/flecha.png")
const ALCANCE = 130.0

var direccion := Vector2.RIGHT
var recorrido := 0.0


func _ready() -> void:
	texture = TEXTURA
	rotation = direccion.angle()
	z_index = 5


func _physics_process(delta: float) -> void:
	var paso := 320.0 * delta
	global_position += direccion * paso
	recorrido += paso

	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if global_position.distance_to(enemigo.global_position + Vector2(0, -8)) < 14:
			# Las setas escondidas no frenan la flecha
			var antes: int = enemigo.vida.actual
			enemigo.recibir_golpe(2)
			if enemigo.vida.actual < antes:
				queue_free()
				return

	# Se desvanece al final de su alcance
	modulate.a = clampf((ALCANCE - recorrido) / 30.0, 0.0, 1.0)
	if recorrido >= ALCANCE:
		queue_free()
