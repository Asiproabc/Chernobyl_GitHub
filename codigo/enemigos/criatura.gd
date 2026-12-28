extends CharacterBody2D
# Enemigos de la playa y del mar: persiguen y muerden

const NAVEGACION = preload("res://codigo/enemigos/navegacion.gd")
const MAPA = preload("res://codigo/mapa_utiles.gd")

const VIDA = preload("res://codigo/enemigos/vida.gd")

@export var acuatico := false
@export var velocidad := 32.0
@export var vision := 130.0

var siguiendo := false
var espera := 0.0
var tiempo := 0.0
var tiempo_ruta := 0.0
var ruta := PackedVector2Array()
var vida


func _ready() -> void:
	vida = VIDA.new(4 if acuatico else 6)
	add_child(vida)
	add_to_group("enemigos")


func recibir_golpe(danio: int) -> void:
	vida.golpear(danio)


func _physics_process(delta):
	tiempo += delta
	espera -= delta
	$Sprite.frame = int(tiempo * 6) % 4
	velocity = Vector2.ZERO

	var jugador: Node2D = get_parent().get_node("Personaje")
	var distancia := global_position.distance_to(jugador.global_position)
	# Los del mar solo atacan en el agua; los de la playa, solo fuera
	siguiendo = distancia < vision and MAPA.es_agua(get_tree(), jugador.global_position) == acuatico

	if siguiendo and espera <= 0.0:
		if distancia < 16.0:
			espera = 2.0
			jugador.recibir_danio()
		else:
			var direccion := siguiente_paso(jugador.global_position, delta)
			if MAPA.es_agua(get_tree(), global_position + direccion * 6) == acuatico:
				velocity = direccion * velocidad
				$Sprite.flip_h = direccion.x < 0

	move_and_slide()


func siguiente_paso(destino: Vector2, delta: float) -> Vector2:
	tiempo_ruta -= delta
	if tiempo_ruta <= 0.0:
		tiempo_ruta = 0.3
		var r = NAVEGACION.obtener(self, $ColisionCuerpo)
		ruta = r.get_point_path(NAVEGACION.casilla_libre(r, global_position), NAVEGACION.casilla_libre(r, destino), true)

	while not ruta.is_empty() and global_position.distance_to(ruta[0]) < 5.0:
		ruta.remove_at(0)

	return global_position.direction_to(destino if ruta.is_empty() else ruta[0])


func esta_siguiendo() -> bool:
	return siguiendo
