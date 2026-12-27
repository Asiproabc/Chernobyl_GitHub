extends Sprite2D

const TEXTURA = preload("res://recursos/personaje/flecha.png")

var direccion := Vector2.RIGHT
var recorrido := 0.0


func _ready() -> void:
	texture = TEXTURA
	rotation = direccion.angle()
	z_index = 5


func _physics_process(delta: float) -> void:
	var paso := 220.0 * delta
	global_position += direccion * paso
	recorrido += paso

	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if global_position.distance_to(enemigo.global_position + Vector2(0, -8)) < 11:
			# Las setas escondidas no frenan la flecha
			var antes: int = enemigo.vida.actual
			enemigo.recibir_golpe(1)
			if enemigo.vida.actual < antes:
				queue_free()
				return

	if recorrido > 240:
		queue_free()
