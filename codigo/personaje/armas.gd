extends Node2D
# Clic izquierdo o Espacio: usar. 1, 2, 3 o Q: cambiar. A: recoger bayas

const FLECHA = preload("res://codigo/personaje/flecha.gd")
const INVENTARIO = preload("res://codigo/interfaz/inventario.gd")
const ICONOS = [
	preload("res://recursos/personaje/espada.png"),
	preload("res://recursos/personaje/arco.png"),
	preload("res://recursos/personaje/hacha.png"),
]
const ESPADA = 0
const ARCO = 1
const HACHA = 2
const ALTURA = Vector2(0, -10)

var arma := ESPADA
var espera := 0.0
var golpe := 0.0
var apuntado := Vector2.DOWN


func _ready() -> void:
	var inventario = INVENTARIO.new()
	inventario.armas = self
	get_tree().current_scene.get_node("HUD").add_child(inventario)


func elegir(nueva: int) -> void:
	arma = nueva


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1: elegir(ESPADA)
			KEY_2: elegir(ARCO)
			KEY_3: elegir(HACHA)
			KEY_Q: elegir((arma + 1) % ICONOS.size())
			KEY_A: recursos().recoger(get_parent().global_position, direccion_mirada())
			KEY_SPACE: atacar(direccion_mirada())
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var raton: Vector2 = get_canvas_transform().affine_inverse() * event.position
		atacar((raton - global_position - ALTURA).normalized())


func recursos() -> Node:
	return get_tree().current_scene.get_node("Recursos")


func direccion_mirada() -> Vector2:
	return {"abajo": Vector2.DOWN, "arriba": Vector2.UP, "izquierda": Vector2.LEFT, "derecha": Vector2.RIGHT}[get_parent().ultima_direccion]


func atacar(direccion: Vector2) -> void:
	var jugador = get_parent()
	if espera > 0.0 or jugador.vidas <= 0:
		return

	if jugador.get_node("Pesca").pescando:
		jugador.get_node("Pesca").terminar()

	apuntado = direccion
	if abs(direccion.x) > abs(direccion.y):
		jugador.ultima_direccion = "derecha" if direccion.x > 0 else "izquierda"
	else:
		jugador.ultima_direccion = "abajo" if direccion.y > 0 else "arriba"
	jugador.estaba_moviendo = true

	if arma == ESPADA:
		espera = 0.35
		golpe = 0.2
		for enemigo in get_tree().get_nodes_in_group("enemigos"):
			var hacia: Vector2 = enemigo.global_position - jugador.global_position
			if hacia.length() < 34 and (hacia.length() < 12 or abs(direccion.angle_to(hacia)) < deg_to_rad(75)):
				enemigo.recibir_golpe(2)
	elif arma == HACHA:
		espera = 0.45
		golpe = 0.2
		recursos().talar(jugador.global_position, direccion)
		for enemigo in get_tree().get_nodes_in_group("enemigos"):
			var hacia: Vector2 = enemigo.global_position - jugador.global_position
			if hacia.length() < 28 and abs(direccion.angle_to(hacia)) < deg_to_rad(60):
				enemigo.recibir_golpe(1)
	else:
		espera = 0.5
		var flecha = FLECHA.new()
		flecha.direccion = direccion
		jugador.get_parent().add_child(flecha)
		flecha.global_position = global_position + ALTURA + direccion * 8


func _process(delta: float) -> void:
	espera -= delta
	golpe -= delta
	queue_redraw()


func _draw() -> void:
	if arma == ARCO:
		# El arco sigue al ratón
		var hacia := (get_local_mouse_position() - ALTURA).normalized()
		draw_set_transform(ALTURA + hacia * 9, hacia.angle())
		draw_texture(ICONOS[ARCO], Vector2(-8, -8))
		# Puntos de mira
		draw_set_transform(Vector2.ZERO)
		for i in range(1, 6):
			draw_rect(Rect2(ALTURA + hacia * (14 + i * 9) - Vector2(0.5, 0.5), Vector2(1.5, 1.5)), Color(1, 1, 1, 0.7))
	elif golpe > 0.0:
		var avance := 1.0 - golpe / 0.2
		var angulo: float = apuntado.angle() + lerpf(-1.3, 1.3, avance)
		draw_arc(ALTURA, 20, apuntado.angle() - 1.3, angulo, 12, Color(1, 1, 1, 0.8), 3)
		# Los dibujos de espada y hacha apuntan en diagonal (-45 grados)
		draw_set_transform(ALTURA + Vector2.from_angle(angulo) * 14, angulo + PI / 4)
		draw_texture(ICONOS[arma], Vector2(-8, -8))
