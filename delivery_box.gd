extends Node3D

var player_in_range = false

func _on_area_3d_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = true
		body.nearby_box = self

func _on_area_3d_body_exited(body):
	if body.is_in_group("player"):
		player_in_range = false
		body.nearby_box = null
