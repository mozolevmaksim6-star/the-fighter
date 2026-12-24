extends Node3D

@onready var enemy : PackedScene = preload("res://scene/characters/Enemy.tscn")


signal create_enemy(spawn_position)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	create_enemy.emit.call_deferred(global_position)
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func spawn_enemy(spawn_position):
	var instant := enemy.instantiate()
	add_child(instant)
	instant.global_position = spawn_position
