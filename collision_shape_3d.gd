extends Node3D

@onready var left_door = $LeftDoor
@onready var right_door = $RightDoor

func _on_area_3d_body_entered(body):
	if body.name == "Player":
		left_door.position.x -= 1.0
		right_door.position.x += 1.0
