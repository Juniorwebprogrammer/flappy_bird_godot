extends Node2D

@onready var top_pipe: StaticBody2D = $TopPipe
@onready var bottom_pipe: StaticBody2D = $BottomPipe

var passed: bool = false

const PIPE_HEIGHT: float = 320.0  # altura de tu imagen pipe-green.png

func set_gap(center_y: float, gap: float) -> void:
	# TopPipe: su base queda en el borde superior del gap
	top_pipe.position.y = center_y - gap / 2.0
	# BottomPipe: su tope queda en el borde inferior del gap
	bottom_pipe.position.y = center_y + gap / 2.0

func get_width() -> float:
	return 52.0
