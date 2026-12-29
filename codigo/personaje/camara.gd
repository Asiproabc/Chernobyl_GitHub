extends Camera2D

const DURACION = 0.18

@export var objetivo: Node2D

var fuerza := 0.0
var queda := 0.0


func _process(delta):
	if objetivo:
		global_position = objetivo.global_position

	# Temblor de los golpes, que se va apagando
	if queda > 0.0:
		queda -= delta
		var ahora := fuerza * maxf(queda, 0.0) / DURACION
		offset = Vector2(randf_range(-ahora, ahora), randf_range(-ahora, ahora))
	else:
		fuerza = 0.0
		offset = Vector2.ZERO


func temblar(intensidad: float) -> void:
	fuerza = maxf(fuerza, intensidad)
	queda = DURACION
