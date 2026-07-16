extends StaticBody3D

var mime_scene = preload("res://mime.tscn")

func _on_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var new_mime = mime_scene.instantiate() as CharacterBody3D
				get_tree().current_scene.add_child(new_mime)
				new_mime.global_position = Vector3(5, 1, 0)
				new_mime.totem = self
