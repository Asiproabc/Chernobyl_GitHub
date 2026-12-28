extends Node2D
# Pulsa E mirando al agua para lanzar la caña y otra vez cuando pique

const MAPA = preload("res://codigo/mapa_utiles.gd")
const CANA = preload("res://recursos/personaje/cana.png")
const DIRECCIONES = {"abajo": Vector2.DOWN, "arriba": Vector2.UP, "izquierda": Vector2.LEFT, "derecha": Vector2.RIGHT}

var pescando := false
var picando := false
var tiempo := 0.0
var peces := 0
var boya := Vector2.ZERO
var lado := 1.0
var texto: Label
var tiempo_mensaje := 0.0


func _ready() -> void:
	var hud = get_tree().current_scene.get_node("HUD")
	texto = Label.new()
	texto.position = Vector2(16, 64)
	texto.add_theme_font_size_override("font_size", 28)
	texto.add_theme_constant_override("outline_size", 8)
	texto.add_theme_color_override("font_outline_color", Color.BLACK)
	hud.add_child(texto)


func _process(delta: float) -> void:
	var jugador: CharacterBody2D = get_parent()
	tiempo_mensaje -= delta
	if tiempo_mensaje <= 0.0 and not pescando:
		texto.text = ""

	if pescando:
		tiempo -= delta
		if jugador.velocity != Vector2.ZERO or jugador.vidas <= 0:
			terminar()
		elif tiempo <= 0.0:
			if picando:
				terminar("Se escapó")
			else:
				picando = true
				tiempo = 1.0
				avisar("¡Pica! Pulsa E")

	if Input.is_action_just_pressed("Pescar"):
		if pescando:
			if picando:
				peces += 1
				terminar("¡Has pescado un pez!")
			else:
				terminar()
		else:
			lanzar(jugador)

	queue_redraw()


func lanzar(jugador) -> void:
	var direccion: Vector2 = DIRECCIONES[jugador.ultima_direccion]
	var destino: Vector2 = jugador.global_position + direccion * 44

	if MAPA.es_agua(get_tree(), jugador.global_position) or not MAPA.es_agua(get_tree(), destino):
		avisar("Mira al agua desde la orilla")
		return

	boya = destino
	lado = -1.0 if direccion.x < 0 else 1.0
	pescando = true
	picando = false
	tiempo = randf_range(2.0, 4.0)
	avisar("Esperando...")


# Los mensajes desaparecen solos
func avisar(mensaje: String) -> void:
	texto.text = mensaje
	tiempo_mensaje = 3.0


func terminar(mensaje := "") -> void:
	pescando = false
	picando = false
	avisar(mensaje)


func _draw() -> void:
	if not pescando:
		return

	draw_set_transform(Vector2(lado * 6, -10), 0, Vector2(lado, 1))
	draw_texture(CANA, Vector2(-2, -14))
	draw_set_transform(Vector2.ZERO)

	var punta := Vector2(lado * 17, -22)
	var flotador := to_local(boya) + Vector2(0, sin(Time.get_ticks_msec() * (0.02 if picando else 0.004)) * 2)
	draw_line(punta, flotador, Color(1, 1, 1, 0.8), 0.5)
	draw_rect(Rect2(flotador - Vector2(2, 2), Vector2(4, 4)), Color.RED)
	if picando:
		draw_rect(Rect2(flotador + Vector2(-1, -14), Vector2(2, 6)), Color.YELLOW)
		draw_rect(Rect2(flotador + Vector2(-1, -6), Vector2(2, 2)), Color.YELLOW)
