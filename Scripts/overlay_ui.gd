extends CanvasLayer

var currently_daytime : bool = true
var allowed_to_travel : bool = true
signal fade_to_black_finished

func _ready() -> void:
	EventBus.end_the_run.connect(end_the_run)
	EventBus.lessen_panic_percentage.connect(lessen_panic_percentage)
	EventBus.check_if_player_can_trade.connect(check_if_player_can_trade)
	EventBus.get_amount_of_item_by_name.connect(get_amount_of_item_by_name)
	EventBus.obtain_item.connect(obtain_item)
	EventBus.consume_item.connect(consume_item)
	EventBus.progress_day.connect(progress_day)
	EventBus.show_quick_travel_button.connect(toggle_quick_travel_visibility)
	EventBus.refresh_UI_variables.connect(refresh_vars)
	
	EventBus.progress_day.emit(true, true)
	refresh_vars(true, false , true)
	$rightBar/rightBarContainer/panicStat/value.value = Global.chance_to_live_range
	
	EventBus.obtain_item.emit(load("res://Assets/Static/Items/seeds.png"), 20, "seeds", true)
	EventBus.obtain_item.emit(load("res://Assets/Static/Items/watering_can.png"), 1, "watering_can", true)
	EventBus.obtain_item.emit(load("res://Assets/Static/Items/hoe.png"), 1, "hoe", true)
	EventBus.obtain_item.emit(load("res://Assets/Static/Items/shovel.png"), 1, "shovel", true)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"): # this is the "escape" button
		if $Settings.visible:
			$Settings.visible = false
		else:
			$Settings.visible = true

func fade_unfade():
	$transitionRect.visible = true
	var fade_on = create_tween()
	fade_on.set_trans(Tween.TRANS_QUINT)
	fade_on.tween_property($transitionRect, "color", Color(0,0,0,1), 0.5)
	
	await fade_on.finished
	fade_to_black_finished.emit()
	var fade_off = create_tween()
	fade_off.set_trans(Tween.TRANS_QUINT)
	fade_off.tween_property($transitionRect, "color", Color(0.0, 0.0, 0.0, 0.0), 1.0)
	await fade_off.finished
	$transitionRect.visible = false

func end_the_run():
	EventBus.change_sky_appearance.emit(Color(0.17, 0.083, 0.07, 1.0))
	
	var fade_rect = ColorRect.new()
	fade_rect.color = Color(0,0,0,0)
	fade_rect.size = Vector2i(1920, 1080)
	
	add_child(fade_rect)
	
	var fade_to_black = create_tween()
	fade_to_black.tween_property(fade_rect, "color", Color(0,0,0,1), 8.0)
	
	await fade_to_black.finished
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
	fade_rect.queue_free()

var day_texture = load("res://Assets/Static/UI/Daytime.png")
var night_texture = load("res://Assets/Static/UI/Nighttime.png")

func progress_day(to_night : bool, just_updating : bool = false):
	if just_updating:
		if Global.is_daytime == true:
			$leftBar/leftBarContainer/time_label.text = "Daytime"
		else:
			$leftBar/leftBarContainer/time_label.text = "Nighttime"
		return
		
	elif to_night:
		EventBus.main_farm_texture_change.emit(true)
		$overlay_texture.modulate = Color(0.561, 0.627, 0.729)
		
		%weather_symbol.texture = night_texture
		$leftBar/leftBarContainer/time_label.text = "Nighttime"
		Global.is_daytime = false
		
	else: # to_day:
		%weather_symbol.texture = day_texture
		$leftBar/leftBarContainer/time_label.text = "Daytime"
		Global.is_daytime = true
		Global.current_day += 1 # advances the "calendar day"
		refresh_vars(true)
		
		EventBus.remove_stickman.emit() # kills off one villager at the start of this (new) round
		
		await get_tree().create_timer(2.5).timeout
		Global.chance_to_live_range += 5 # panic increases by this percent each day
		if Global.chance_to_live_range >= 100.0:
			end_the_run()
		animate_panic_bar(Global.chance_to_live_range, Color(0.62, 0.13, 0.13, 1.0))

func lessen_panic_percentage(value : float):
	Global.chance_to_live_range -= value
	print("the global now equals : ",Global.chance_to_live_range)
	animate_panic_bar(Global.chance_to_live_range, Color(0.394, 0.703, 0.62, 1.0))

var default_panic_color = Color(0.188, 0.188, 0.188, 0.729)

func animate_panic_bar(new_percent_value : float, color_to_modulate : Color = default_panic_color):
	if not color_to_modulate == default_panic_color: # fade into color
		var panic_color = create_tween()
		panic_color.tween_property($rightBar/rightBarContainer/panicStat/value.get_theme_stylebox("fill"), "bg_color", color_to_modulate, 0.5)
	
	var animate_panic = create_tween()
	animate_panic.set_trans(Tween.TRANS_QUINT)
	animate_panic.tween_property($rightBar/rightBarContainer/panicStat/value, "value", new_percent_value, 2.0)
	
	if not color_to_modulate == default_panic_color: # fade out of color
		await animate_panic.finished
		var panic_color = create_tween()
		panic_color.tween_property($rightBar/rightBarContainer/panicStat/value.get_theme_stylebox("fill"), "bg_color", default_panic_color, 0.5)

func refresh_vars(update_day : bool = false, update_weather : bool = false, update_inventory : bool = false):
	if update_day:
		%day_number.text = "Day " + str(Global.current_day)
			
	if update_inventory: EventBus.refresh_item_vars.emit()
	
	
func consume_item(item_name : String, amount : int):
	var returned_item_by_name = get_item_by_name(item_name)
	if not returned_item_by_name:
		print("NOT returned item by name in function 'consume_item'.")
		return
	var held_amount_returned = int(returned_item_by_name.held_amount)
	var new_amount = str(held_amount_returned - amount)
	returned_item_by_name.held_amount = new_amount
	
	if int(new_amount) <= 0:
		remove_item(returned_item_by_name)
		
	commit_info_to_inventory_global(item_name, amount, true)
	EventBus.refresh_item_vars.emit()

func remove_item(item_as_child):
	print("Removed item from inventory: ",item_as_child.item, " (was consumed)")
	item_as_child.item = ""
	item_as_child.texture = null
	item_as_child.held_amount = 0
	
	item_as_child.visible = false

func obtain_item(texture : Texture2D, amount : int, item_name : String, is_tool : bool = false):
	var usable_item_slot = get_first_usable_item_slot()
	if not usable_item_slot:
		return
	usable_item_slot.visible = true
	
	usable_item_slot.item = item_name
	usable_item_slot.texture = texture
	usable_item_slot.held_amount = amount
	usable_item_slot.is_tool = is_tool
	
	commit_info_to_inventory_global(item_name, amount)
	EventBus.refresh_item_vars.emit()

func commit_info_to_inventory_global(item_name_to_commit : String, amount_to_commit : int, consume : bool = false):
	if consume:
		Inventory.current_items_and_amounts[item_name_to_commit] -= amount_to_commit
		return
	Inventory.current_items_and_amounts.get_or_add(item_name_to_commit, amount_to_commit)

func get_first_usable_item_slot():
	for child in $rightBar/rightBarContainer/itemsContainer.get_children():
		if not child.get("item"): # if item isn't named by its "item name" export var:
			return child

func get_item_by_name(item_name : String):
	for child in $rightBar/rightBarContainer/itemsContainer.get_children():
		var recieved_item_name = child.get("item")
		if recieved_item_name == item_name: # if item fits the item name we're searching for in the passed String:
			return child
		else: pass

func get_amount_of_item_by_name(item_name : String):
	for child in $rightBar/rightBarContainer/itemsContainer.get_children():
		var recieved_item_amount = child.get("held_amount")
		return recieved_item_amount
		
func check_if_player_can_trade(item_name_to_give : String):
	for child in $rightBar/rightBarContainer/itemsContainer.get_children():
		var recieved_item_name = child.get("item")
		if recieved_item_name == item_name_to_give: # if item fits the item name we're searching for in the passed String:
			print("Yes, the player has the tradeable item.")
			Global.player_can_trade = true
			remove_item(child)

func toggle_quick_travel_visibility(visiblility : bool):
	%travelButton.visible = visiblility

func _on_travel_button_pressed() -> void:
	if not allowed_to_travel:
		print("'allowed to travel' is set to false right now.")
		return
	
	elif Global.current_scene_location == "res://Scenes/farm_main.tscn": # if you're at the farm, you can travel to the village
		EventBus.change_scene.emit("res://Scenes/village.tscn")
		Global.current_scene_location = "res://Scenes/village.tscn"
		
	elif Global.current_scene_location == "res://Scenes/village.tscn": # if you're at the village, you can travel to the farm
		EventBus.change_scene.emit("res://Scenes/farm_main.tscn")
		Global.current_scene_location = "res://Scenes/farm_main.tscn"
		EventBus.progress_day.emit(true) # to night: true
		
		if not Global.is_daytime:
			%travelButton.modulate = Color(0.13, 0.251, 0.42, 0.353)
			$leftBar/sleepButton.modulate = Color(1.0, 1.0, 1.0, 1.0)
			$leftBar/sleepButton.disabled = false
			allowed_to_travel = false
			
	refresh_vars(true, false, false)

func _on_sleep_button_pressed() -> void:
	$leftBar/sleepButton.modulate = Color(1.0, 1.0, 1.0, 0.0)
	fade_unfade()
	await fade_to_black_finished
	# what should occur in the new day
	EventBus.progress_day.emit(false) # to night: false
	%travelButton.modulate = Color(1.0, 1.0, 1.0, 1.0)
	allowed_to_travel = true
	EventBus.attempt_to_grow_crop.emit()
	
	EventBus.main_farm_texture_change.emit(false)
	$overlay_texture.modulate = Color(1.0, 1.0, 1.0, 1.0)
	


func _on_travel_button_mouse_entered() -> void:
	%travelButton.modulate = Color(0.59, 0.295, 0.295, 0.718)
func _on_travel_button_mouse_exited() -> void:
	%travelButton.modulate = Color(1,1,1,1)
