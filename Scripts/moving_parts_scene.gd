extends Control

var min_x_value : float = 216.0
var max_x_value : float = 1350.0

var min_y_value : float = 495.0
var max_y_value : float = 515.0

func _ready() -> void:
	EventBus.remove_stickman.connect(remove_stickman)
	EventBus.change_sky_appearance.connect(change_sky_appearance)
	randomize()
	
	for person in $parts.get_children():
		decide_initial_pos(person)
	
	move_the_stickmen()

func decide_initial_pos(person : Control):
	var rand_x_value = randf_range(min_x_value, max_x_value)
	var rand_y_value = randf_range(min_y_value, max_y_value)
	
	var random_position : Vector2 = Vector2(rand_x_value, rand_y_value)
	
	person.position = random_position

func move_the_stickmen():
	for person in $parts.get_children():
		animate_movement(person)

func animate_movement(person : Control):
	var time_in_seconds = randf_range(5.0, 12.0)
	
	var rand_x_value = randf_range(min_x_value, max_x_value)
	var rand_y_value = randf_range(min_y_value, max_y_value)
	
	var random_movement : Vector2 = Vector2(rand_x_value, rand_y_value)
	
	var movement_tween = create_tween()
	movement_tween.tween_property(person, "position", random_movement, 10.0)
	
	await get_tree().create_timer(time_in_seconds).timeout
	if person: animate_movement(person)

func remove_stickman():
	if $parts.get_child_count() == 1:
		EventBus.end_the_run.emit()
	
	var stickmen = $parts.get_children()
	var unlucky_person = stickmen.pick_random()
	
	unlucky_person.queue_free()
	
func change_sky_appearance(appearance : Color):
	$skyTexture.modulate = appearance
