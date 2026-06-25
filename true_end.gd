extends Control
var page = 0
var typing = false
var texts = [
	"友達：おーっす！テストどうだった？",
	"主人公：楽勝よ！あの資料があってほんとに助かったよ（笑）",
	"友達：だよなぁ。あれ作ってくれた人にはほんと感謝だわ。",
	"主人公：うん、でもその資料をバ先に忘れて\n取りに行ったら化け物がいたんだよ。",
	"友達：あぁ、あれね。",
	"友達：あれ会社の新しい掃除機らしいよ（笑）\n前のやつ壊れてて動かなかったじゃん",
	"主人公：......え？",
	"",
	"TRUE END",
	"『赤い果実』",
	"",
	"Enterキーでタイトルへ戻る"
]

@onready var label = $Label

func _ready():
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

		show_text(texts[page])

	if event.is_action_pressed("ui_accept"):
		get_tree().change_scene_to_file("res://title.tscn")
