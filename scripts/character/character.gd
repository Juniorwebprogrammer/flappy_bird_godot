extends CharacterBody2D

# ── Configuración ──────────────────────────────────────────────
@export var flap_force: float = -400.0
@export var gravity: float = 1200.0
@export var max_fall_speed: float = 600.0
@export var rotation_speed: float = 8.0
@export var max_tilt_up: float = -25.0
@export var max_tilt_down: float = 90.0

# ── Referencias ────────────────────────────────────────────────
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Area2D = $Hurtbox

# ── Estado ─────────────────────────────────────────────────────
enum State { IDLE, PLAYING, DEAD }
var state: State = State.IDLE

# ── Señales ────────────────────────────────────────────────────
signal died
signal flapped

# ──────────────────────────────────────────────────────────────
func _ready() -> void:
	set_physics_process(false)
	hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	sprite.play("flap")

func start() -> void:
	state = State.PLAYING
	velocity = Vector2.ZERO
	rotation_degrees = 0.0
	set_physics_process(true)

# ── Loop principal ─────────────────────────────────────────────
func _physics_process(delta: float) -> void:
	if state != State.PLAYING:
		return
	_handle_input()
	_apply_gravity(delta)
	_clamp_velocity()
	_update_rotation(delta)
	# Solo mover, sin colisionar con StaticBody2D
	position += velocity * delta
	_check_bounds()

# ── Input ──────────────────────────────────────────────────────
func _handle_input() -> void:
	if Input.is_action_just_pressed("flap"):  # ← esto está bien
		flap()

func flap() -> void:
	if state != State.PLAYING:
		return
	velocity.y = flap_force
	sprite.frame = 0  # reinicia el ciclo visual
	emit_signal("flapped")

# ── Física ─────────────────────────────────────────────────────
func _apply_gravity(delta: float) -> void:
	velocity.y += gravity * delta

func _clamp_velocity() -> void:
	velocity.y = clamp(velocity.y, flap_force, max_fall_speed)

func _update_rotation(delta: float) -> void:
	var target_angle: float
	if velocity.y < 0:
		target_angle = max_tilt_up
	else:
		target_angle = remap(velocity.y, 0.0, max_fall_speed, 0.0, max_tilt_down)

	rotation_degrees = lerp(rotation_degrees, target_angle, rotation_speed * delta)

# ── Límites de pantalla ────────────────────────────────────────
func _check_bounds() -> void:
	var screen_h: float = get_viewport_rect().size.y
	if global_position.y > screen_h + 50 or global_position.y < -50:
		die()

# ── Colisiones ─────────────────────────────────────────────────
func _on_hurtbox_body_entered(_body: Node) -> void:
	die()

func die() -> void:
	if state == State.DEAD:
		return
	state = State.DEAD
	set_physics_process(false)
	sprite.stop()
	emit_signal("died")
