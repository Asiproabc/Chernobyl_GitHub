extends Control
# Dos casillas abajo en el centro: espada y arco

const HUECO = 64.0
const SEPARACION = 8.0

var armas


func _ready() -> void:
	size = Vector2(HUECO * 2 + SEPARACION, HUECO)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(_delta: float) -> void:
	var pantalla := get_viewport_rect().size
	position = Vector2((pantalla.x - size.x) / 2, pantalla.y - HUECO - 16)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		armas.elegir(0 if event.position.x < HUECO + SEPARACION / 2 else 1)
		accept_event()


func _draw() -> void:
	var fuente := get_theme_default_font()
	for i in 2:
		var x := i * (HUECO + SEPARACION)
		var elegida: bool = armas.arma == i
		draw_rect(Rect2(x, 0, HUECO, HUECO), Color("f5e04a") if elegida else Color("1c1e22"))
		draw_rect(Rect2(x + 4, 4, HUECO - 8, HUECO - 8), Color("a6aab0") if elegida else Color("6a6e74"))
		draw_texture_rect(armas.ICONOS[i], Rect2(x + 8, 8, 48, 48), false)
		draw_string(fuente, Vector2(x + 7, 19), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.BLACK)
