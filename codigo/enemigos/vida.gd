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

	var camara := get_viewport().get_camera_2d()
	if camara and camara.has_method("temblar"):
		camara.temblar(4.0 if actual == 0 else 2.5)
	chispas()

	if actual == 0:
		morir()


func chispas() -> void:
	var particulas := CPUParticles2D.new()
	particulas.position = Vector2(0, -10)
	particulas.one_shot = true
	particulas.explosiveness = 1.0
	particulas.amount = 12
	particulas.lifetime = 0.25
	particulas.spread = 180.0
	particulas.gravity = Vector2.ZERO
	particulas.initial_velocity_min = 50.0
	particulas.initial_velocity_max = 90.0
	particulas.scale_amount_min = 1.0
	particulas.scale_amount_max = 2.5
	particulas.color = Color("fff3a0")
	particulas.finished.connect(particulas.queue_free)
	add_child(particulas)
	particulas.emitting = true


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
