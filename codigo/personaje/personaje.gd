extends CharacterBody2D

signal vidas_cambiadas(vidas: int)

const VIDAS_MAXIMAS = 3

var vidas = VIDAS_MAXIMAS

const MAPA = preload("res://codigo/mapa_utiles.gd")

var speed = 60
var ultima_direccion = "abajo"
var estaba_moviendo = false

func _ready() -> void:
	# Empieza quieto en el primer fotograma, de frente
	$Animaciones.play("Andar_" + ultima_direccion)
	$Animaciones.seek(0.9, true)
	$Animaciones.pause()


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

	var nadando = MAPA.es_agua(get_tree(), global_position)
	velocity = velocity.normalized() * (speed * 0.65 if nadando else speed)
	move_and_slide()

	if nadando:
		# En el agua no deja de mover los brazos, aunque esté quieto
		$Animaciones.play("Nadar_" + ultima_direccion)
		estaba_moviendo = true

	elif velocity != Vector2.ZERO:
		# Al arrancar desde parado, el primer fotograma ya es un paso
		var arranca: bool = not $Animaciones.is_playing()
		$Animaciones.play("Andar_" + ultima_direccion)
		if arranca:
			$Animaciones.seek(0.0, true)
		estaba_moviendo = true

	elif estaba_moviendo:
		$Animaciones.play("Andar_" + ultima_direccion)
		$Animaciones.seek(0.9, true)
		$Animaciones.pause()
		estaba_moviendo = false


func recibir_danio() -> void:
	if vidas <= 0:
		return

	vidas -= 1
	$Camara.temblar(5.0) if has_node("Camara") else null
	vidas_cambiadas.emit(vidas)

	# Parpadeo rojo
	$Sprite.modulate = Color.RED
	create_tween().tween_property($Sprite, "modulate", Color.WHITE, 0.4)

	if vidas == 0:
		set_physics_process(false)
		$Animaciones.pause()
		await get_tree().create_timer(0.8).timeout
		get_tree().change_scene_to_file("res://escenas/interfaz/game_over.tscn")


func curar() -> void:
	vidas = mini(vidas + 1, VIDAS_MAXIMAS)
	vidas_cambiadas.emit(vidas)
	$Sprite.modulate = Color.GREEN
	create_tween().tween_property($Sprite, "modulate", Color.WHITE, 0.4)
