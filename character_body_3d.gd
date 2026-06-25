extends CharacterBody3D

const SPEED = 5
const RUN_SPEED = 7
const MOUSE_SENSITIVITY = 0.003
var held_product = null
var nearby_box = null
var saved_camera_rotation : Vector3
var saved_player_rotation : Vector3
var has_document = false
var footstep_timer = 0.0
var is_final_chase = false

@onready var camera = $Camera3D
@onready var flashlight = $Camera3D/Flashlight
@onready var footstep_audio = $FootstepAudio
@onready var pickup_audio = $PickupAudio




func _ready():
	footstep_audio.stream = preload("res://Sound/学校の廊下を歩く.mp3")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	flashlight.visible = false
	add_to_group("player")
	

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)

		camera.rotation.x = clamp(
			camera.rotation.x,
			deg_to_rad(-90),
			deg_to_rad(90)
		)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("flashlight"):
		flashlight.visible = !flashlight.visible	
	if event.is_action_pressed("interact"):
		var collider = $Camera3D/RayCast3D.get_collider()

func _physics_process(delta):
	
	var env = get_tree().current_scene
	if env.intro_mode:
		return
	var direction = Vector3.ZERO

	if Input.is_key_pressed(KEY_W):
		direction -= transform.basis.z
	if Input.is_key_pressed(KEY_S):
		direction += transform.basis.z
	if Input.is_key_pressed(KEY_A):
		direction -= transform.basis.x
	if Input.is_key_pressed(KEY_D):
		direction += transform.basis.x
	if Input.is_action_just_pressed("interact"):

		if held_product != null and nearby_box != null:
			deliver_product()
		else:
			try_pickup()
		
	if Input.is_action_just_pressed("drop_item"):
		if held_product != null:

			held_product.drop()
			held_product = null



	direction = direction.normalized()

	var current_speed = SPEED

	if is_final_chase and Input.is_key_pressed(KEY_SHIFT):
		current_speed = RUN_SPEED
		footstep_audio.pitch_scale = 1.4
	else:
		footstep_audio.pitch_scale = 1.0

	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed

	move_and_slide()
	
	if direction != Vector3.ZERO and is_on_floor():
		if !footstep_audio.playing:
			footstep_audio.play()
	else:
		footstep_audio.stop()


func _on_area_3d_body_entered(body: Node3D) -> void:
	pass # Replace with function body.
func try_pickup():

	if held_product != null:
		return

	var space_state = get_world_3d().direct_space_state

	var from = camera.global_position
	var to = from + -camera.global_transform.basis.z * 10.0

	var query = PhysicsRayQueryParameters3D.create(from, to)

	var result = space_state.intersect_ray(query)

	if result:
	
		var obj = result.collider

		if obj:
			var product = obj.get_parent()

			if product.has_method("pickup"):
				product.pickup(self)
				pickup_audio.play()

			elif product.has_method("pickup_document"):
				product.pickup_document(self)
				pickup_audio.play()
				
func deliver_product():

	if held_product == null:
		return

	var env = get_tree().current_scene

	if held_product.product_name == env.get_current_target():

		held_product.queue_free()
		held_product = null

		print("納品完了")
		pickup_audio.play()


		env.current_target_index += 1
		env.update_target_label()
		
		if env.current_target_index == 2:
			env.activate_enemy2()

		if env.current_target_index == 4:
			env.activate_enemy3()
		if env.current_target_index >= env.target_products.size():
			env.exit_unlocked = true

			env.intro_label.text = "店内放送：納品を確認しました。\n出口のロックを解除します。"

			await get_tree().create_timer(3.0).timeout
			env.intro_label.modulate = Color.RED

			env.intro_label.text = "店内放送：これより１０秒後鬼が発狂モードに移行します。"

			await get_tree().create_timer(2.0).timeout

			env.intro_label.text = "店内放送：８"

			await get_tree().create_timer(1.0).timeout
			
			env.intro_label.text = "店内放送：7"

			await get_tree().create_timer(1.0).timeout

			env.intro_label.text = "店内放送：6"

			await get_tree().create_timer(1.0).timeout
			
			env.intro_label.text = "店内放送：5"

			await get_tree().create_timer(1.0).timeout
			env.intro_label.text = "店内放送：4"

			await get_tree().create_timer(1.0).timeout
			env.intro_label.add_theme_font_size_override("font_size", 48)
			env.intro_label.text = "店内放送：3"

			await get_tree().create_timer(1.0).timeout
			env.intro_label.text = "店内放送：2"

			await get_tree().create_timer(1.0).timeout
			
			env.intro_label.text = "店内放送：1"

			await get_tree().create_timer(1.0).timeout

			env.intro_label.text = ""

			env.start_final_chase()

		if env.current_target_index < env.target_products.size():
			print("次の商品:", env.get_current_target())
		
	
		
func force_look_y(angle_deg):

	var tween = create_tween()

	tween.tween_property(
		self,
		"rotation:y",
		deg_to_rad(angle_deg),
		1.0
	)

	await tween.finished
	
func force_look_at(pos):
	pass
	
	
