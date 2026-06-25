extends Node3D

@onready var fade = get_tree().current_scene.get_node("CanvasLayer/ColorRect")

func _on_area_3d_body_entered(body):

	if body.name != "player":
		return

	print("フェード開始")

	var tween = create_tween()

	tween.tween_property(
		fade,
		"color:a",
		1.0,
		5.0
	)

	await tween.finished

	print("フェード終了")

	if body.has_document:
		get_tree().change_scene_to_file("res://true_end.tscn")
	else:
		get_tree().change_scene_to_file("res://bad_end.tscn")
