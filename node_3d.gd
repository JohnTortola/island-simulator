extends Node3D

var mime_scene = preload("res://mime.tscn")
var food_scene = preload("res://food.tscn")
@onready
var camera = $Camera3D
@onready
var island = $NavigationRegion3D/Island
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var mouse_pos = event.position
				var ray_origin = camera.project_ray_origin(mouse_pos)
				var ray_end = ray_origin + camera.project_ray_normal(mouse_pos) * 1000
				var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
				var result = get_world_3d().direct_space_state.intersect_ray(query)
				
				if not result.is_empty() and result.collider == island:
					var x = result.position.x
					var z = result.position.z
					var new_food = food_scene.instantiate() as RigidBody3D
					get_tree().current_scene.add_child(new_food)
					print("Food spawned, is in food group: ", new_food.is_in_group("food"))
					new_food.global_position = Vector3(x, 15, z)
