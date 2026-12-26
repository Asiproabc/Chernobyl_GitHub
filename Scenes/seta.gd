
extends CharacterBody2D

@export var velocidad = 50

var jugador: Node2D = null
var estado = "idle"
var ultima_direccion = "Frente"
var idle_direccion = false

const EXPLOSION = preload("res://Assets/Vidas/Explosion_seta.png")

@export var distancia_explosion = 24.0


func _ready():
	actualizar_idle()


func _physics_process(delta):
	if estado != "andar":
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if jugador != null:
		var distancia = global_position.distance_to(jugador.global_position)

		if distancia <= distancia_explosion:
			explotar()
			return

		if distancia > 20:
			var direccion = global_position.direction_to(jugador.global_position)
			velocity = direccion * (velocidad * 0.5)
		else:
			velocity = Vector2.ZERO

	actualizar_animacion()
	move_and_slide()


func actualizar_animacion():
	if velocity != Vector2.ZERO:
		idle_direccion = false

		var direccion = global_position.direction_to(jugador.global_position)

		if abs(direccion.x) > abs(direccion.y):
			ultima_direccion = "Derecha" if direccion.x > 0 else "Izquierda"
		else:
			ultima_direccion = "Frente" if direccion.y > 0 else "Espalda"

		var animacion = "Andar_seta_" + ultima_direccion

		if $AnimationPlayer.current_animation != animacion or not $AnimationPlayer.is_playing():
			$AnimationPlayer.play(animacion)

	else:
		if jugador != null and global_position.distance_to(jugador.global_position) <= 20:
			actualizar_idle_direccion()
		else:
			actualizar_idle()


func actualizar_idle_direccion():
	if idle_direccion:
		return

	var animacion = "Andar_seta_" + ultima_direccion

	$AnimationPlayer.play(animacion)
	$AnimationPlayer.seek(0.3, true)
	$AnimationPlayer.pause()

	idle_direccion = true


func actualizar_idle():
	idle_direccion = false
	$AnimationPlayer.play("Idle_seta_desaparecer")
	$AnimationPlayer.seek(1.9, true)
	$AnimationPlayer.pause()


func _on_activación_area_entered(area: Area2D) -> void:
	if estado == "explotando":
		return

	if area.name == "Area_player" and estado == "idle":
		jugador = area.get_parent()
		estado = "apareciendo"
		$AnimationPlayer.play("Idle_seta_aparecer")


func _on_activación_area_exited(area: Area2D) -> void:
	if estado == "explotando":
		return

	if area.name == "Area_player" and jugador == area.get_parent():
		jugador = null
		velocity = Vector2.ZERO
		estado = "desapareciendo"
		$AnimationPlayer.play("Idle_seta_desaparecer")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Idle_seta_aparecer":
		estado = "andar"
		actualizar_idle()

	elif anim_name == "Idle_seta_desaparecer":
		estado = "idle"
		actualizar_idle()


func explotar():
	estado = "explotando"
	velocity = Vector2.ZERO
	$AnimationPlayer.stop()
	$CollisionShape2D2.set_deferred("disabled", true)
	jugador.recibir_danio()

	$Sprite2D.texture = EXPLOSION
	$Sprite2D.hframes = 6
	$Sprite2D.frame = 0

	var animacion = create_tween()
	for i in range(1, 6):
		animacion.tween_interval(0.1)
		animacion.tween_callback($Sprite2D.set_frame.bind(i))
	animacion.tween_interval(0.1)
	animacion.tween_callback(queue_free)


func esta_siguiendo() -> bool:
	return estado == "andar" and jugador != null
