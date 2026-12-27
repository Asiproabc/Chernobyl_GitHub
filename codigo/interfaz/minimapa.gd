extends Control

const TAMANO = Vector2(240, 144)
const MARGEN = 16.0

@export var personaje: Node2D
@export var capas: Array[TileMapLayer]

var zona: Rect2


func _ready() -> void:
	# Zona del mundo que ocupa el suelo
	var suelo := capas[0]
	var usado := suelo.get_used_rect()
	var celda := Vector2(suelo.tile_set.tile_size)
	zona = Rect2(suelo.global_position + Vector2(usado.position) * celda, Vector2(usado.size) * celda)
	size = TAMANO
	clip_contents = false


func _process(_delta: float) -> void:
	position = Vector2(get_viewport_rect().size.x - TAMANO.x - MARGEN, MARGEN)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2(-4, -4), TAMANO + Vector2(8, 8)), Color("1c1e22"))
	var escala := TAMANO / zona.size

	for capa in capas:
		var celda := Vector2(capa.tile_set.tile_size)
		for c in capa.get_used_cells():
			var fuente := capa.tile_set.get_source(capa.get_cell_source_id(c)) as TileSetAtlasSource
			var region := fuente.get_tile_texture_region(capa.get_cell_atlas_coords(c))
			var origen := capa.global_position + Vector2(c) * celda - zona.position
			draw_texture_rect_region(fuente.texture, Rect2(origen * escala, celda * escala), region)

	# Enemigos: solo los que estan siguiendo al jugador
	for nodo in personaje.get_parent().get_children():
		if nodo.has_method("esta_siguiendo") and nodo.esta_siguiendo():
			var color := Color("ff2d3d") if nodo.name.begins_with("Seta") else Color("b65cff")
			marcar(nodo.global_position, color, escala)

	marcar(personaje.global_position, Color("ffe600"), escala)


func marcar(posicion: Vector2, color: Color, escala: Vector2) -> void:
	var punto := (posicion - zona.position) * escala
	draw_rect(Rect2(punto - Vector2(4, 4), Vector2(8, 8)), Color.BLACK)
	draw_rect(Rect2(punto - Vector2(3, 3), Vector2(6, 6)), color)
