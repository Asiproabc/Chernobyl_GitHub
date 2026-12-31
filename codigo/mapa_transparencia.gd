extends TileMapLayer
# Los árboles que tapan al jugador se vuelven semitransparentes

const OPACIDAD_TAPANDO = 0.4
const VELOCIDAD = 4.0
const VIENTO = preload("res://codigo/mapa_viento.gdshader")
# (fuente, columna) -> [filas que se mecen, fuerza]
const MECEN = {
	Vector2i(0, 0): [17, 1.0], Vector2i(0, 1): [17, 1.0], Vector2i(0, 2): [17, 1.0], Vector2i(0, 3): [17, 1.0],
	Vector2i(0, 4): [16, 0.8], Vector2i(0, 5): [16, 0.8], Vector2i(0, 6): [23, 0.9],
	Vector2i(1, 4): [16, 0.8], Vector2i(1, 5): [14, 1.0], Vector2i(1, 6): [14, 1.0],
}

# (fuente, columna) de los árboles: el del bosque y la palmera
const ARBOLES = [Vector2i(0, 6), Vector2i(1, 5), Vector2i(1, 6)]

var opacidad := {}  # celda -> opacidad actual
var sacudidas := {} # celda -> segundos que le quedan temblando

@onready var jugador: Node2D = get_node("../Personaje")


func _ready() -> void:
	for tipo in MECEN:
		var material_viento := ShaderMaterial.new()
		material_viento.shader = VIENTO
		material_viento.set_shader_parameter("fila", float(MECEN[tipo][0]))
		material_viento.set_shader_parameter("fuerza", MECEN[tipo][1])
		var fuente := tile_set.get_source(tipo.x) as TileSetAtlasSource
		# El viento calcula la posición dentro de la hoja: sin márgenes añadidos
		fuente.use_texture_padding = false
		fuente.get_tile_data(Vector2i(tipo.y, 0), 0).material = material_viento


func _process(delta: float) -> void:
	var tapando := {}
	var centro := local_to_map(to_local(jugador.global_position))
	# Zona que ocupa el dibujo del personaje
	var cuerpo := Rect2(jugador.global_position + Vector2(-7, -22), Vector2(14, 24))

	for x in range(-1, 2):
		for y in range(0, 3):
			var celda := centro + Vector2i(x, y)
			if not Vector2i(get_cell_source_id(celda), get_cell_atlas_coords(celda).x) in ARBOLES:
				continue
			var base := to_global(map_to_local(celda))
			var copa := Rect2(base + Vector2(-14, -29), Vector2(28, 30))
			# Solo si está detrás (más arriba que la base) y el árbol lo cubre
			if jugador.global_position.y < base.y and copa.intersects(cuerpo):
				tapando[celda] = true
				if not opacidad.has(celda):
					opacidad[celda] = 1.0

	var cambiado := false
	for celda in opacidad.keys():
		var objetivo := OPACIDAD_TAPANDO if tapando.has(celda) else 1.0
		var nueva := move_toward(opacidad[celda], objetivo, VELOCIDAD * delta)
		if nueva != opacidad[celda]:
			opacidad[celda] = nueva
			cambiado = true
		elif nueva == 1.0:
			opacidad.erase(celda)
			cambiado = true

	for celda in sacudidas.keys():
		sacudidas[celda] -= delta
		if sacudidas[celda] <= 0.0:
			sacudidas.erase(celda)
		cambiado = true

	if cambiado:
		notify_runtime_tile_data_update()


func sacudir(celda: Vector2i) -> void:
	sacudidas[celda] = 0.25


func _use_tile_data_runtime_update(celda: Vector2i) -> bool:
	return opacidad.has(celda) or sacudidas.has(celda)


func _tile_data_runtime_update(celda: Vector2i, datos: TileData) -> void:
	datos.modulate.a = opacidad.get(celda, 1.0)
	if sacudidas.has(celda):
		# Vaivén de lado a lado
		datos.texture_origin.x += int(round(sin(sacudidas[celda] * 70.0) * 2.0))
