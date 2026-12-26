extends CharacterBody2D

@export var velocidad := 25.0

var jugador: Node2D = null


func _physics_process(_delta):
	velocity = Vector2.ZERO

	if jugador != null and global_position.distance_to(jugador.global_position) > 20:
		var direccion = global_position.direction_to(jugador.global_position)
		velocity = direccion * velocidad

		var mirando: String
		if abs(direccion.x) > abs(direccion.y):
			mirando = "Derecha" if direccion.x > 0 else "Izquierda"
		else:
			mirando = "Frente" if direccion.y > 0 else "Espalda"
		$AnimationPlayer.play("Andar_Manolo_" + mirando)
	else:
		$AnimationPlayer.pause()
		$Sprite2D.frame = int($Sprite2D.frame / 4) * 4

	move_and_slide()


func _on_activacion_area_entered(area: Area2D) -> void:
	if area.name == "Area_player":
		jugador = area.get_parent()


func _on_activacion_area_exited(area: Area2D) -> void:
	if area.name == "Area_player":
		jugador = null


func esta_siguiendo() -> bool:
	return jugador != null
