extends Node3D

signal create_enemy(spawn_position)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	create_enemy.emit.call_deferred(global_position)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

