extends Node2D

@export var scroll_speed: float = 150.0
@export var pipe_scene: PackedScene
@export var pipe_spawn_interval: float = 2.0
@export var pipe_gap: float = 180.0
@export var pipe_gap_variation: float = 20.0
@export var gap_y_min: float = 200.0
@export var gap_y_max: float = 440.0

@onready var pipe_container: Node2D = $PipeContainer
@onready var spawn_timer: Timer = $SpawnTimer

var is_running: bool = false
var pipes: Array = []

signal pipe_passed

func _ready() -> void:
	spawn_timer.wait_time = pipe_spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	set_process(false)

func start() -> void:
	is_running = true
	set_process(true)
	spawn_timer.start()
	_spawn_pipe()

func stop() -> void:
	is_running = false
	set_process(false)
	spawn_timer.stop()

func _process(delta: float) -> void:
	_scroll_pipes(delta)
	_check_passed_pipes()
	_cleanup_pipes()

func _scroll_pipes(delta: float) -> void:
	for pipe in pipes:
		if is_instance_valid(pipe):
			pipe.position.x -= scroll_speed * delta

func _on_spawn_timer_timeout() -> void:
	_spawn_pipe()

func _spawn_pipe() -> void:
	if pipe_scene == null:
		push_error("pipe_scene no asignado")
		return

	var pipe = pipe_scene.instantiate()
	pipe_container.add_child(pipe)

	pipe.position.x = 740.0  

	var gap_center: float = randf_range(gap_y_min, gap_y_max)
	var actual_gap: float = pipe_gap + randf_range(-pipe_gap_variation, pipe_gap_variation)
	pipe.set_gap(gap_center, actual_gap)
	pipe.passed = false
	pipes.append(pipe)

func _check_passed_pipes() -> void:
	for pipe in pipes:
		if is_instance_valid(pipe) and not pipe.passed:
			if pipe.position.x + pipe.get_width() < 340.0:  # 680 / 2
				pipe.passed = true
				emit_signal("pipe_passed")

func _cleanup_pipes() -> void:
	pipes = pipes.filter(func(pipe):
		if not is_instance_valid(pipe):
			return false
		if pipe.position.x < -200:
			pipe.queue_free()
			return false
		return true
	)
