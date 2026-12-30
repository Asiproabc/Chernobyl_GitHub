extends Node
# Talar, despejar, recoger bayas y cavar caminos

const NAVEGACION = preload("res://codigo/enemigos/navegacion.gd")
const INVENTARIO = preload("res://codigo/interfaz/materiales.gd")
const CONSTRUCTOR = preload("res://codigo/construccion.gd")

const MADERA_POR_ARBOL = 3
const BAYAS_POR_ARBUSTO = 2
const GOLPES_ARBOL = 3
const MADERA_AL_DESPEJAR = 1   # troncos y arbustos dan menos
const GOLPES_DESPEJAR = 2
const HUERTO = preload("res://recursos/mapa/huerto.png")
const SEGUNDOS_BROTE = 30.0
const SEGUNDOS_COSECHA = 60.0
const ZANAHORIAS_POR_COSECHA = 2
const SEMILLAS_POR_COSECHA = 2
const SEGUNDOS_ARBOL = 300.0   # cinco minutos
const SEGUNDOS_REBROTE = 150.0  # dos minutos y medio

# Columnas de vegetacion.png
const ARBUSTO_VACIO = 4
const ARBUSTO_BAYAS = 5
const ARBOL = 6
const TRONCO = 7
const FLORES = [0, 1, 2, 3]

# (fuente, columna) de lo que se puede golpear con el hacha
const ARBOLES = [Vector2i(0, 6), Vector2i(1, 5), Vector2i(1, 6)]  # roble y palmeras
const DEL_HACHA = ARBOLES + [Vector2i(0, 4), Vector2i(0, 5), Vector2i(0, 7), Vector2i(1, 4), Vector2i(1, 7)]

# Posiciones (en tierra_arena.png) de los caminos pintados a mano
const PINTADOS = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(0, 1), Vector2i(2, 1),
	Vector2i(3, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(1, 3),
]
const HIERBA = [Vector2i(1, 1), Vector2i(0, 3)]
const ARENA = [Vector2i(5, 1), Vector2i(4, 3)]
const PASO = Vector2i(8, 3)          # donde acaba la hierba y empieza la arena
const CAMINO_PASO = Vector2i(2, 3)   # camino de tierra que pasa a arena
const FUENTE_CAMINO = 3
# Las ocho casillas de alrededor, en el orden de sus bits: N NE E SE S SO O NO
const VECINOS = [
	Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1),
	Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1),
]
# (fuente, columna) de cada elemento -> [fuente, columna y variante] de su sombra
const SOMBRAS = {
	Vector2i(0, 0): [0, 8, 0], Vector2i(0, 1): [0, 8, 0], Vector2i(0, 2): [0, 8, 0], Vector2i(0, 3): [0, 8, 0],
	Vector2i(0, 4): [0, 9, 0], Vector2i(0, 5): [0, 9, 0], Vector2i(0, 6): [0, 10, 0], Vector2i(0, 7): [0, 10, 0],
	Vector2i(1, 0): [1, 8, 0], Vector2i(1, 1): [1, 8, 0], Vector2i(1, 2): [1, 8, 0], Vector2i(1, 3): [1, 8, 0],
	Vector2i(1, 4): [1, 8, 0], Vector2i(1, 5): [1, 9, 1], Vector2i(1, 6): [1, 9, 1], Vector2i(1, 7): [1, 9, 0],
}

@export var capa: TileMapLayer
@export var suelo: TileMapLayer
@export var sombras: TileMapLayer

var madera := 0
var bayas := 0
var zanahorias := 0
var semillas := 5
var cultivos := {}     # celda -> {tiempo, dibujo}
var golpes := {}       # celda -> golpes recibidos
var piezas := []       # las 47 formas de camino, en el orden de camino.png
var rebrotes := {}     # celda -> segundos para que vuelvan las bayas
var talados := {}      # celda -> {queda, arbol}
var ocupadas := {}     # celdas con una casa encima


func _ready() -> void:
	for m in 256:
		if forma(m) == m:
			piezas.append(m)
	# Todo lo que hay plantado tiene su sombra, se haya puesto como se haya puesto
	for celda in capa.get_used_cells():
		poner_sombra(celda)

	var interfaz = INVENTARIO.new()
	interfaz.recursos = self
	get_node("../HUD").add_child(interfaz)
	add_child(CONSTRUCTOR.new())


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

	var es_arbol := tipo(celda) in ARBOLES
	golpes[celda] = golpes.get(celda, 0) + 1
	var sitio := capa.to_global(capa.map_to_local(celda))
	astillas(sitio)
	if es_arbol:
		astillas(sitio + Vector2(0, -20), Color("88e620"))  # hojas

	capa.sacudir(celda)
	var camara := get_viewport().get_camera_2d()
	if camara and camara.has_method("temblar"):
		camara.temblar(4.0 if golpes[celda] >= (GOLPES_ARBOL if es_arbol else GOLPES_DESPEJAR) else 2.5)

	if golpes[celda] < (GOLPES_ARBOL if es_arbol else GOLPES_DESPEJAR):
		return

	golpes.erase(celda)
	if es_arbol:
		var arbol := tipo(celda)
		talados[celda] = {"queda": SEGUNDOS_ARBOL, "arbol": arbol}
		cambiar(celda, Vector2i(arbol.x, TRONCO))  # el tronco está en la misma columna
		madera += MADERA_POR_ARBOL
	else:
		despejar(celda)
		madera += MADERA_AL_DESPEJAR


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


func avisar(mensaje: String) -> void:
	get_node("../Mundo/Personaje/Pesca").avisar(mensaje)


func sembrar(posicion: Vector2, direccion: Vector2) -> void:
	var celda := casilla_delante(posicion, direccion)
	if not se_puede_cavar(celda) or not suelo.get_cell_atlas_coords(celda) in HIERBA:
		return
	if semillas <= 0:
		avisar("No te quedan semillas")
		return

	semillas -= 1
	if es_flor(celda):
		despejar(celda)

	var dibujo := Sprite2D.new()
	dibujo.texture = HUERTO
	dibujo.hframes = 3
	dibujo.position = suelo.to_global(suelo.map_to_local(celda))
	sombras.add_child(dibujo)  # por debajo de personajes y plantas
	cultivos[celda] = {"tiempo": 0.0, "dibujo": dibujo}
	astillas(dibujo.position, Color("965f38"))


# Cosecha el huerto maduro que haya delante; devuelve si había algo
func cosechar(posicion: Vector2, direccion: Vector2) -> bool:
	var celda := casilla_delante(posicion, direccion)
	if not cultivos.has(celda):
		return false
	if cultivos[celda].tiempo < SEGUNDOS_COSECHA:
		avisar("Todavía está creciendo")
		return true

	cultivos[celda].dibujo.queue_free()
	cultivos.erase(celda)
	zanahorias += ZANAHORIAS_POR_COSECHA
	semillas += SEMILLAS_POR_COSECHA
	avisar("+%d zanahorias  +%d semillas" % [ZANAHORIAS_POR_COSECHA, SEMILLAS_POR_COSECHA])
	return true


# Cada alimento recupera una vida. alimento: "bayas", "zanahorias" o "peces"
func comer(alimento: String) -> void:
	var jugador = get_node("../Mundo/Personaje")
	var origen: Node = jugador.get_node("Pesca") if alimento == "peces" else self
	if origen.get(alimento) <= 0:
		avisar("No tienes " + alimento)
	elif jugador.vidas >= jugador.VIDAS_MAXIMAS:
		avisar("Ya tienes todas las vidas")
	else:
		origen.set(alimento, origen.get(alimento) - 1)
		jugador.curar()
		avisar("+1 vida")


# Come lo primero que tengas
func comer_algo() -> void:
	for alimento in ["bayas", "zanahorias"]:
		if get(alimento) > 0:
			comer(alimento)
			return
	comer("peces")


func recoger(posicion: Vector2, direccion: Vector2) -> void:
	if cosechar(posicion, direccion):
		return

	var celda = delante(posicion, direccion, [Vector2i(0, ARBUSTO_BAYAS)], 30.0)
	if celda == null:
		return

	cambiar(celda, Vector2i(0, ARBUSTO_VACIO))
	rebrotes[celda] = SEGUNDOS_REBROTE
	bayas += BAYAS_POR_ARBUSTO


# Casilla que está delante del jugador (en una de las cuatro direcciones)
func casilla_delante(posicion: Vector2, direccion: Vector2) -> Vector2i:
	var paso := Vector2i.RIGHT * int(signf(direccion.x)) if abs(direccion.x) > abs(direccion.y) else Vector2i.DOWN * int(signf(direccion.y))
	return suelo.local_to_map(suelo.to_local(posicion)) + paso


func es_camino(celda: Vector2i) -> bool:
	var tile := suelo.get_cell_atlas_coords(celda)
	match suelo.get_cell_source_id(celda):
		FUENTE_CAMINO:
			return true
		0:
			return tile == CAMINO_PASO or tile in PINTADOS or tile - Vector2i(4, 0) in PINTADOS
	return false


# Terreno bajo el camino: 0 hierba, 1 arena, 2 paso de una a otra
func terreno(celda: Vector2i) -> int:
	var tile := suelo.get_cell_atlas_coords(celda)
	if suelo.get_cell_source_id(celda) == FUENTE_CAMINO:
		return tile.x / 8
	if tile == PASO or tile == CAMINO_PASO:
		return 2
	return 1 if es_arena(celda) or tile in ARENA else 0


# Una diagonal solo cuenta si también hay camino en sus dos lados
func forma(m: int) -> int:
	for esquina in [[2, 1, 4], [8, 16, 4], [32, 16, 64], [128, 1, 64]]:
		if not (m & esquina[1] and m & esquina[2]):
			m &= ~esquina[0]
	return m


# Elige la pieza según los caminos que la rodean
func ajustar(celda: Vector2i) -> void:
	var mascara := 0
	for i in 8:
		if es_camino(celda + VECINOS[i]):
			mascara |= 1 << i
	var n := piezas.find(forma(mascara))
	suelo.set_cell(celda, FUENTE_CAMINO, Vector2i(n % 8 + 8 * terreno(celda), n / 8))
	get_node("../HUD/Minimapa").actualizar_celda(celda)


func es_arena(celda: Vector2i) -> bool:
	var tile := suelo.get_cell_atlas_coords(celda)
	return suelo.get_cell_source_id(celda) == 0 and tile.x >= 4 and tile.x < 8


# En hierba o arena y sin nada encima, salvo flores y conchas
func se_puede_cavar(celda: Vector2i) -> bool:
	var tile := suelo.get_cell_atlas_coords(celda)
	return not ocupadas.has(celda) and not cultivos.has(celda) and suelo.get_cell_source_id(celda) == 0 \
			and (tile in HIERBA or tile in ARENA or tile == PASO) \
			and (capa.get_cell_source_id(celda) == -1 or es_flor(celda))


func es_flor(celda: Vector2i) -> bool:
	return capa.get_cell_source_id(celda) >= 0 and capa.get_cell_atlas_coords(celda).x in FLORES


func cavar(posicion: Vector2, direccion: Vector2) -> void:
	var celda := casilla_delante(posicion, direccion)
	if not se_puede_cavar(celda):
		return

	if es_flor(celda):
		despejar(celda)
	# Se pone la tierra y se rehacen esta casilla y las que la rodean
	suelo.set_cell(celda, FUENTE_CAMINO, Vector2i(8 * terreno(celda), 0))
	ajustar(celda)
	for vecino in VECINOS:
		if es_camino(celda + vecino):
			ajustar(celda + vecino)
	astillas(suelo.to_global(suelo.map_to_local(celda)))


func poner_sombra(celda: Vector2i) -> void:
	var sombra = SOMBRAS.get(tipo(celda))
	if sombra:
		sombras.set_cell(celda, sombra[0], Vector2i(sombra[1], 0), sombra[2])


# nuevo = (fuente, columna)
func cambiar(celda: Vector2i, nuevo: Vector2i) -> void:
	capa.set_cell(celda, nuevo.x, Vector2i(nuevo.y, 0))
	poner_sombra(celda)
	get_node("../HUD/Minimapa").actualizar_celda(celda)


func astillas(posicion: Vector2, color := Color("d6a060")) -> void:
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
	particulas.color = color
	particulas.finished.connect(particulas.queue_free)
	get_parent().add_child(particulas)
	particulas.emitting = true


func _process(delta: float) -> void:
	for cultivo in cultivos.values():
		cultivo.tiempo += delta
		cultivo.dibujo.frame = 2 if cultivo.tiempo >= SEGUNDOS_COSECHA else (1 if cultivo.tiempo >= SEGUNDOS_BROTE else 0)

	for celda in talados.keys():
		talados[celda].queda -= delta
		if talados[celda].queda <= 0.0:
			var arbol: Vector2i = talados[celda].arbol
			talados.erase(celda)
			golpes.erase(celda)
			cambiar(celda, arbol)

	for celda in rebrotes.keys():
		rebrotes[celda] -= delta
		if rebrotes[celda] <= 0.0:
			rebrotes.erase(celda)
			cambiar(celda, Vector2i(0, ARBUSTO_BAYAS))
