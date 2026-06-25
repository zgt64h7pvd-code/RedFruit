extends CharacterBody3D

@onready var agent = $NavigationAgent3D
@onready var walk_anim = $Walk/AnimationPlayer
@onready var run_anim = $Run/AnimationPlayer
@onready var scream_anim = $Scream/AnimationPlayer
@onready var walk_model = $Walk
@onready var run_model = $Run
@onready var scream_model = $Scream

@export var start_disabled := false
@export var walk_speed := 3
@export var run_speed := 6

@export var vision_distance := 60
@export var lose_distance := 60
@export var vision_angle := 300

@export var route_path : NodePath

@onready var footstep_audio = $FootstepAudio

var patrol_points = []
var current_point = 0

var player = null
var intro_locked = true
var state = "WANDER"
var scream_timer := 0.0

var scream_started := false

var walk_sound = preload("res://Sound/プールサイドを歩く.mp3")
var run_sound = preload("res://Sound/プールサイドを走る.mp3")

func _ready():

	player = get_tree().get_first_node_in_group("player")

	walk_model.visible = true
	run_model.visible = false
	scream_model.visible = false
	
	var route = get_node(route_path)

	for child in route.get_children():
		patrol_points.append(child)

	run_anim.play("mixamo_com")
	walk_anim.play("mixamo_com")
	scream_anim.play("mixamo_com")
	
	if start_disabled:
		hide_enemy()


func _physics_process(delta):
	
	if intro_locked:
		velocity = Vector3.ZERO
		return

	if player == null:
		return

	match state:
		
		"WANDER":
			_patrol()


		"SCREAM":
			_scream(delta)

		"CHASE":
			_chase()


	_move()
	_update_footstep()
	


func _scream(delta):

	show_scream()

	velocity = Vector3.ZERO

	if not scream_started:
		scream_started = true
		scream_timer = 0.0

	scream_timer += delta

	if scream_timer >= 2.0:
		state = "CHASE"


func _chase():

	show_run()

	agent.target_position = player.global_position

	var env = get_tree().current_scene

	if env.final_chase:
		return

	if not _can_see_player():
		state = "WANDER"
		return

	if global_position.distance_to(player.global_position) > lose_distance:
		state = "WANDER"
		return

func _move():

	var next_pos = agent.get_next_path_position()

	var dir = next_pos - global_position
	dir.y = 0

	match state:

		"WANDER":
			if dir.length() > 0.1:
				velocity = dir.normalized() * walk_speed
			else:
				velocity = Vector3.ZERO

		"CHASE":
			if dir.length() > 0.1:
				velocity = dir.normalized() * run_speed
			else:
				velocity = Vector3.ZERO

		_:
			velocity = Vector3.ZERO

	if dir.length() > 0.1:
		look_at(global_position + dir, Vector3.UP)

	move_and_slide()


func _patrol():

	show_walk()

	var target = patrol_points[current_point]

	agent.target_position = target.global_position

	if global_position.distance_to(
		target.global_position
	) < 1.5:

		current_point += 1

		if current_point >= patrol_points.size():
			current_point = 0

	if _can_see_player():
		state = "SCREAM"
		scream_started = false

func _can_see_player() -> bool:

	var to_player = player.global_position - global_position
	var dist = to_player.length()

	if dist > vision_distance:
		return false

	var forward = -global_transform.basis.z

	var angle = rad_to_deg(
		acos(
			forward.normalized().dot(
				to_player.normalized()
			)
		)
	)

	if angle > vision_angle * 0.5:
		return false

	var space = get_world_3d().direct_space_state

	var query = PhysicsRayQueryParameters3D.create(
		global_position,
		player.global_position
	)

	var result = space.intersect_ray(query)

	if result and result.collider != player:
		return false

	return true


func show_walk():

	walk_model.visible = true
	run_model.visible = false
	scream_model.visible = false


func show_run():

	walk_model.visible = false
	run_model.visible = true
	scream_model.visible = false



func show_scream():

	walk_model.visible = false
	run_model.visible = false
	scream_model.visible = true


func _on_area_3d_body_entered(body):
	if body.name == "player":
		call_deferred("game_over")


func game_over():

	var env = get_tree().current_scene

	if env.game_over_started:
		return

	env.game_over_started = true

	get_tree().change_scene_to_file("res://gameover.tscn")
	
func hide_enemy():

	visible = false
	intro_locked = true
	process_mode = Node.PROCESS_MODE_DISABLED


func activate_enemy():

	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	intro_locked = false
	
func _update_footstep():

	if state == "WANDER" and velocity.length() > 0.1:

		if footstep_audio.stream != walk_sound:
			footstep_audio.stream = walk_sound
			footstep_audio.play()

		elif !footstep_audio.playing:
			footstep_audio.play()

	elif state == "CHASE" and velocity.length() > 0.1:

		if footstep_audio.stream != run_sound:
			footstep_audio.stop()
			footstep_audio.stream = run_sound
			footstep_audio.play()

		elif !footstep_audio.playing:
			footstep_audio.play()

	else:
		footstep_audio.stop()
		
		
