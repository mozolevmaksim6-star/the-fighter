extends Node3D
@export var is_active : bool = false
@onready var timer : Timer = $Timer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var anim_tree: AnimationTree = $AnimationTree
@onready var state_machine: AnimationNodeStateMachinePlayback = anim_tree.get("parameters/combat/playback") 
@export var amount_left : int = 25
@export var amount_right : int = 25
@onready var left_arm := $ArmsRig/Skeleton3D/BoneAttachment3D/left_arm
@onready var right_arm := $ArmsRig/Skeleton3D/BoneAttachment3D2/right_arm

func _ready() -> void:
	left_arm.monitoring = false
	right_arm.monitoring = false
	timer.timeout.connect(_on_timer_timeout)

func trigger():
	is_active = true
	if is_active:
		left_arm.monitoring = true
		right_arm.monitoring = true
		timer.start()

func _process(delta: float) -> void:
	var is_guarding := Input.is_action_pressed("guard")
	
	
	var target_blend := 1.0 if is_guarding else -1.0
	var current_blend: float = anim_tree.get("parameters/is combat/blend_amount")
	var new_blend := move_toward(current_blend, target_blend, delta * 10.0)
	anim_tree.set("parameters/is combat/blend_amount", new_blend)
	
	if is_guarding:
		if Input.is_action_just_pressed("guard") and state_machine.get_current_node() != "guard_idle":
			state_machine.start("guard_idle")
			
		if Input.is_action_just_pressed("attack_left"):
			trigger()
			anim_tree.set("parameters/combat/conditions/attack_jabl", true)
			anim_tree.set_deferred("parameters/combat/conditions/attack_jabl", false)
		elif Input.is_action_just_pressed("attack_right"):
			trigger()
			anim_tree.set("parameters/combat/conditions/attack_jabr", true)
			anim_tree.set_deferred("parameters/combat/conditions/attack_jabr", false)
	else:
		anim_tree.set("parameters/combat/conditions/attack_jabl", false)
		anim_tree.set("parameters/combat/conditions/attack_jabr", false)
		
		if new_blend <= -1.0 and state_machine.get_current_node() != "guard_idle":
			state_machine.start("guard_idle")

func attack(body: Node3D,amount: int):
	if body.is_in_group("enemy") and body.has_method("get_damage"):
		body.get_damage(amount)
		print("enemy")

func _on_right_arm_body_entered(body: Node3D) -> void:
	attack(body,amount_right)


func _on_left_arm_body_entered(body: Node3D) -> void:
	attack(body,amount_left)


func _on_timer_timeout() -> void:
	is_active = false
	left_arm.monitoring = false
	right_arm.monitoring = false
