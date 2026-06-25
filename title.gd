extends Node

@onready var rain_audio = $RainAudio

func _on_はじめる_pressed():
	get_tree().change_scene_to_file("res://story2.tscn")
