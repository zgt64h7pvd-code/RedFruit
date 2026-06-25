extends Node3D

@onready var door = $Door

var player_near = false
var opened = false

var closed_z = 0.0
var open_z = 3.0

func _ready():
	closed_z = door.position.z
	open_z = closed_z + 3.0

func _process(delta):

	if player_near and Input.is_action_just_pressed("interact"):

		var player = get_tree().get_first_node_in_group("player")

		if player:
			var collider = player.get_node("Camera3D/RayCast3D").get_collider()

			if collider == $Door/StaticBody3D:
				opened = !opened

	if opened:
		door.position.z = lerp(
			door.position.z,
			open_z,
			3.0 * delta
		)
	else:
		door.position.z = lerp(
			door.position.z,
			closed_z,
			3.0 * delta
		)

func _on_area_3d_body_entered(body):
	if body.name == "player":
		player_near = true

func _on_area_3d_body_exited(body):
	if body.name == "player":
		player_near = false
