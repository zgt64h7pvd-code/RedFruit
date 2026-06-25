extends Node3D

@onready var left_door = $LeftDoor
@onready var right_door = $RightDoor

var opened = false

var left_closed_x
var right_closed_x

func _ready():
	left_closed_x = left_door.position.x
	right_closed_x = right_door.position.x

func _process(delta):

	if opened:
		left_door.position.x = lerp(
			left_door.position.x,
			left_closed_x - 1.3,
			5.0 * delta
		)

		right_door.position.x = lerp(
			right_door.position.x,
			right_closed_x + 1.3,
			5.0 * delta
		)

	else:
		left_door.position.x = lerp(
			left_door.position.x,
			left_closed_x,
			5.0 * delta
		)

		right_door.position.x = lerp(
			right_door.position.x,
			right_closed_x,
			5.0 * delta
		)

func _on_area_3d_body_entered(body):
	if body.name == "player":

		var env = get_tree().current_scene

		if env.exit_unlocked:
			opened = true
		else:
			print("鍵が足りません")

func _on_area_3d_body_exited(body):
	if body.name == "player":
		opened = false
