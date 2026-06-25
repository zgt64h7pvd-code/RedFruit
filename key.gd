extends Node3D

func collect_key(player):

	var env = get_tree().current_scene

	env.collect_key()

	queue_free()
