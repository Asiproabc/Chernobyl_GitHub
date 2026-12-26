extends CharacterBody2D

signal vidas_cambiadas(vidas: int)

const VIDAS_MAXIMAS = 3

var vidas = VIDAS_MAXIMAS

var speed = 60
var ultima_direccion = "abajo"
var estaba_moviendo = false

func _physics_process(delta):
	velocity = Vector2.ZERO

	if Input.is_action_pressed("Andar_arriba"):
		velocity.y -= 1
		ultima_direccion = "arriba"

	if Input.is_action_pressed("Andar_abajo"):
		velocity.y += 1
		ultima_direccion = "abajo"

	if Input.is_action_pressed("Andar_izquierda"):
		velocity.x -= 1
		ultima_direccion = "izquierda"

	if Input.is_action_pressed("Andar_derecha"):
		velocity.x += 1
		ultima_direccion = "derecha"

	velocity = velocity.normalized() * speed
	move_and_slide()

	if velocity != Vector2.ZERO:
		$AnimationPlayer.play("Andar_" + ultima_direccion)
		estaba_moviendo = true

	else:
		if estaba_moviendo:
			$AnimationPlayer.play("Andar_" + ultima_direccion)
			$AnimationPlayer.seek(0.3, true)
			$AnimationPlayer.pause()
			estaba_moviendo = false


func recibir_danio() -> void:
	if vidas <= 0:
		return

	vidas -= 1
	vidas_cambiadas.emit(vidas)

	# Parpadeo rojo
	$Sprite2D.modulate = Color.RED
	create_tween().tween_property($Sprite2D, "modulate", Color.WHITE, 0.4)

	if vidas == 0:
		set_physics_process(false)
		$AnimationPlayer.pause()
		await get_tree().create_timer(0.8).timeout
		get_tree().change_scene_to_file("res://Scenes/game_over.tscn")
