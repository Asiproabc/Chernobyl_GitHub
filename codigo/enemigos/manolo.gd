extends CharacterBody2D
# Mascota: sigue al personaje a todas partes

const NAVEGACION = preload("res://codigo/enemigos/navegacion.gd")

@export var velocidad := 55.0
@export var distancia_parada := 28.0
@export var distancia_salto := 260.0  # si se queda muy atrás, aparece a su lado

var ruta := PackedVector2Array()
var tiempo_ruta := 0.0
var andando := false

@onready var jugador: Node2D = get_node("../Personaje")


func _physics_process(delta):
	velocity = Vector2.ZERO
	var distancia := global_position.distance_to(jugador.global_position)

	if distancia > distancia_salto:
		global_position = jugador.global_position + Vector2(-14, 4)
		ruta.clear()
		return

	# Arranca al alejarse el jugador y para al llegar a su lado
	if distancia > distancia_parada + 8:
		andando = true
	elif distancia < distancia_parada:
		andando = false

	if andando:
		var direccion := siguiente_paso(delta)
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


# Camino hasta el jugador rodeando árboles y casas
func siguiente_paso(delta: float) -> Vector2:
	tiempo_ruta -= delta
	if tiempo_ruta <= 0.0 or ruta.is_empty():
		tiempo_ruta = 0.3
		var r = NAVEGACION.obtener(self, $ColisionCuerpo)
		ruta = r.get_point_path(NAVEGACION.casilla_libre(r, global_position), NAVEGACION.casilla_libre(r, jugador.global_position), true)

	while not ruta.is_empty() and global_position.distance_to(ruta[0]) < 5.0:
		ruta.remove_at(0)

	return global_position.direction_to(jugador.global_position if ruta.is_empty() else ruta[0])
