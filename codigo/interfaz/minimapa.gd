extends Control

const TAMANO = Vector2(240, 144)
const VENTANA = Vector2(960, 576)  # trozo del mundo que se ve (30 x 18 tiles)
const MARGEN = 16.0
const REDUCCION = 4     # VENTANA / TAMANO

@export var personaje: Node2D
@export var capas: Array[TileMapLayer]

var mapa: ImageTexture
var inicio: Vector2       # esquina del mundo
var total: Vector2        # tamaño del mundo
var zona: Rect2           # trozo que se está viendo
var imagen: Image
var pequena: Image
var hojas := {}


func _ready() -> void:
	var suelo := capas[0]
	var usado := suelo.get_used_rect()
	var celda := suelo.tile_set.tile_size
	inicio = suelo.global_position + Vector2(usado.position * celda)
	total = Vector2(usado.size * celda)
	mapa = dibujar_mapa()
	size = TAMANO
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # no tapa los clics


# El mapa se pinta una sola vez en una imagen; luego solo se recorta
func dibujar_mapa() -> ImageTexture:
	imagen = Image.create_empty(int(total.x), int(total.y), false, Image.FORMAT_RGBA8)

	for capa in capas:
		for c in capa.get_used_cells():
			pintar(capa, c)

	return ImageTexture.create_from_image(reducir())


func reducir() -> Image:
	pequena = imagen.duplicate()
	pequena.resize(int(total.x) / REDUCCION, int(total.y) / REDUCCION, Image.INTERPOLATE_NEAREST)
	return pequena


func pintar(capa: TileMapLayer, c: Vector2i) -> void:
	if capa.get_cell_source_id(c) == -1:
		return

	var celda := capa.tile_set.tile_size
	var fuente := capa.tile_set.get_source(capa.get_cell_source_id(c)) as TileSetAtlasSource
	if not hojas.has(fuente.texture):
		var hoja := fuente.texture.get_image()
		hoja.decompress()
		hoja.convert(Image.FORMAT_RGBA8)
		hojas[fuente.texture] = hoja
	var region := fuente.get_tile_texture_region(capa.get_cell_atlas_coords(c))
	var destino := Vector2i(capa.global_position - inicio) + c * celda
	imagen.blend_rect(hojas[fuente.texture], region, destino)


# Repinta solo una casilla cuando algo cambia (árbol talado, bayas...)
func actualizar_celda(c: Vector2i) -> void:
	for capa in capas:
		pintar(capa, c)
	mapa.update(reducir())


# Dibuja una construcción encima del mapa
func pintar_imagen(textura: Texture2D, esquina: Vector2) -> void:
	var copia := textura.get_image()
	copia.decompress()
	copia.convert(Image.FORMAT_RGBA8)
	imagen.blend_rect(copia, Rect2i(Vector2i.ZERO, copia.get_size()), Vector2i(esquina - inicio))
	mapa.update(reducir())


func _process(_delta: float) -> void:
	position = Vector2(get_viewport_rect().size.x - TAMANO.x - MARGEN, MARGEN)
	# La ventana sigue al jugador sin salirse del mapa, a saltos de un píxel del visor
	var esquina := personaje.global_position - inicio - VENTANA / 2
	esquina = esquina.clamp(Vector2.ZERO, (total - VENTANA).max(Vector2.ZERO))
	zona = Rect2(inicio + (esquina / REDUCCION).round() * REDUCCION, VENTANA)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2(-4, -4), TAMANO + Vector2(8, 8)), Color("1c1e22"))
	draw_texture_rect_region(mapa, Rect2(Vector2.ZERO, TAMANO), Rect2((zona.position - inicio) / REDUCCION, TAMANO))
	var escala := TAMANO / zona.size

	# Enemigos: solo los que estan siguiendo al jugador
	for nodo in personaje.get_parent().get_children():
		if nodo.has_method("esta_siguiendo") and nodo.esta_siguiendo() and zona.has_point(nodo.global_position):
			var color := Color("ff2d3d") if nodo.name.begins_with("Seta") else Color("b65cff")
			marcar(nodo.global_position, color, escala)

	var mascota: Node2D = personaje.get_parent().get_node("Manolo")
	if zona.has_point(mascota.global_position):
		marcar(mascota.global_position, Color("7dff4a"), escala)

	marcar(personaje.global_position, Color("ffe600"), escala)


func marcar(posicion: Vector2, color: Color, escala: Vector2) -> void:
	var punto := ((posicion - inicio) / REDUCCION).round() - (zona.position - inicio) / REDUCCION
	draw_rect(Rect2(punto - Vector2(4, 4), Vector2(8, 8)), Color.BLACK)
	draw_rect(Rect2(punto - Vector2(3, 3), Vector2(6, 6)), color)
