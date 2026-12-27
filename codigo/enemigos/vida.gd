extends Node2D
# Vida de un enemigo, con su barra sobre la cabeza

const OCULTAR_A_LOS = 3.0

var maxima := 3
var actual := 3
var visible_durante := 0.0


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

	if actual == 0:
		morir()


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
	if visible_durante > 0.0:
		visible_durante -= delta
		if visible_durante <= 0.0:
			queue_redraw()


func _draw() -> void:
	if visible_durante <= 0.0:
		return

	draw_rect(Rect2(-11, -32, 22, 5), Color("1c1014"))
	draw_rect(Rect2(-10, -31, 20, 3), Color("55555c"))
	draw_rect(Rect2(-10, -31, ceil(20.0 * actual / maxima), 3), Color("e0313f"))
