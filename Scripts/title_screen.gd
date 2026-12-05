extends Control

func _ready() -> void:
	AudioServer.set_bus_volume_db(0, 50.0)
	Global.is_daytime = true

func _on_play_button_pressed() -> void:
	EventBus.change_scene.emit("res://Scenes/hint_scene.tscn") # this is ran before the farm_main.tscn for order purposes -- it will be loaded, but not primary to pickup EventBus signals.
	EventBus.change_scene.emit("res://Scenes/farm_main.tscn")

func _on_settings_button_pressed() -> void:
	if $Settings.visible:
		$Settings.visible = false
	else:
		$Settings.visible = true
		
func _on_exit_button_pressed() -> void:
	$"..".get_parent().queue_free()

var font_color_normal : Color = Color(0.21, 0.149, 0.145, 1.0)

func _on_play_button_mouse_entered() -> void:
	$buttons/playButton.add_theme_color_override("font_color", font_color_normal)

func _on_settings_button_mouse_entered() -> void:
	$buttons/settingsButton.add_theme_color_override("font_color", font_color_normal)

func _on_exit_button_mouse_entered() -> void:
	$buttons/exitButton.add_theme_color_override("font_color", font_color_normal)
