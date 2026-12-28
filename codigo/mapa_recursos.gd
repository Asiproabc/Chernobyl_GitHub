extends Node
# Talar, despejar, recoger bayas y cavar caminos

const NAVEGACION = preload("res://codigo/enemigos/navegacion.gd")

const MADERA_POR_ARBOL = 3
const BAYAS_POR_ARBUSTO = 2
const GOLPES_ARBOL = 3
const MADERA_AL_DESPEJAR = 1   # troncos y arbustos dan menos
const GOLPES_DESPEJAR = 2
const SEGUNDOS_ARBOL = 300.0   # cinco minutos
const SEGUNDOS_REBROTE = 150.0  # dos minutos y medio

# Columnas de vegetacion.png
const ARBUSTO_VACIO = 4
const ARBUSTO_BAYAS = 5
const ARBOL = 6
const TRONCO = 7
const FLORES = [0, 1, 2, 3]

# (fuente, columna) de lo que se puede golpear con el hacha
const DEL_HACHA = [Vector2i(0, 6), Vector2i(0, 7), Vector2i(0, 4), Vector2i(0, 5), Vector2i(1, 2)]

# Tiles de camino del suelo original, según sus conexiones (N=1 E=2 S=4 O=8)
const CAMINOS = {
	Vector2i(0, 0): 6, Vector2i(1, 0): 10, Vector2i(2, 0): 12, Vector2i(3, 0): 0,
	Vector2i(0, 1): 5, Vector2i(2, 1): 4, Vector2i(3, 1): 1, Vector2i(0, 2): 3,
	Vector2i(1, 2): 8, Vector2i(2, 2): 9, Vector2i(3, 2): 2,
}
const HIERBA = [Vector2i(1, 1), Vector2i(0, 3)]
const FUENTE_CAMINO = 3
const VECINOS = [[Vector2i(0, -1), 1, 4], [Vector2i(1, 0), 2, 8], [Vector2i(0, 1), 4, 1], [Vector2i(-1, 0), 8, 2]]

@export var capa: TileMapLayer
@export var suelo: TileMapLayer
@export var sombras: TileMapLayer

var madera := 0
var bayas := 0
var golpes := {}       # celda -> golpes recibidos
var rebrotes := {}     # celda -> segundos para que vuelvan las bayas
var talados := {}      # celda -> segundos para que vuelva el árbol
var texto_madera: Label
var texto_bayas: Label


func _ready() -> void:
	texto_madera = crear_contador(preload("res://recursos/interfaz/madera.png"), 112, "")
	texto_bayas = crear_contador(preload("res://recursos/interfaz/bayas.png"), 160, "")
	actualizar_textos()


func crear_contador(textura: Texture2D, y: float, texto: String) -> Label:
	var hud := get_node("../HUD")
	var icono := TextureRect.new()
	icono.texture = textura
	icono.position = Vector2(16, y)
	icono.scale = Vector2(3, 3)
	icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hud.add_child(icono)
	var label := Label.new()
	label.position = Vector2(72, y + 4)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.text = texto
	hud.add_child(label)
	return label


func actualizar_textos() -> void:
	texto_madera.text = str(madera)
	texto_bayas.text = "%d   (A: recoger)" % bayas


# Celda del elemento pedido que está delante del jugador, o null
func delante(posicion: Vector2, direccion: Vector2, tipos: Array, alcance: float) -> Variant:
	var mejor = null
	var distancia := alcance
	for celda in capa.get_used_cells():
		if not tipo(celda) in tipos:
			continue
		var base := capa.to_global(capa.map_to_local(celda)) + Vector2(0, 1)
		var hacia := base - posicion
		if hacia.length() < distancia and abs(direccion.angle_to(hacia)) < deg_to_rad(60):
			mejor = celda
			distancia = hacia.length()
	return mejor


func tipo(celda: Vector2i) -> Vector2i:
	return Vector2i(capa.get_cell_source_id(celda), capa.get_cell_atlas_coords(celda).x)


func talar(posicion: Vector2, direccion: Vector2) -> void:
	var celda = delante(posicion, direccion, DEL_HACHA, 34.0)
	if celda == null:
		return

	var es_arbol := tipo(celda) == Vector2i(0, ARBOL)
	golpes[celda] = golpes.get(celda, 0) + 1
	astillas(capa.to_global(capa.map_to_local(celda)))

	if golpes[celda] < (GOLPES_ARBOL if es_arbol else GOLPES_DESPEJAR):
		return

	golpes.erase(celda)
	if es_arbol:
		cambiar(celda, TRONCO)
		talados[celda] = SEGUNDOS_ARBOL
		madera += MADERA_POR_ARBOL
	else:
		despejar(celda)
		madera += MADERA_AL_DESPEJAR
	actualizar_textos()


# Quita del todo lo que hay en la casilla: ya no vuelve a crecer
func despejar(celda: Vector2i) -> void:
	talados.erase(celda)
	rebrotes.erase(celda)
	golpes.erase(celda)
	capa.erase_cell(celda)
	sombras.erase_cell(celda)
	get_node("../HUD/Minimapa").actualizar_celda(celda)

	# Las rutas de los enemigos ya pueden pasar por aquí
	var centro := capa.to_global(capa.map_to_local(celda))
	await get_tree().physics_frame
	await get_tree().physics_frame
	NAVEGACION.actualizar(centro, capa.get_world_2d())


func recoger(posicion: Vector2, direccion: Vector2) -> void:
	var celda = delante(posicion, direccion, [Vector2i(0, ARBUSTO_BAYAS)], 30.0)
	if celda == null:
		return

	cambiar(celda, ARBUSTO_VACIO)
	rebrotes[celda] = SEGUNDOS_REBROTE
	bayas += BAYAS_POR_ARBUSTO
	actualizar_textos()


# Casilla que está delante del jugador (en una de las cuatro direcciones)
func casilla_delante(posicion: Vector2, direccion: Vector2) -> Vector2i:
	var paso := Vector2i.RIGHT * int(signf(direccion.x)) if abs(direccion.x) > abs(direccion.y) else Vector2i.DOWN * int(signf(direccion.y))
	return suelo.local_to_map(suelo.to_local(posicion)) + paso


# Conexiones del camino en esa casilla, o -1 si no hay camino
func conexiones(celda: Vector2i) -> int:
	var tile := suelo.get_cell_atlas_coords(celda)
	match suelo.get_cell_source_id(celda):
		0:
			return CAMINOS.get(tile, -1)
		FUENTE_CAMINO:
			return tile.y * 4 + tile.x
	return -1


# Solo en hierba y sin nada encima, salvo flores
func se_puede_cavar(celda: Vector2i) -> bool:
	return suelo.get_cell_source_id(celda) == 0 and suelo.get_cell_atlas_coords(celda) in HIERBA \
			and (capa.get_cell_source_id(celda) == -1 or es_flor(celda))


func es_flor(celda: Vector2i) -> bool:
	return capa.get_cell_source_id(celda) == 0 and capa.get_cell_atlas_coords(celda).x in FLORES


func cavar(posicion: Vector2, direccion: Vector2) -> void:
	var celda := casilla_delante(posicion, direccion)
	if not se_puede_cavar(celda):
		return

	var mascara := 0
	for vecino in VECINOS:
		var otra: Vector2i = celda + vecino[0]
		var suyas := conexiones(otra)
		if suyas >= 0:
			# Se une al camino de al lado
			mascara |= vecino[1]
			poner_camino(otra, suyas | vecino[2])

	if es_flor(celda):
		despejar(celda)
	poner_camino(celda, mascara)
	astillas(suelo.to_global(suelo.map_to_local(celda)))


func poner_camino(celda: Vector2i, mascara: int) -> void:
	suelo.set_cell(celda, FUENTE_CAMINO, Vector2i(mascara % 4, mascara / 4))
	get_node("../HUD/Minimapa").actualizar_celda(celda)


func cambiar(celda: Vector2i, columna: int) -> void:
	capa.set_cell(celda, 0, Vector2i(columna, 0))
	get_node("../HUD/Minimapa").actualizar_celda(celda)


func astillas(posicion: Vector2) -> void:
	var particulas := CPUParticles2D.new()
	particulas.position = posicion
	particulas.z_index = 10
	particulas.one_shot = true
	particulas.explosiveness = 1.0
	particulas.amount = 10
	particulas.lifetime = 0.4
	particulas.spread = 180.0
	particulas.initial_velocity_min = 25.0
	particulas.initial_velocity_max = 55.0
	particulas.gravity = Vector2(0, 160)
	particulas.scale_amount_min = 1.5
	particulas.scale_amount_max = 2.5
	particulas.color = Color("d6a060")
	particulas.finished.connect(particulas.queue_free)
	get_parent().add_child(particulas)
	particulas.emitting = true


func _process(delta: float) -> void:
	for celda in talados.keys():
		talados[celda] -= delta
		if talados[celda] <= 0.0:
			talados.erase(celda)
			golpes.erase(celda)
			cambiar(celda, ARBOL)

	for celda in rebrotes.keys():
		rebrotes[celda] -= delta
		if rebrotes[celda] <= 0.0:
			rebrotes.erase(celda)
			cambiar(celda, ARBUSTO_BAYAS)
