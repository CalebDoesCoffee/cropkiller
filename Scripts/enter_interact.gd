extends Control

@export var destination_scene : String

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("interact"):
		animate_scene_transition(destination_scene)

func animate_scene_transition(destination_scene : String):
	# I scrapped the animation here.. to-be-added soon!
	
	Global.current_scene_location = destination_scene
	if destination_scene == "res://Scenes/farm_main.tscn" or destination_scene == "res://Scenes/village.tscn": 
		EventBus.show_quick_travel_button.emit(true)
	else:
		EventBus.show_quick_travel_button.emit(false)
	
	EventBus.change_scene.emit(destination_scene)

func _on_area_2d_mouse_entered() -> void:
	$AnimatedSprite2D.modulate = Color(0.74, 0.74, 0.74, 0.361)

func _on_area_2d_mouse_exited() -> void:
	$AnimatedSprite2D.modulate = Color(1.0, 0.361, 0.957)
