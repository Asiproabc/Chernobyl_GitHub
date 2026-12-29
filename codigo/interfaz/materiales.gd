extends Control
# Mochila de materiales: se abre con I

const ICONOS = [
	preload("res://recursos/interfaz/madera.png"),
	preload("res://recursos/interfaz/bayas.png"),
	preload("res://recursos/interfaz/pez.png"),
	preload("res://recursos/personaje/flecha.png"),
	preload("res://recursos/interfaz/zanahoria.png"),
	preload("res://recursos/interfaz/semillas.png"),
]
const NOMBRES = ["Madera", "Bayas", "Peces", "Flechas", "Zanahorias", "Semillas"]
const HUECO = 88.0

var recursos
var abrir: Button
var fabricar: Button
var flechas: Button
var panel: Panel


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	abrir = boton("Mochila (I)", Vector2(16, 148), Vector2(150, 36))
	abrir.pressed.connect(alternar)

	panel = Panel.new()
	panel.size = Vector2(616, 350)
	panel.visible = false
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("6a6e74")
	estilo.border_color = Color("1c1e22")
	estilo.set_border_width_all(6)
	panel.add_theme_stylebox_override("panel", estilo)
	add_child(panel)
	panel.draw.connect(dibujar)

	fabricar = boton("Casa de madera: 10 (C)", Vector2(16, 140), Vector2(584, 44), panel)
	fabricar.pressed.connect(func():
		panel.visible = false
		get_tree().get_first_node_in_group("constructor").alternar())

	flechas = boton("5 flechas: 1 madera", Vector2(16, 192), Vector2(584, 44), panel)
	flechas.pressed.connect(func():
		if recursos.madera >= 1:
			recursos.madera -= 1
			armas().flechas += armas().FLECHAS_POR_MADERA)

	var comidas := [["Comer baya", "bayas"], ["Comer zanahoria", "zanahorias"], ["Comer pez", "peces"]]
	for i in comidas.size():
		var b := boton(comidas[i][0], Vector2(16 + i * 197, 244), Vector2(190, 44), panel)
		b.pressed.connect(recursos.comer.bind(comidas[i][1]))


# Sin foco, para que Espacio no pulse los botones
func boton(texto: String, donde: Vector2, medida: Vector2, padre: Control = self) -> Button:
	var b := Button.new()
	b.text = texto
	b.position = donde
	b.size = medida
	b.focus_mode = Control.FOCUS_NONE
	padre.add_child(b)
	return b


func armas() -> Node:
	return get_node("../../Mundo/Personaje/Armas")


func alternar() -> void:
	panel.visible = not panel.visible


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_I or (event.physical_keycode == KEY_ESCAPE and panel.visible):
			alternar()


func _process(_delta: float) -> void:
	# Con el arco en la mano el botón no tapa los disparos (se abre con I)
	abrir.mouse_filter = Control.MOUSE_FILTER_IGNORE if armas().arma == armas().ARCO else Control.MOUSE_FILTER_STOP

	if not panel.visible:
		return
	panel.position = (get_viewport_rect().size - panel.size) / 2
	fabricar.disabled = recursos.madera < 10
	flechas.disabled = recursos.madera < 1
	panel.queue_redraw()


func dibujar() -> void:
	var fuente := get_theme_default_font()
	var pesca = get_node("../../Mundo/Personaje/Pesca")
	var cantidades := [recursos.madera, recursos.bayas, pesca.peces, armas().flechas, recursos.zanahorias, recursos.semillas]
	panel.draw_string(fuente, Vector2(16, 30), "Materiales", HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
	for i in ICONOS.size():
		var x := 16.0 + i * (HUECO + 12)
		panel.draw_rect(Rect2(x, 42, HUECO, HUECO), Color("a6aab0"))
		panel.draw_texture_rect(ICONOS[i], Rect2(x + 20, 46, 48, 48), false)
		panel.draw_string(fuente, Vector2(x, 110), NOMBRES[i], HORIZONTAL_ALIGNMENT_CENTER, HUECO, 14, Color.BLACK)
		panel.draw_string(fuente, Vector2(x, 127), str(cantidades[i]), HORIZONTAL_ALIGNMENT_CENTER, HUECO, 18, Color.BLACK)
	panel.draw_string(fuente, Vector2(16, 326), "A: recoger y cosechar   E: pescar   R: comer (+1 vida)   4 dos veces: huerto", HORIZONTAL_ALIGNMENT_LEFT, -1, 15)
