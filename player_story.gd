extends CharacterBody3D

const SPEED = 4.0
const MOUSE_SENSITIVITY = 0.003

var held_product = null

@onready var camera = $Camera3D
@onready var footstep_audio = $FootstepAudio
@onready var flashlight = $Camera3D/Flashlight
@onready var pickup_audio = $PickupAudio

@onready var story_label = $"../../CanvasLayer/Control/StoryLabel"
@onready var controls_image = $"../../CanvasLayer/Control/ControlsImage"
@onready var confirm_panel = $"../../CanvasLayer/ConfirmPanel"

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	footstep_audio.stream = preload("res://Sound/学校の廊下を歩く.mp3")
	flashlight.visible = false
	controls_image.visible = false
	confirm_panel.visible = false
	
	story_label.text = ""
	start_story()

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
		
	if event.is_action_pressed("interact"):
		interact()
		
	if event.is_action_pressed("flashlight"):
		flashlight.visible = !flashlight.visible


func _physics_process(delta):
	var direction = Vector3.ZERO

	if Input.is_key_pressed(KEY_W):
		direction -= transform.basis.z
	if Input.is_key_pressed(KEY_S):
		direction += transform.basis.z
	if Input.is_key_pressed(KEY_A):
		direction -= transform.basis.x
	if Input.is_key_pressed(KEY_D):
		direction += transform.basis.x

	direction = direction.normalized()

	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	
	if !door_menu_open:
		if Input.is_action_just_pressed("interact"):
			try_pickup()

	if Input.is_action_just_pressed("drop_item"):
		if held_product != null:
			held_product.drop()
			held_product = null

	move_and_slide()

	if direction != Vector3.ZERO and is_on_floor():
		if !footstep_audio.playing:
			footstep_audio.play()
	else:
		footstep_audio.stop()
		
func interact():
	var collider = $Camera3D/RayCast3D.get_collider()

	if collider == null:
		return

	if collider.is_in_group("door"):
		show_door_menu()
	
func start_story():
	await show_message("あ！やばっ！", 3.0)
	await show_message("大学の資料をバイト先に置き忘れちゃった！", 4.0)
	await show_message("あれがないと明日の授業落単しちゃうよ…", 4.0)
	await show_message("大内丸店長にも許可とれたし行くか…", 3.0)

	await get_tree().create_timer(6.0).timeout

	
	controls_image.visible = true
	controls_image.modulate.a = 0.5

	hide_controls()

	await show_message("準備ができたらバイト先に向かおう。", 3.0)

	story_label.text = ""
	
	
func show_message(text, wait_time):

	story_label.text = ""

	for c in text:
		story_label.text += c
		await get_tree().create_timer(0.05).timeout

	await get_tree().create_timer(wait_time).timeout
	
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
				
func hide_controls():
	await get_tree().create_timer(20.0).timeout

	var tween = create_tween()
	tween.tween_property(controls_image, "modulate:a", 0.0, 1.5)

	await tween.finished
	controls_image.visible = false
	
var door_menu_open = false

func show_door_menu():

	if door_menu_open:
		return

	door_menu_open = true

	confirm_panel.visible = true

	while Input.is_action_pressed("interact"):
		await get_tree().process_frame

	while true:

		await get_tree().process_frame

		if Input.is_action_just_pressed("interact"):

			get_tree().change_scene_to_file("res://main.tscn")
			return

		if Input.is_action_just_pressed("drop_item"):

			confirm_panel.visible = false
			door_menu_open = false
			return
