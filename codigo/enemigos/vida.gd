extends Node2D
# Vida de un enemigo, con su barra sobre la cabeza

const OCULTAR_A_LOS = 3.0
const DURACION_DESTELLO = 0.28
const DURACION_EMPUJE = 0.14
const FUERZA_EMPUJE = 240.0
const MAPA = preload("res://codigo/mapa_utiles.gd")

var maxima := 3
var actual := 3
var visible_durante := 0.0
var destello := 0.0
var giro := 0.0
var empuje := Vector2.ZERO
var queda_empuje := 0.0


func _init(puntos := 3) -> void:
	maxima = puntos
	actual = puntos
	z_index = 10


func golpear(danio: int) -> void:
	actual = max(actual - danio, 0)
	visible_durante = OCULTAR_A_LOS
	queue_redraw()

	var sprite: Sprite2D = get_parent().get_node("Sprite")
	sprite.modulate = Color.RED
	sprite.create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.4)

	var camara := get_viewport().get_camera_2d()
	if camara and camara.has_method("temblar"):
		camara.temblar(4.0 if actual == 0 else 2.5)
	destello = DURACION_DESTELLO
	giro = randf() * TAU

	# Retrocede alejándose del personaje
	var jugador: Node2D = get_parent().get_parent().get_node("Personaje")
	empuje = jugador.global_position.direction_to(get_parent().global_position)
	queda_empuje = DURACION_EMPUJE

	if actual == 0:
		morir()


func _physics_process(delta: float) -> void:
	if queda_empuje <= 0.0:
		return

	queda_empuje -= delta
	var enemigo: CharacterBody2D = get_parent()
	var paso := empuje * FUERZA_EMPUJE * maxf(queda_empuje, 0.0) / DURACION_EMPUJE * delta
	# Los del mar no salen del agua ni los de tierra entran en ella
	if MAPA.es_agua(get_tree(), enemigo.global_position + paso) == MAPA.es_agua(get_tree(), enemigo.global_position):
		enemigo.move_and_collide(paso)


func morir() -> void:
	var enemigo: CharacterBody2D = get_parent()
	enemigo.remove_from_group("enemigos")
	enemigo.set_physics_process(false)
	enemigo.get_node("ColisionCuerpo").set_deferred("disabled", true)
	if enemigo.has_node("Animaciones"):
		enemigo.get_node("Animaciones").pause()

	var final := enemigo.create_tween()
	final.tween_interval(0.35)
	final.tween_property(enemigo, "modulate:a", 0.0, 0.4)
	final.tween_callback(enemigo.queue_free)


func _process(delta: float) -> void:
	if destello > 0.0:
		destello -= delta
		queue_redraw()

	if visible_durante > 0.0:
		visible_durante -= delta
		if visible_durante <= 0.0:
			queue_redraw()


# Estallido de chispas que se abre desde el centro del enemigo
func dibujar_destello() -> void:
	var avance := 1.0 - destello / DURACION_DESTELLO
	var centro := Vector2(0, -9)
	for i in 8:
		var rumbo := Vector2.from_angle(giro + i * TAU / 8)
		var lejos := 7.0 + avance * 14.0 + (3.0 if i % 2 == 0 else 0.0)
		var largo := 7.0 * (1.0 - avance) + 1.5
		var desde := centro + rumbo * lejos
		var hasta := centro + rumbo * (lejos + largo)
		draw_line(desde, hasta, Color("1c1014"), 3.5)
		draw_line(desde, hasta, Color("ffe14a") if i % 2 == 0 else Color.WHITE, 1.8)
	if avance < 0.3:
		draw_circle(centro, 6.0 * (1.0 - avance), Color(1, 1, 1, 0.9))


func _draw() -> void:
	if destello > 0.0:
		dibujar_destello()

	if visible_durante <= 0.0:
		return

	draw_rect(Rect2(-11, -32, 22, 5), Color("1c1014"))
	draw_rect(Rect2(-10, -31, 20, 3), Color("55555c"))
	draw_rect(Rect2(-10, -31, ceil(20.0 * actual / maxima), 3), Color("e0313f"))
