extends Sprite2D

const TEXTURA = preload("res://recursos/personaje/flecha.png")
const ALCANCE = 130.0
const SEGUNDOS_EN_EL_SUELO = 30.0
const DISTANCIA_RECOGER = 18.0
const ALTURA_VUELO = 10.0

var direccion := Vector2.RIGHT
var recorrido := 0.0
var en_el_suelo := false
var queda := SEGUNDOS_EN_EL_SUELO


func _ready() -> void:
	texture = TEXTURA
	rotation = direccion.angle()
	z_index = 5


func _physics_process(delta: float) -> void:
	if en_el_suelo:
		esperar_en_el_suelo(delta)
		return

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

	if recorrido >= ALCANCE:
		caer()


# No ha dado a nada: se queda en el suelo para recogerla
func caer() -> void:
	en_el_suelo = true
	z_index = 0
	# El dibujo se queda exactamente donde acaba; solo se baja 10 px el punto
	# de apoyo (para recogerla y para saber qué la tapa)
	global_position.y += ALTURA_VUELO
	offset = Vector2(0, -ALTURA_VUELO).rotated(-rotation)
	global_position = global_position.clamp(Vector2(52, 52), Vector2(2508, 1356))
	# Que no quede dentro de una casa, donde no se podría coger
	for casa in get_tree().get_nodes_in_group("casas"):
		if Rect2(casa.global_position + Vector2(-44, -56), Vector2(88, 56)).has_point(global_position):
			global_position.y = casa.global_position.y + 6


func esperar_en_el_suelo(delta: float) -> void:
	queda -= delta
	# Parpadea cuando está a punto de desaparecer
	modulate.a = 0.3 if queda < 6.0 and fmod(queda, 0.4) < 0.2 else 1.0

	var jugador: Node2D = get_tree().current_scene.get_node("Mundo/Personaje")
	if global_position.distance_to(jugador.global_position) < DISTANCIA_RECOGER:
		jugador.get_node("Armas").flechas += 1
		queue_free()
	elif queda <= 0.0:
		queue_free()
