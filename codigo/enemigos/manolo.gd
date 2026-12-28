extends CharacterBody2D

@export var velocidad := 25.0

var jugador: Node2D = null

const VIDA = preload("res://codigo/enemigos/vida.gd")
var vida


func _ready() -> void:
	vida = VIDA.new(8)
	add_child(vida)
	add_to_group("enemigos")


func recibir_golpe(danio: int) -> void:
	vida.golpear(danio)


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
		$Animaciones.play("Andar_Manolo_" + mirando)
	else:
		$Animaciones.pause()
		$Sprite.frame = int($Sprite.frame / 4) * 4

	move_and_slide()


func _on_zona_deteccion_area_entered(area: Area2D) -> void:
	if area.name == "Hurtbox":
		jugador = area.get_parent()


func _on_zona_deteccion_area_exited(area: Area2D) -> void:
	if area.name == "Hurtbox":
		jugador = null


func esta_siguiendo() -> bool:
	return jugador != null
