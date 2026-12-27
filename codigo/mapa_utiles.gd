extends RefCounted
# El agua es la fuente 2 del TileSet del suelo


static func es_agua(arbol: SceneTree, posicion: Vector2) -> bool:
	var tiles: TileMapLayer = arbol.current_scene.get_node("Suelo/Tiles")
	return tiles.get_cell_source_id(tiles.local_to_map(tiles.to_local(posicion))) == 2
