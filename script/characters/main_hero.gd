extends CharacterBody3D
class_name Player

const SPEED := 4.0
const RUN_SPEED := 6.0
const JUMP_VELOCITY : float = 5.5
# На земле move_and_slide теряет часть скорости о пол, в воздухе — нет.
# Чтобы частые прыжки не ускоряли героя, в воздухе скорость ниже наземной.
const AIR_CONTROL := 0.85
@export_range(0,100,1) var default_health : int = 100

const BASE_SENSITIVITY := 0.002
@export var mouse_sensitivity: float = BASE_SENSITIVITY
@export var min_pitch: float = -PI / 2.5
@export var max_pitch: float = PI / 2.5

@export var safe_fall_height := 3.0
@export var fall_damage_per_meter := 20.0
# превью сенсорного джойстика в редакторе/на PC (в релизной сборке не работает)
@export var touch_preview: bool = false

var _fall_peak_y := 0.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var joystick: VirtualJoystick = $VirtualJoystick



func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_sensitivity *= GameSettings.mouse_sensitivity
	_fall_peak_y = global_position.y
	# джойстик только в мобильных сборках: на Windows скрыт и не принимает ввод
	var touch: bool = OS.has_feature("mobile") or (touch_preview and OS.is_debug_build())
	joystick.visible = touch
	joystick.set_process_input(touch)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotation.x -= event.relative.y * mouse_sensitivity
		camera.rotation.x = clamp(camera.rotation.x, min_pitch, max_pitch)
	
	if event.is_action_pressed("cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta: float) -> void:

	var was_on_floor := is_on_floor()
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var is_running := Input.is_action_pressed("run")
	var current_speed = RUN_SPEED if is_running else SPEED
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := (head.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var target_speed: float = current_speed if is_on_floor() else current_speed * AIR_CONTROL
	if direction:
		velocity.x = direction.x * target_speed
		velocity.z = direction.z * target_speed
	else:
		var decel = current_speed if is_running else SPEED
		velocity.x = move_toward(velocity.x, 0, decel)
		velocity.z = move_toward(velocity.z, 0, decel)

	move_and_slide()

	if is_on_floor():
		if not was_on_floor:
			var fallen := _fall_peak_y - global_position.y
			if fallen > safe_fall_height:
				default_health -= int((fallen - safe_fall_height) * fall_damage_per_meter)
		_fall_peak_y = global_position.y
	else:
		_fall_peak_y = maxf(_fall_peak_y, global_position.y)

func _process(delta: float) -> void:
	if default_health <= 0:
		die_splash()

func die_splash():
	print("you die")
	DeathScreen.open()
	
