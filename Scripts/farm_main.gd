extends Control

signal introduction_is_over

var general_dialogue_file = load("res://Dialogue/gameplay.dialogue")

func _ready() -> void:
	Global.current_scene_location = "res://Scenes/farm_main.tscn"
	
	EventBus.main_farm_texture_change.connect(change_texture)
	
	$cover_overlay.visible = true
	play_introduction()
	
	await introduction_is_over
	DialogueManager.show_dialogue_balloon(general_dialogue_file, "begin_game")

func play_introduction():
	DialogueManager.show_dialogue_balloon(general_dialogue_file, "introduction")
	await DialogueManager.dialogue_ended
	
	var fade_tween = create_tween()
	fade_tween.tween_property($cover_overlay/fadeRect, "modulate:a", 0, 3.0)
	await fade_tween.finished
	$cover_overlay.queue_free()
	introduction_is_over.emit()

var main_day_texture = load("res://Assets/Static/UI/Main_Scene.png")
var main_night_texture = load("res://Assets/Static/UI/Main_Scene_Dark.png")

func change_texture(to_night : bool):
	if to_night:
		$main_texture.texture = main_night_texture
		$main_texture.modulate = Color(0.357, 0.4, 0.47, 1.0)
	else:
		$main_texture.texture = main_day_texture
		$main_texture.modulate = Color(1,1,1,1)
