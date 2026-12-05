extends Control

var actions_to_plant = { 
	1: { "times_watered_in_last_day": 0 },
	2: { "necessary_resource_for_plant": "" },
	3: { "carnivorous_feeding": "" },
}

var growing_stage : int = 0 # "0" means that it isn't planted, "1" means that it is just planted, "-1" means that it's a dead crop
var tile_ready_for_seeds : bool = false # has a hoe been used on the tile yet?
var is_susceptible_to_random_death : bool = true

func _ready() -> void:
	randomize()
	EventBus.attempt_to_grow_crop.connect(grade_list)
	EventBus.refresh_UI_variables.emit(false, false, true)
	$AnimationPlayer.current_animation = "bob"

func _on_texture_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"): 
		on_clicked()

func on_clicked():
	if Global.currently_held_tool == "shovel":
		tile_ready_for_seeds = false
		growing_stage = 0
		$texture.texture = load("res://Assets/Static/Crop/stage-1.png")
		$texture.modulate = Color(1,1,1,1)
	
	if growing_stage == 0 and tile_ready_for_seeds:
		if not Inventory.current_items_and_amounts["seeds"] or not Global.currently_held_tool == "seeds":
			print("Out of seeds.")
			return
		
		EventBus.consume_item.emit("seeds", 1)
		growing_stage = 1 # planted the seed
		$texture.texture = load("res://Assets/Static/Crop/stage-2.png")
		
		EventBus.refresh_UI_variables.emit(false, false, true)
		
	elif growing_stage == -1: print("This crop is dead.")
	elif growing_stage > 0: # if already planted:
		if Global.currently_held_tool == "":
			return
		else:
			match Global.currently_held_tool:
				"watering_can":
					actions_to_plant[1]["times_watered_in_last_day"] += 1
					$texture.modulate = Color(0.095, 0.113, 0.194, 1.0)
					#print("Watered the tile once (", (actions_to_plant[1]["times_watered_in_last_day"]), ")")
				"Magic Compost":
					print("magic compost")
					actions_to_plant[1]["necessary_resource_for_plant"] = "Magic Compost"
					
	elif not tile_ready_for_seeds:
		if Global.currently_held_tool == "hoe":
			tile_ready_for_seeds = true
			$texture.modulate = Color(1.0, 1.0, 1.0, 1.0)
			print("Used hoe on the tile, it's now ready for seeds.")

func advance_crop_grow_stage(random : bool, count : int, panic_affect_percent : float):
	if not self.visible or growing_stage == 0:
		return
	var chance = random_percent_chance()
	if chance > Global.chance_to_live_range and is_susceptible_to_random_death:
		kill_crop()
		return
	else: # if the crop survived:
		print("crop survived, determining the panic via. the dictionary - ",panic_affect_percent)
		EventBus.lessen_panic_percentage.emit(panic_affect_percent)
		pass
	
	if random:
		var rand_count = random_value()
		growing_stage += rand_count
		
	else:
		growing_stage += count
	
	plant_appearance()

func random_value():
	var value = randi_range(0,3)
	return value

func random_percent_chance():
	var percent_value = randf_range(0, 100)
	return percent_value

func plant_appearance():
	match growing_stage: # these 'modulates' will be replaced with the textures of the growth stages 
		0:
			pass
		1:
			$texture.texture = load("res://Assets/Static/Crop/stage-2.png")
		2:
			$texture.texture = load("res://Assets/Static/Crop/stage-3.png")
		3:
			$texture.texture = load("res://Assets/Static/Crop/stage-4.png")

func kill_crop():
	var dying_tween = create_tween()
	dying_tween.tween_property($texture, "modulate", Color(0.0, 0.0, 0.0, 0.3), 1.0)
	
	growing_stage = -1

#region Hint System

func grade_list():
	if not growing_stage >= 1:
		return
	for number in range(1, PlantRequirements.requirements_dict.size() + 1):
		var check_result_passed = check_if_need_is_met(number)
		if check_result_passed:
			print("check_result_passed == true")
		elif not check_result_passed:
			print("List ended at ",number)
			
			#if not PlantRequirements.requirements_dict[number]["dialogue_already_sent"]:
				#PlantRequirements.requirements_dict[number]["dialogue_already_sent"] = true
			
			EventBus.send_hint_dialogue.emit(PlantRequirements.requirements_dict[number]["actual_hint_dialogue"])
			
			var panic_affect_percent = PlantRequirements.requirements_dict[number]["panic_affect_percent"]
			
			if not PlantRequirements.requirements_dict[number]["villager_with_the_item"] == "":
				print(PlantRequirements.requirements_dict[number]["villager_with_the_item"]," has showed up.")
				EventBus.make_villager_appear.emit(PlantRequirements.requirements_dict[number]["villager_with_the_item"])
			
			check_for_plant_update(5) # change me!!! from 5 to number
			
			advance_crop_grow_stage(false, 1, panic_affect_percent)
			
			return


func check_if_need_is_met(var_number_in_dict : int) -> bool:
	var check_result = actions_to_plant[var_number_in_dict].values()[0]
	var actual_requirement = PlantRequirements.requirements_dict[var_number_in_dict].values()[0]
	
	if check_result == actual_requirement: return true
	else: return false

func check_for_plant_update(number : int):
	match number:
		4:
			is_susceptible_to_random_death = false
			$texture.texture = load("res://caleb.jpg") # replace with carnivorous texture
		5:
			for range_item in (range(1,4)):
				if Global.produced_farm_items[range_item].values()[0] == true:
					pass
				elif Global.produced_farm_items[range_item].values()[0] == false:
					Global.produced_farm_items[range_item][Global.produced_farm_items[range_item].keys()[0]] = true
					print(Global.produced_farm_items[range_item].keys()[0])
					match Global.produced_farm_items[range_item].keys()[0]:
						"relic":
							EventBus.obtain_item.emit(load("res://Assets/Static/Items/relic.png"),1,"Relic",false)
						"precious_metals":
							EventBus.obtain_item.emit(load("res://Assets/Static/Items/precious_metals.png"),1,"Bundle of Precious Metals",false)
						"carpenters_axe":
							EventBus.obtain_item.emit(load("res://Assets/Static/Items/carpenters_axe.png"),1,"Carpenter's Axe",false)
					return
					
			print(Global.produced_farm_items)
			

#endregion


func _on_texture_mouse_entered() -> void:
	if not Global.currently_held_tool: return
	var pointer_visibility_tween = create_tween()
	pointer_visibility_tween.tween_property($pointer, "modulate:a", 0.6, 0.3)

func _on_texture_mouse_exited() -> void:
	if not Global.currently_held_tool: return
	var pointer_visibility_tween = create_tween()
	pointer_visibility_tween.tween_property($pointer, "modulate:a", 0.0, 0.3)
