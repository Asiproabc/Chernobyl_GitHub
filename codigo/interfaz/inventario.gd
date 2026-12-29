extends Control
# Casillas abajo en el centro: espada, arco y hacha

const HUECO = 64.0
const SEPARACION = 8.0

var armas


func _ready() -> void:
	var n: int = armas.ICONOS.size()
	size = Vector2(HUECO * n + SEPARACION * (n - 1), HUECO)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(_delta: float) -> void:
	var pantalla := get_viewport_rect().size
	position = Vector2((pantalla.x - size.x) / 2, pantalla.y - HUECO - 16)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		armas.elegir(clampi(int(event.position.x / (HUECO + SEPARACION)), 0, armas.ICONOS.size() - 1))
		accept_event()


func _draw() -> void:
	var fuente := get_theme_default_font()
	for i in armas.ICONOS.size():
		var x: float = i * (HUECO + SEPARACION)
		var elegida: bool = armas.arma == i
		draw_rect(Rect2(x, 0, HUECO, HUECO), Color("f5e04a") if elegida else Color("1c1e22"))
		draw_rect(Rect2(x + 4, 4, HUECO - 8, HUECO - 8), Color("a6aab0") if elegida else Color("6a6e74"))
		draw_texture_rect(armas.icono(i), Rect2(x + 8, 8, 48, 48), false)
		if i == armas.PALA:
			draw_string(fuente, Vector2(x + 5, 58), "huerto" if armas.huerto else "camino", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.BLACK)
		if i == armas.ARCO:
			# Flechas que quedan
			draw_string_outline(fuente, Vector2(x, 57), str(armas.flechas), HORIZONTAL_ALIGNMENT_RIGHT, HUECO - 7, 16, 6, Color.BLACK)
			draw_string(fuente, Vector2(x, 57), str(armas.flechas), HORIZONTAL_ALIGNMENT_RIGHT, HUECO - 7, 16, Color.WHITE)
		draw_string(fuente, Vector2(x + 7, 19), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.BLACK)
