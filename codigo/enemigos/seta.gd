
extends CharacterBody2D

@export var velocidad = 50

var jugador: Node2D = null
var estado = "idle"
var ultima_direccion = "Frente"
var idle_direccion = false

const NAVEGACION = preload("res://codigo/enemigos/navegacion.gd")

var ruta := PackedVector2Array()
var tiempo_ruta = 0.0

const VIDA = preload("res://codigo/enemigos/vida.gd")
var vida

const EXPLOSION = preload("res://recursos/enemigos/seta_explosion.png")

@export var distancia_explosion = 24.0


func _ready():
	vida = VIDA.new(6)
	add_child(vida)
	add_to_group("enemigos")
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
			var direccion = direccion_por_ruta(delta)
			velocity = direccion * (velocidad * 0.5)
		else:
			velocity = Vector2.ZERO

	actualizar_animacion()
	move_and_slide()


func actualizar_animacion():
	if velocity != Vector2.ZERO:
		idle_direccion = false

		var direccion = velocity

		if abs(direccion.x) > abs(direccion.y):
			ultima_direccion = "Derecha" if direccion.x > 0 else "Izquierda"
		else:
			ultima_direccion = "Frente" if direccion.y > 0 else "Espalda"

		var animacion = "Andar_seta_" + ultima_direccion

		if $Animaciones.current_animation != animacion or not $Animaciones.is_playing():
			$Animaciones.play(animacion)

	else:
		if jugador != null and global_position.distance_to(jugador.global_position) <= 20:
			actualizar_idle_direccion()
		else:
			actualizar_idle()


func actualizar_idle_direccion():
	if idle_direccion:
		return

	var animacion = "Andar_seta_" + ultima_direccion

	$Animaciones.play(animacion)
	$Animaciones.seek(0.3, true)
	$Animaciones.pause()

	idle_direccion = true


func actualizar_idle():
	idle_direccion = false
	$Animaciones.play("Idle_seta_desaparecer")
	$Animaciones.seek(1.9, true)
	$Animaciones.pause()


func _on_zona_deteccion_area_entered(area: Area2D) -> void:
	if estado == "explotando":
		return

	if area.name == "Hurtbox" and estado == "idle":
		jugador = area.get_parent()
		estado = "apareciendo"
		$Animaciones.play("Idle_seta_aparecer")


func _on_zona_deteccion_area_exited(area: Area2D) -> void:
	if estado == "explotando":
		return

	if area.name == "Hurtbox" and jugador == area.get_parent():
		jugador = null
		velocity = Vector2.ZERO
		estado = "desapareciendo"
		$Animaciones.play("Idle_seta_desaparecer")


func _on_animaciones_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Idle_seta_aparecer":
		estado = "andar"
		actualizar_idle()

	elif anim_name == "Idle_seta_desaparecer":
		estado = "idle"
		actualizar_idle()


# Escondida bajo tierra o explotando no se le puede dar
func recibir_golpe(danio: int) -> void:
	if estado == "andar" or estado == "apareciendo":
		vida.golpear(danio)
		if vida.actual == 0:
			estado = "explotando"


func explotar():
	estado = "explotando"
	remove_from_group("enemigos")
	velocity = Vector2.ZERO
	$Animaciones.stop()
	$ColisionCuerpo.set_deferred("disabled", true)
	jugador.recibir_danio()

	$Sprite.texture = EXPLOSION
	$Sprite.hframes = 6
	$Sprite.frame = 0

	var animacion = create_tween()
	for i in range(1, 6):
		animacion.tween_interval(0.1)
		animacion.tween_callback($Sprite.set_frame.bind(i))
	animacion.tween_interval(0.1)
	animacion.tween_callback(queue_free)


func esta_siguiendo() -> bool:
	return estado == "andar" and jugador != null


# Siguiente paso del camino más corto hasta el jugador, rodeando obstáculos
func direccion_por_ruta(delta) -> Vector2:
	tiempo_ruta -= delta

	if tiempo_ruta <= 0.0 or ruta.is_empty():
		tiempo_ruta = 0.25
		var r = NAVEGACION.obtener(self, $ColisionCuerpo)
		var origen = NAVEGACION.casilla_libre(r, global_position)
		var destino = NAVEGACION.casilla_libre(r, jugador.global_position)
		ruta = r.get_point_path(origen, destino, true)

		# No retroceder a la primera casilla si ya se ha pasado
		if ruta.size() > 1 and global_position.distance_to(ruta[1]) <= ruta[0].distance_to(ruta[1]):
			ruta.remove_at(0)

	while not ruta.is_empty() and global_position.distance_to(ruta[0]) < 2.0:
		ruta.remove_at(0)

	if ruta.is_empty():
		return global_position.direction_to(jugador.global_position)

	return global_position.direction_to(ruta[0])
