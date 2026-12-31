extends Node2D
# Trozos que saltan al golpear algo: se dibujan grandes para que se vean bien

const DURACION = 0.6
const GRAVEDAD = 220.0

var color := Color("d6a060")
var trozos := []  # [posición, velocidad, tamaño]
var tiempo := 0.0


func _ready() -> void:
	z_index = 20
	for i in 12:
		var rumbo := Vector2.from_angle(randf_range(-PI, 0))  # hacia arriba
		trozos.append([Vector2(randf_range(-4, 4), -8), rumbo * randf_range(40, 90), randf_range(2.5, 4.0)])


func _process(delta: float) -> void:
	tiempo += delta
	if tiempo >= DURACION:
		queue_free()
		return
	for trozo in trozos:
		trozo[1].y += GRAVEDAD * delta
		trozo[0] += trozo[1] * delta
	queue_redraw()


func _draw() -> void:
	for trozo in trozos:
		var lado: float = trozo[2]
		var caja := Rect2(trozo[0] - Vector2(lado, lado) / 2, Vector2(lado, lado))
		draw_rect(caja.grow(0.8), Color("1c1014"))
		draw_rect(caja, color)
