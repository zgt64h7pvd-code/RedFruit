extends Node3D

func pickup_document(player):

	player.has_document = true

	queue_free()
