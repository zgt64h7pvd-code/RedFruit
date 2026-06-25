extends Node3D

@export var product_name = ""
@export var held_scale = Vector3(1, 1, 1)

@onready var marker = $Label3D

var player_in_range = false

func _ready():
	marker.visible = false
	add_to_group("product")


func _on_area_3d_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = true


func _on_area_3d_body_exited(body):
	if body.is_in_group("player"):
		player_in_range = false

func pickup(player):

	$RigidBody3D.linear_velocity = Vector3.ZERO
	$RigidBody3D.angular_velocity = Vector3.ZERO

	player.held_product = self

	$RigidBody3D.freeze = true
	$RigidBody3D/CollisionShape3D.disabled = true

	var hold_point = player.get_node("Camera3D/HoldPoint")

	reparent(hold_point)

	position = Vector3.ZERO
	rotation = Vector3.ZERO

	# 追加
	$RigidBody3D.position = Vector3.ZERO
	$RigidBody3D.rotation = Vector3.ZERO

	scale = held_scale

func drop():

	var world = get_tree().current_scene

	var player = get_parent().get_parent()

	reparent(world)

	global_position = player.global_position - player.global_transform.basis.z * 1.5

	$RigidBody3D/CollisionShape3D.disabled = false

	$RigidBody3D.freeze = false

	# 前に少し飛ばす
	$RigidBody3D.linear_velocity = -player.global_transform.basis.z * 3.0
	scale = Vector3.ONE
	$RigidBody3D.scale = Vector3.ONE
	print($RigidBody3D.global_position)
