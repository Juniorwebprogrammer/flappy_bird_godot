extends Node2D

@onready var character = $Character
@onready var world = $World

var game_started: bool = false

func _ready() -> void:
	character.died.connect(_on_character_died)
	world.pipe_passed.connect(_on_pipe_passed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("flap"):
		if not game_started:
			_start_game()

func _start_game() -> void:
	game_started = true
	character.start()
	world.start()

func _on_pipe_passed() -> void:
	pass

func _on_character_died() -> void:
	world.stop()
	game_started = false
