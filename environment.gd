extends Node3D

@export var world_environment: WorldEnvironment
@export var cloud_speed: float = 0.05
@onready var intro_label = $CanvasLayer/IntroLabel
@onready var intro_camera = $StoreIntro/Camera3D
@onready var player_camera = $player/Camera3D
@onready var fade = $CanvasLayer/FadeRect
@onready var player = $player
@onready var enemy = $Enemy
@onready var speaker_camera = $SpeakerCamera
@onready var delivery_box_camera = $DeliveryBoxCamera
@onready var enemy2 = $Enemy2
@onready var enemy3 = $Enemy3
@onready var lock_audio = $LockAudio
@onready var run_label = $CanvasLayer/run
@onready var rain_audio = $RainAudio

var intro_mode = true
var time_passed: float = 0.0
var exit_unlocked = false
var got_document = false
var game_started = false
var final_chase = false
var game_over_started = false


func _ready():

	update_target_label()
	
	enemy2.visible = false
	enemy3.visible = false
	run_label.visible = false

	enemy2.process_mode = Node.PROCESS_MODE_DISABLED
	enemy3.process_mode = Node.PROCESS_MODE_DISABLED

	intro_camera.current = true

	await get_tree().create_timer(1.0).timeout

	intro_label.text = "うわ…閉店後はなんか薄気味悪いな…\n懐中電灯持ってきていて助かった。"

	await get_tree().create_timer(4.0).timeout

	intro_label.text = "早く資料だけ取って帰ろう。"

	await get_tree().create_timer(3.0).timeout

	await fade_to_black()
	
	fade.color.a = 0.0

	player.global_position = Vector3(16.5,1,28)

	player_camera.current = true
	var tween = create_tween()
	tween.tween_property(rain_audio, "volume_db", -40, 2.0)

	await tween.finished

	rain_audio.stop()
		
	lock_audio.play()
	intro_label.text = ""

	await get_tree().create_timer(0.3).timeout

	intro_label.text = "ん？"

	await get_tree().create_timer(1.5).timeout

	intro_label.text = "は？！なんで鍵が閉まった？"

	await get_tree().create_timer(2.0).timeout

	intro_label.text = "..."

	await get_tree().create_timer(1.5).timeout

	intro_label.text = "ひたっ"

	await get_tree().create_timer(0.8).timeout

	intro_label.text = "ひたっ"

	await get_tree().create_timer(0.8).timeout

	intro_label.text = "ひたっ"

	await get_tree().create_timer(0.8).timeout
	
	intro_label.text = ""

	await player.force_look_y(90)

	await get_tree().create_timer(0.5).timeout

	enemy.global_position = $EnemyRevealPoint.global_position

	intro_label.text = "な、なんだあれ！"

	await get_tree().create_timer(2.0).timeout

	intro_label.text = "と、とりあえず倉庫に逃げよう！"

	await get_tree().create_timer(2.5).timeout

	intro_label.text = ""
	
	enemy.intro_locked = false

	intro_mode = false

func _process(delta: float) -> void:
	if not world_environment:
		return

	time_passed += delta * cloud_speed

	if world_environment.environment and world_environment.environment.sky:
		var sky_mat = world_environment.environment.sky.sky_material as PanoramaSkyMaterial
		if sky_mat and sky_mat.panorama is NoiseTexture2D:
			var noise_tex = sky_mat.panorama as NoiseTexture2D
			noise_tex.noise.offset = Vector3(time_passed, 0, time_passed * 0.5)

var target_products = [
	"ロエアル",
	"核参",
	"霧鳥の水",
	"疑惑の刻",
	"スペルミナ",
	"お得なクーポン"
]

var current_target_index = 0

func get_current_target():
	return target_products[current_target_index]
	
func update_target_label():

	var label = $CanvasLayer/TargetLabel

	if !game_started:
		label.text = ""
		return

	if current_target_index < target_products.size():
		label.text = "次の商品：" + get_current_target()
	else:
		label.text = "全商品納品完了"

	for product in get_tree().get_nodes_in_group("product"):

		product.marker.visible = false

		if current_target_index < target_products.size():

			if product.product_name == get_current_target():
				product.marker.visible = true

func fade_to_black():

	fade.color.a = 0.0

	var tween = create_tween()

	tween.tween_property(
		fade,
		"color:a",
		1.0,
		3.0
	)

	await tween.finished
	
func start_warehouse_event():

	intro_mode = true
	
	intro_label.text = "はぁ…はぁ…"

	await get_tree().create_timer(2.0).timeout

	intro_label.text = "なんだったんだあれ..."

	await get_tree().create_timer(2.5).timeout

	intro_label.text = "出口も閉まってるし、どうすればいいんだ..."

	await get_tree().create_timer(3.0).timeout
	
	speaker_camera.current = true
	
	intro_label.text = "店内放送：いらっしゃいませ、お客様。"
	
	await get_tree().create_timer(4.0).timeout
	
	intro_label.text = "店内放送：今からお客様にはお題の商品を１つずつ持ってきてもらいます。"

	await get_tree().create_timer(4.0).timeout
	
	delivery_box_camera.current = true
	
	intro_label.text = "店内放送：持ってきたものはそこの箱に納品してください。"

	await get_tree().create_timer(4.0).timeout

	intro_label.text = "店内放送：６つの商品を納品することでドアが解錠します。"

	await get_tree().create_timer(4.0).timeout

	intro_label.text = "店内放送：時間をかけるほど鬼の数も増えるので注意してください。"

	await get_tree().create_timer(4.0).timeout

	intro_label.text = "店内放送：ルール説明は以上です。"

	await get_tree().create_timer(3.0).timeout
	
	player_camera.current = true

	intro_label.text = ""
	
	game_started = true

	update_target_label()

	intro_mode = false
	
func activate_enemy2():
	enemy2.visible = true
	enemy2.process_mode = Node.PROCESS_MODE_INHERIT
	enemy2.intro_locked = false

func activate_enemy3():
	enemy3.visible = true
	enemy3.process_mode = Node.PROCESS_MODE_INHERIT
	enemy3.intro_locked = false
	
func start_final_chase():
	var player = get_tree().get_first_node_in_group("player")
	
	run_label.visible = true

	await get_tree().create_timer(3.0).timeout

	var tween = create_tween()
	tween.tween_property(run_label, "modulate:a", 0.0, 1.5)

	await tween.finished

	run_label.visible = false
	run_label.modulate.a = 1.0

	final_chase = true

	enemy.state = "CHASE"
	enemy2.state = "CHASE"
	enemy3.state = "CHASE"
