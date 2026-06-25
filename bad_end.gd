extends Control

var page = 0
var typing = false

@onready var label = $Label
@onready var image = $TextureRect

var texts = [
	"友達：おーっす！テストどうだった？",

	"主人公：いやー、散々な結果だったよ。\nバ先に資料忘れてきちゃってさ……",

	"友達：うわー、それは残念だったね。",

	"主人公：うん、それもあるんだけど、\nバ先に化け物がいてさ。",

	"友達？：へー。",

	"友達？：それってもしかして……",

	"？？？：コンな顔じゃなカッタ？",

	"",

	"BAD END",

	"『置き忘れたもの』",

	"",

	"Enterキーでタイトルへ戻る"
]

func _ready():

	image.texture = preload("res://bad_end1.png.png")

	show_text(texts[0])


func show_text(text):

	typing = true
	label.text = ""

	for i in text.length():

		label.text += text[i]

		await get_tree().create_timer(0.03).timeout

	typing = false


func _input(event):

	if event is InputEventMouseButton and event.pressed:

		if typing:
			return

		page += 1

		if page >= texts.size():
			page = texts.size() - 1
			return

		if page == 6:

			label.visible = false

			await get_tree().create_timer(0.3).timeout

			image.texture = preload("res://bad_end.png.png")

			await get_tree().create_timer(0.2).timeout
			
			label.visible = true

		show_text(texts[page])

	if event.is_action_pressed("ui_accept"):

		get_tree().change_scene_to_file(
			"res://title.tscn"
		)
