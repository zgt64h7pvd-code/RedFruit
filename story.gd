extends Control

@onready var fade = $FadeRect

var page = 0

var texts = [
	"あ、いっけね！\nバイト先に明日大学で使う資料忘れた！",
	"○○さんから無事に許可ももらったし行くか。",
]

@onready var label = $Label

func _ready():
	show_text(texts[0])

var typing = false

func show_text(text):

	typing = true
	label.text = ""

	for i in text.length():

		label.text += text[i]

		await get_tree().create_timer(0.04).timeout

	typing = false

func _input(event):

	if event is InputEventMouseButton and event.pressed:

		if typing:
			return

		page += 1

		if page >= texts.size():

			var tween = create_tween()

			tween.tween_property(
				fade,
				"color:a",
				1.0,
				4.0
			)

			await tween.finished

			get_tree().change_scene_to_file("res://Main.tscn")

			return

		show_text(texts[page])
