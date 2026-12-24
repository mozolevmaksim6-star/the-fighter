extends Node3D

var enemies := preload("res://scene/characters/Enemy.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	check_enemy(global_position)



func check_enemy(spawn_position):
	pass



func _on_spawn_point_create_enemy(spawn_position) -> void:
	var instant := enemies.instantiate()
	add_child(instant)
	instant.global_position = spawn_position
	
