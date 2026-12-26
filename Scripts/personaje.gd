extends CharacterBody2D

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
