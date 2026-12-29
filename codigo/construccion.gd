extends Node2D
# Colocar casas: C para elegir sitio, clic o Espacio para construir

const CASA = preload("res://recursos/mapa/casa.png")
const COSTE = 10              # madera
const HUECO = Vector2i(3, 2)  # casillas que ocupa

var colocando := false
var celda := Vector2i.ZERO    # esquina superior izquierda
var aviso: Label

@onready var recursos = get_parent()
@onready var jugador: CharacterBody2D = get_node("../../Mundo/Personaje")


func _ready() -> void:
	z_index = 20
	add_to_group("constructor")
	aviso = Label.new()
	aviso.position = Vector2(16, 108)
	aviso.add_theme_font_size_override("font_size", 24)
	aviso.add_theme_constant_override("outline_size", 8)
	aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	get_node("../../HUD").add_child(aviso)


func alternar() -> void:
	if colocando:
		terminar()
	elif recursos.madera < COSTE:
		aviso.text = "Necesitas %d de madera" % COSTE
		get_tree().create_timer(2.0).timeout.connect(func(): if not colocando: aviso.text = "")
	else:
		colocando = true
		aviso.text = "Clic o Espacio: construir   C o Esc: cancelar"


func terminar() -> void:
	colocando = false
	aviso.text = ""
	queue_redraw()


# Tiene preferencia sobre las armas mientras se está colocando
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_C:
			alternar()
		elif colocando and event.physical_keycode == KEY_ESCAPE:
			terminar()
		elif colocando and event.physical_keycode == KEY_SPACE:
			construir()
		else:
			return
		get_viewport().set_input_as_handled()
	elif colocando and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		construir()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if not colocando:
		return
	# La casa se coloca delante del personaje
	var suelo: TileMapLayer = recursos.suelo
	var pies := suelo.local_to_map(suelo.to_local(jugador.global_position))
	celda = pies + {
		"arriba": Vector2i(-1, -3), "abajo": Vector2i(-1, 1),
		"izquierda": Vector2i(-4, -1), "derecha": Vector2i(2, -1),
	}[jugador.ultima_direccion]
	queue_redraw()


func casillas() -> Array:
	var lista := []
	for x in HUECO.x:
		for y in HUECO.y:
			lista.append(celda + Vector2i(x, y))
	return lista


# En hierba o arena, sin nada encima (salvo flores) ni nadie en medio
func se_puede() -> bool:
	var suelo: TileMapLayer = recursos.suelo
	for c in casillas():
		if suelo.get_cell_source_id(c) not in [0, 1, 3] or recursos.ocupadas.has(c) or recursos.cultivos.has(c):
			return false
		if recursos.capa.get_cell_source_id(c) != -1 and not recursos.es_flor(c):
			return false
	var zona := Rect2(Vector2(celda * 32), Vector2(HUECO * 32)).grow(4)
	for nodo in jugador.get_parent().get_children():
		if (nodo == jugador or nodo.is_in_group("enemigos")) and zona.has_point(nodo.global_position):
			return false
	return true


# Punto de apoyo: centro del borde inferior del hueco
func base() -> Vector2:
	return Vector2(celda * 32) + Vector2(HUECO.x * 16, HUECO.y * 32)


func construir() -> void:
	if not se_puede() or recursos.madera < COSTE:
		return

	recursos.madera -= COSTE
	for c in casillas():
		if recursos.es_flor(c):
			recursos.despejar(c)
		recursos.ocupadas[c] = true

	var casa := StaticBody2D.new()
	casa.position = base()
	casa.add_to_group("casas")
	var dibujo := Sprite2D.new()
	dibujo.texture = CASA
	dibujo.offset = Vector2(0, -48)
	casa.add_child(dibujo)
	var colision := CollisionShape2D.new()
	var forma := RectangleShape2D.new()
	forma.size = Vector2(80, 46)
	colision.shape = forma
	colision.position = Vector2(0, -28)
	casa.add_child(colision)
	jugador.get_parent().add_child(casa)

	get_node("../../HUD/Minimapa").pintar_imagen(CASA, base() - Vector2(48, 96))
	terminar()

	# Las rutas rodean la casa nueva
	await get_tree().physics_frame
	await get_tree().physics_frame
	recursos.NAVEGACION.actualizar(casa.position + Vector2(-24, -28), casa.get_world_2d())
	recursos.NAVEGACION.actualizar(casa.position + Vector2(24, -28), casa.get_world_2d())


func _draw() -> void:
	if not colocando:
		return
	var color := Color(0.5, 1, 0.5, 0.65) if se_puede() else Color(1, 0.35, 0.35, 0.65)
	var esquina := to_local(base()) - Vector2(48, 96)
	draw_texture(CASA, esquina, color)
	draw_rect(Rect2(to_local(Vector2(celda * 32)), Vector2(HUECO * 32)), Color(color, 1.0), false, 1.0)
