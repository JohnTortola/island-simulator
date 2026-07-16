extends CharacterBody3D

@onready
var nav_agent = $NavigationAgent3D
@onready
var label3D = $Label3D
@export var totem: Node3D

const SPEED = 4.0
const JUMP_VELOCITY = 4.5

var last_checked_position = Vector3.ZERO
var stuck_check_timer = 0.0
const STUCK_CHECK_INTERVAL = 3.0
const STUCK_DISTANCE_THRESHOLD = 1.0

var current_food: Node3D = null
var hunger = 0.0
var hunger_check_timer = 0.0
const HUNGER_INCREASE_RATE = 1.0
const HUNGER_THRESHOLD = 10.0
const HUNGER_CHECK_INTERVAL = 3.0

var idle_timer = 0
var idle_threshold = 0

enum State {WANDERING, SEEKING_FOOD, IDLE}
var current_state = State.WANDERING

func choose_behaviour(delta: float) -> void:
	match current_state:
		State.WANDERING:
			get_coords()
		State.SEEKING_FOOD:
			seeking_food(delta)


func get_coords() -> void:
	var map = nav_agent.get_navigation_map()
	var attempts = 0
	while true:
		var x = randf_range(-25,25)
		var z = randf_range(-25,25)
		var y = global_position.y
		
		var target_point = Vector3(x,y,z)
		var candidate_point = Vector2(x,z)
		var closest_point_3d = NavigationServer3D.map_get_closest_point(map, target_point)
		var closest_point = Vector2(closest_point_3d.x, closest_point_3d.z)
		
		var totem_pos = Vector2(totem.global_position.x, totem.global_position.z)
		
		#print(candidate_point, " vs ", closest_point, " = ", candidate_point.distance_to(closest_point))
		
		if candidate_point.distance_to(closest_point) < 0.3 and candidate_point.distance_to(totem_pos) > 5:
			nav_agent.target_position = target_point
			#print(candidate_point, " vs ", totem_pos, " = ", candidate_point.distance_to(totem_pos))
			break
		attempts+=1
		
		if attempts > 10:
			break


func seeking_food(delta: float) -> void:
	var all_food = get_tree().get_nodes_in_group("food")
	var best_food = null
	var best_distance = INF
	print("seeking food " + str(all_food.size()))
	
	for food in all_food:
		if global_position.distance_to(food.global_position) < best_distance:
			best_distance = global_position.distance_to(food.global_position)
			best_food = food
	
	if best_food == null:
		current_state = State.WANDERING
		choose_behaviour(delta)
	else:
		current_food = best_food
		nav_agent.target_position = best_food.global_position


func food_arrived(delta: float) -> void:
	if current_food != null:
		hunger -= 10.0
		current_food.queue_free()
		print("I ATE FOOD " + str(hunger))
	current_food = null
	current_state = State.IDLE
	choose_behaviour(delta)


func idle(delta: float) -> void:
	#print("REAL_MS: ", Time.get_ticks_msec(), " | idle_timer: ", idle_timer, " | threshold: ", idle_threshold)
	if idle_timer >= idle_threshold:
		if hunger > HUNGER_THRESHOLD and current_state == State.IDLE:
			print("IS HUNGRY (idle)")
			current_state = State.SEEKING_FOOD
		else:
			current_state = State.WANDERING
		print("NOT IDLE ANYMORE")
		idle_threshold = randf_range(0,10)
		idle_timer = 0
		choose_behaviour(delta)
	idle_timer+=delta


func wander_arrived(delta: float) -> void:
	current_state = State.IDLE
	choose_behaviour(delta)


func on_arrival(delta: float) -> void:
	match current_state:
		State.WANDERING:
			wander_arrived(delta)
		State.SEEKING_FOOD:
			food_arrived(delta)
		State.IDLE:
			pass


func is_hungry(delta: float) -> void:
	label3D.text = "Hunger: " + str(100 - hunger)
	if hunger_check_timer >= HUNGER_CHECK_INTERVAL:
		hunger+=HUNGER_INCREASE_RATE
		hunger_check_timer = 0.0
	hunger_check_timer += delta
	
	if hunger > HUNGER_THRESHOLD and current_state == State.IDLE:
		print("IS HUNGRY (hungry)")
		current_state = State.SEEKING_FOOD
		choose_behaviour(delta)
	hunger_check_timer += delta


func is_stuck(delta: float) -> void:
	if stuck_check_timer >= STUCK_CHECK_INTERVAL:
		if last_checked_position.distance_to(global_position) < STUCK_DISTANCE_THRESHOLD:
			choose_behaviour(delta)
			#print("MIME UNSTUCK")
		stuck_check_timer = 0.0
		last_checked_position = global_position
	stuck_check_timer += delta


func move_towards_target(next_pos: Vector3) -> void:
		var direction = (next_pos - global_position).normalized()
		nav_agent.set_velocity(direction * SPEED)
		look_at(Vector3(next_pos.x, global_position.y, next_pos.z))


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	is_stuck(delta)
	#print("hunger" + str(hunger))
	is_hungry(delta)
	
	if current_state == State.IDLE:
		idle(delta)
	
	if nav_agent.is_navigation_finished() == true:
		on_arrival(delta)
		#print("NAV FINISHED")
	
	if current_state != State.IDLE:
		move_towards_target(nav_agent.get_next_path_position())


#MOVE WHILE AVOIDING OBSTACLES
func _on_navigation_agent_3d_velocity_computed(safe_velocity: Vector3) -> void:
	velocity.x = safe_velocity.x
	velocity.z = safe_velocity.z
	move_and_slide()


func _on_mouse_entered() -> void:
	label3D.visible = true
	pass # Replace with function body.


func _on_mouse_exited() -> void:
	label3D.visible = false
	pass # Replace with function body.
