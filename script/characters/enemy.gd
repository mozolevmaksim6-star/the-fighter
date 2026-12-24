extends CharacterBody3D
class_name Enemy

@export_range(0, 1000, 1) var health: int = 100
@export var gravity: float = 9.8
@export var turn_speed: float = 10.0

const SPEED = 4.5
const JUMP_VELOCITY = 4.5

@onready var player: Node3D = get_tree().get_first_node_in_group("player")
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D

func _ready() -> void:
	var path_timer := Timer.new()
	path_timer.wait_time = 0.25
	path_timer.autostart = true
	path_timer.timeout.connect(_on_path_timer_timeout)
	add_child(path_timer)

	await get_tree().physics_frame
	_on_path_timer_timeout()

func _on_path_timer_timeout() -> void:
	if is_instance_valid(player):
		nav_agent.target_position = player.global_position

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if not is_instance_valid(player) or nav_agent.is_navigation_finished():
		_apply_movement(Vector3.ZERO)
		return

	var next_pos := nav_agent.get_next_path_position()
	var dir := global_position.direction_to(next_pos)
	var desired_velocity := Vector3(dir.x, 0.0, dir.z).normalized() * SPEED

	if desired_velocity.length_squared() > 0.01:
		var target_angle := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)

	_apply_movement(desired_velocity)

func _apply_movement(desired_vel: Vector3) -> void:
	if nav_agent.avoidance_enabled:
		nav_agent.set_velocity(desired_vel)
	else:
		_on_navigation_agent_3d_velocity_computed(desired_vel)

func _on_navigation_agent_3d_velocity_computed(safe_velocity: Vector3) -> void:
	velocity.x = safe_velocity.x
	velocity.z = safe_velocity.z
	move_and_slide()

func get_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		die()

func die() -> void:
	queue_free()
