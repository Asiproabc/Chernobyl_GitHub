extends Camera2D

@export var objetivo: Node2D

func _process(delta):
	if objetivo:
		global_position = objetivo.global_position
