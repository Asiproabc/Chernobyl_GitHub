extends Node2D
# Clic izquierdo o Espacio: usar. 1, 2, 3, 4 o Q: cambiar. A: recoger bayas

const FLECHA = preload("res://codigo/personaje/flecha.gd")
const INVENTARIO = preload("res://codigo/interfaz/inventario.gd")
const ICONOS = [
	preload("res://recursos/personaje/espada.png"),
	preload("res://recursos/personaje/arco.png"),
	preload("res://recursos/personaje/hacha.png"),
	preload("res://recursos/personaje/pala.png"),
]
const ARCO_GRIS = preload("res://recursos/personaje/arco_gris.png")
const ESPADA = 0
const ARCO = 1
const HACHA = 2
const PALA = 3
const ALTURA = Vector2(0, -10)
const ALCANCE_ARCO = 130.0        # unas cuatro casillas
const FLECHAS_POR_MADERA = 5
const AYUDA = deg_to_rad(20)      # margen para fijar la mira en un enemigo
const RATON_QUIETO_MS = 2000      # pasado este tiempo, se apunta al andar

var arma := ESPADA
var flechas := 15
var huerto := false       # modo de la pala: caminos o huerto
var espera := 0.0
var golpe := 0.0
var apuntado := Vector2.DOWN
var usa_raton := false
var ultimo_raton := -10000
var mira_teclado := Vector2.DOWN
var ultima_diagonal := -1000
var mira := Vector2.DOWN          # hacia donde saldrá la flecha
var objetivo: Node2D = null


func _ready() -> void:
	var inventario = INVENTARIO.new()
	inventario.armas = self
	get_tree().current_scene.get_node("HUD").add_child(inventario)


func elegir(nueva: int) -> void:
	# Volver a elegir la pala cambia entre camino y huerto
	if nueva == PALA and arma == PALA:
		huerto = not huerto
	arma = nueva


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1: elegir(ESPADA)
			KEY_2: elegir(ARCO)
			KEY_3: elegir(HACHA)
			KEY_4: elegir(PALA)
			KEY_Q: elegir((arma + 1) % ICONOS.size())
			KEY_A: recursos().recoger(get_parent().global_position, direccion_mirada())
			KEY_R: recursos().comer_algo()
			# Mayús y Control no se bloquean al combinarlos con las flechas
			KEY_SPACE, KEY_F, KEY_SHIFT, KEY_CTRL:
				if arma == ARCO:
					disparar()
				else:
					atacar(direccion_mirada())
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var raton: Vector2 = get_canvas_transform().affine_inverse() * event.position
		var hacia := (raton - global_position - ALTURA).normalized()
		usar_raton()
		if arma == ARCO:
			fijar_mira(hacia)
			atacar(mira)
		else:
			atacar(hacia)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.relative.length() > 0.5:
		usar_raton()


func usar_raton() -> void:
	usa_raton = true
	ultimo_raton = Time.get_ticks_msec()


# La flecha sale siempre hacia donde señala el arco
func disparar() -> void:
	actualizar_mira()
	atacar(mira)


func actualizar_mira() -> void:
	var velocidad: Vector2 = get_parent().velocity
	if velocidad != Vector2.ZERO and Time.get_ticks_msec() - ultimo_raton > RATON_QUIETO_MS:
		usa_raton = false
		var ahora := Time.get_ticks_msec()
		if velocidad.x != 0 and velocidad.y != 0:
			ultima_diagonal = ahora
			mira_teclado = velocidad.normalized()
		elif ahora - ultima_diagonal > 150:
			mira_teclado = velocidad.normalized()

	if usa_raton:
		fijar_mira((get_global_mouse_position() - global_position - ALTURA).normalized())
	else:
		fijar_mira(mira_teclado)


# Si hay un enemigo casi en la línea de tiro, la mira se fija en él
func fijar_mira(direccion: Vector2) -> void:
	mira = direccion
	objetivo = null
	var mejor := AYUDA

	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		# Ni los desactivados ni las setas escondidas
		if not enemigo.visible or ("estado" in enemigo and not enemigo.estado in ["andar", "apareciendo"]):
			continue
		var hacia: Vector2 = enemigo.global_position + Vector2(0, -8) - global_position - ALTURA
		var angulo: float = abs(direccion.angle_to(hacia))
		if hacia.length() < ALCANCE_ARCO and angulo < mejor:
			mejor = angulo
			objetivo = enemigo
			mira = hacia.normalized()


func recursos() -> Node:
	return get_tree().current_scene.get_node("Recursos")


func direccion_mirada() -> Vector2:
	return {"abajo": Vector2.DOWN, "arriba": Vector2.UP, "izquierda": Vector2.LEFT, "derecha": Vector2.RIGHT}[get_parent().ultima_direccion]


# El icono del arco se ve gris cuando no quedan flechas
func icono(i: int) -> Texture2D:
	return ARCO_GRIS if i == ARCO and flechas <= 0 else ICONOS[i]


func atacar(direccion: Vector2) -> void:
	var jugador = get_parent()
	if espera > 0.0 or jugador.vidas <= 0 or (arma == ARCO and flechas <= 0):
		return

	if jugador.get_node("Pesca").pescando:
		jugador.get_node("Pesca").terminar()

	apuntado = direccion
	if abs(direccion.x) > abs(direccion.y):
		jugador.ultima_direccion = "derecha" if direccion.x > 0 else "izquierda"
	else:
		jugador.ultima_direccion = "abajo" if direccion.y > 0 else "arriba"
	jugador.estaba_moviendo = true

	if arma == ESPADA:
		espera = 0.35
		golpe = 0.2
		for enemigo in get_tree().get_nodes_in_group("enemigos"):
			var hacia: Vector2 = enemigo.global_position - jugador.global_position
			if hacia.length() < 34 and (hacia.length() < 12 or abs(direccion.angle_to(hacia)) < deg_to_rad(75)):
				enemigo.recibir_golpe(4)
	elif arma == PALA:
		espera = 0.3
		golpe = 0.2
		if huerto:
			recursos().sembrar(jugador.global_position, direccion)
		else:
			recursos().cavar(jugador.global_position, direccion)
	elif arma == HACHA:
		espera = 0.45
		golpe = 0.2
		recursos().talar(jugador.global_position, direccion)
		for enemigo in get_tree().get_nodes_in_group("enemigos"):
			var hacia: Vector2 = enemigo.global_position - jugador.global_position
			if hacia.length() < 28 and abs(direccion.angle_to(hacia)) < deg_to_rad(60):
				enemigo.recibir_golpe(1)
	else:
		espera = 0.35
		flechas -= 1
		var flecha = FLECHA.new()
		flecha.direccion = direccion
		jugador.get_parent().add_child(flecha)
		flecha.global_position = global_position + ALTURA + direccion * 8


func _process(delta: float) -> void:
	espera -= delta
	golpe -= delta

	if arma == ARCO:
		actualizar_mira()
	queue_redraw()


func _draw() -> void:
	# Con la pala se marca la casilla que se va a cavar
	if arma == PALA:
		var r := recursos()
		var celda: Vector2i = r.casilla_delante(get_parent().global_position, direccion_mirada())
		if r.se_puede_cavar(celda):
			var centro := to_local(r.suelo.to_global(r.suelo.map_to_local(celda)))
			draw_rect(Rect2(centro - Vector2(16, 16), Vector2(32, 32)), Color(1, 1, 1, 0.7), false, 1.0)

	if arma == ARCO:
		draw_set_transform(ALTURA + mira * 9, mira.angle())
		draw_texture(icono(ARCO), Vector2(-8, -8))
		draw_set_transform(Vector2.ZERO)
		if flechas <= 0:
			return
		# Línea de tiro
		var color := Color("ff4050") if objetivo else Color(1, 1, 1, 0.75)
		for i in 5:
			draw_circle(ALTURA + mira * (20 + i * 8), 1.6 - i * 0.28, color)
		# Marco sobre el enemigo fijado
		if is_instance_valid(objetivo):
			var centro := to_local(objetivo.global_position + Vector2(0, -8))
			for esquina in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				var punto: Vector2 = centro + esquina * 11
				draw_line(punto, punto - Vector2(esquina.x * 4, 0), color, 1.5)
				draw_line(punto, punto - Vector2(0, esquina.y * 4), color, 1.5)
	elif golpe > 0.0 and arma == PALA:
		# La pala clava la hoja hacia delante y la recoge
		var progreso := 1.0 - golpe / 0.2
		var lejos := lerpf(8.0, 19.0, progreso / 0.6) if progreso < 0.6 else lerpf(19.0, 12.0, (progreso - 0.6) / 0.4)
		# En el dibujo la hoja apunta abajo a la izquierda (135 grados)
		draw_set_transform(ALTURA + apuntado * lejos, apuntado.angle() - 3 * PI / 4)
		draw_texture(ICONOS[PALA], Vector2(-8, -8))
	elif golpe > 0.0:
		var avance := 1.0 - golpe / 0.2
		var angulo: float = apuntado.angle() + lerpf(-1.3, 1.3, avance)
		draw_arc(ALTURA, 20, apuntado.angle() - 1.3, angulo, 12, Color(1, 1, 1, 0.8), 3)
		# Los dibujos de espada y hacha apuntan en diagonal (-45 grados)
		draw_set_transform(ALTURA + Vector2.from_angle(angulo) * 14, angulo + PI / 4)
		draw_texture(ICONOS[arma], Vector2(-8, -8))
