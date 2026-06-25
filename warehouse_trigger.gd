extends Node3D

var activated = false

func _on_area_3d_body_entered(body):

	if activated:
		return

	if body.is_in_group("player"):

		activated = true

		var env = get_tree().current_scene

		env.start_warehouse_event()
