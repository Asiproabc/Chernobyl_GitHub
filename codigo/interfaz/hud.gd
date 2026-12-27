extends CanvasLayer

const LLENO = preload("res://recursos/interfaz/corazon_lleno.png")
const VACIO = preload("res://recursos/interfaz/corazon_vacio.png")

@export var personaje: Node

var corazones: Array[TextureRect] = []


func _ready() -> void:
	for i in personaje.VIDAS_MAXIMAS:
		var corazon := TextureRect.new()
		corazon.texture = LLENO
		corazon.position = Vector2(16 + i * 52, 16)
		corazon.scale = Vector2(4, 4)
		add_child(corazon)
		corazones.append(corazon)
	personaje.vidas_cambiadas.connect(actualizar)


func actualizar(vidas: int) -> void:
	for i in corazones.size():
		corazones[i].texture = LLENO if i < vidas else VACIO
