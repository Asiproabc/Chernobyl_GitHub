extends StaticBody2D
# Edificios de la aldea: animados, no se puede construir encima y
# se transparentan cuando el personaje pasa por detrás

@export var ocupa := Vector2i(3, 2)  # casillas que pisa
@export var ritmo := 3.0             # fotogramas por segundo

var tiempo := 0.0

@onready var dibujo: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("casas")
	preparar.call_deferred()


func preparar() -> void:
	var recursos := get_tree().current_scene.get_node("Recursos")
	var esquina := Vector2i(((global_position - Vector2(ocupa.x * 16, ocupa.y * 32)) / 32).round())
	for x in ocupa.x:
		for y in ocupa.y:
			recursos.ocupadas[esquina + Vector2i(x, y)] = true
	var medida := Vector2(dibujo.texture.get_width() / dibujo.hframes, dibujo.texture.get_height())
	var una := AtlasTexture.new()
	una.atlas = dibujo.texture
	una.region = Rect2(Vector2.ZERO, medida)
	get_tree().current_scene.get_node("HUD/Minimapa").pintar_imagen(una, global_position - Vector2(medida.x / 2, medida.y))


func _process(delta: float) -> void:
	tiempo += delta
	dibujo.frame = int(tiempo * ritmo) % dibujo.hframes

	var jugador: Node2D = get_node("../Personaje")
	var alto := float(dibujo.texture.get_height())
	var ancho := float(dibujo.texture.get_width()) / dibujo.hframes
	var detras := jugador.global_position.y < global_position.y - 20 \
			and Rect2(global_position - Vector2(ancho / 2, alto), Vector2(ancho, alto)).has_point(jugador.global_position + Vector2(0, -8))
	dibujo.modulate.a = move_toward(dibujo.modulate.a, 0.45 if detras else 1.0, delta * 4.0)
