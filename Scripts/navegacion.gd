extends RefCounted
# Rejilla de rutas (A*) compartida por todas las setas del nivel.

const CELDA = 8

static var rejilla: AStarGrid2D
static var nivel_id := 0


static func obtener(cuerpo: CharacterBody2D, forma: CollisionShape2D) -> AStarGrid2D:
	var nivel := cuerpo.get_tree().current_scene
	if rejilla != null and nivel_id == nivel.get_instance_id():
		return rejilla

	nivel_id = nivel.get_instance_id()
	var suelo: TileMapLayer = nivel.get_node("Tierra/Tierra")
	var usado := suelo.get_used_rect()

	rejilla = AStarGrid2D.new()
	rejilla.region = Rect2i(Vector2i.ZERO, usado.size * suelo.tile_set.tile_size / CELDA)
	rejilla.cell_size = Vector2(CELDA, CELDA)
	rejilla.offset = Vector2(CELDA, CELDA) / 2
	rejilla.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	rejilla.update()

	# Una casilla está bloqueada si la seta chocaría estando en ella
	var caja := RectangleShape2D.new()
	caja.size = (forma.shape as RectangleShape2D).size + Vector2(CELDA, CELDA)
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = caja
	consulta.collision_mask = 1
	var espacio := cuerpo.get_world_2d().direct_space_state

	for x in rejilla.region.size.x:
		for y in rejilla.region.size.y:
			var id := Vector2i(x, y)
			consulta.transform = Transform2D(0, rejilla.get_point_position(id) + forma.position)
			if not espacio.intersect_shape(consulta, 1).is_empty():
				rejilla.set_point_solid(id)

	return rejilla


static func casilla_libre(r: AStarGrid2D, posicion: Vector2) -> Vector2i:
	var centro := Vector2i((posicion / CELDA).floor())
	for radio in 8:
		var mejor := Vector2i(-1, -1)
		var distancia := INF
		for x in range(-radio, radio + 1):
			for y in range(-radio, radio + 1):
				var id := centro + Vector2i(x, y)
				if r.is_in_boundsv(id) and not r.is_point_solid(id):
					var d := posicion.distance_squared_to(r.get_point_position(id))
					if d < distancia:
						mejor = id
						distancia = d
		if mejor.x >= 0:
			return mejor
	return centro.clamp(Vector2i.ZERO, r.region.size - Vector2i.ONE)
