@tool
extends TileMapLayer
# Pone a cada elemento de la naturaleza su sombra, en el juego y en el editor

# (fuente, columna) de cada elemento -> [fuente, columna y variante] de su sombra
const SOMBRAS = {
	Vector2i(0, 0): [0, 8, 0], Vector2i(0, 1): [0, 8, 0], Vector2i(0, 2): [0, 8, 0], Vector2i(0, 3): [0, 8, 0],
	Vector2i(0, 4): [0, 9, 0], Vector2i(0, 5): [0, 9, 0], Vector2i(0, 6): [0, 10, 0], Vector2i(0, 7): [0, 10, 0],
	Vector2i(1, 0): [1, 8, 0], Vector2i(1, 1): [1, 8, 0], Vector2i(1, 2): [1, 8, 0], Vector2i(1, 3): [1, 8, 0],
	Vector2i(1, 4): [1, 8, 0], Vector2i(1, 5): [1, 9, 1], Vector2i(1, 6): [1, 9, 1], Vector2i(1, 7): [1, 9, 0],
}

const REVISAR_CADA = 0.5  # en el editor, para lo que se pinte a mano

@export var naturaleza: TileMapLayer

var espera := 0.0


func _ready() -> void:
	sincronizar()


func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		return
	espera -= delta
	if espera <= 0.0:
		espera = REVISAR_CADA
		sincronizar()


func sincronizar() -> void:
	if naturaleza == null:
		return
	for celda in naturaleza.get_used_cells():
		poner(celda)
	for celda in get_used_cells():
		if naturaleza.get_cell_source_id(celda) == -1:
			erase_cell(celda)


func poner(celda: Vector2i) -> void:
	var sombra = SOMBRAS.get(Vector2i(naturaleza.get_cell_source_id(celda), naturaleza.get_cell_atlas_coords(celda).x))
	if sombra == null:
		erase_cell(celda)
		return
	var columna := Vector2i(sombra[1], 0)
	# Solo se toca si cambia, para no marcar la escena como modificada
	if get_cell_source_id(celda) != sombra[0] or get_cell_atlas_coords(celda) != columna \
			or get_cell_alternative_tile(celda) != sombra[2]:
		set_cell(celda, sombra[0], columna, sombra[2])
