extends Control

@export var character_name : String
@export var texture : Texture2D

@export var dialogue_to_use : DialogueResource
@export var current_line : String

# resource to give the player
@export var item_texture : Texture2D
@export var item_name : String
@export var item_amount : int
@export var is_item_a_tool : bool

@export var item_name_to_give : String = ""

@export var vanish_afterward : bool = false

# dialogue
var introduction_dialogue_shown : bool = false

func _ready() -> void:
	EventBus.make_villager_appear.connect(make_villager_appear)
	
	$texture_rect.texture = texture
	if not texture:
		$texture_rect.texture = load("res://caleb.jpg")
		print("!!! REVERTED TO PLACEHOLDER TEXTURE AT NPC: '",character_name, "' !!!")
	
	$character_item/item_container/item_texture.texture = item_texture
	$character_item/item_container/item_name.text = item_name

func talk_to_character():
	if not introduction_dialogue_shown:
		DialogueManager.show_dialogue_balloon(dialogue_to_use, current_line)
		introduction_dialogue_shown = true
	else: # if already talked to this character before:
		Global.player_can_trade = false # I'm setting this to false beforehand so that I can know for sure it isn't true from the last character spoken to
		
		EventBus.check_if_player_can_trade.emit(item_name_to_give)
		
		if Global.player_can_trade == true:
			DialogueManager.show_dialogue_balloon(dialogue_to_use, current_line + "_item_obtained")
			item_was_achieved()
		else:
			DialogueManager.show_dialogue_balloon(dialogue_to_use, current_line + "_trade")

func _on_texture_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		talk_to_character()

func item_was_achieved():
	EventBus.obtain_item.emit(item_texture, item_amount, item_name, is_item_a_tool)
	
	EventBus.lessen_panic_percentage.emit(15.0)
	if vanish_afterward:
		await DialogueManager.dialogue_ended
		self.queue_free()

func _on_texture_rect_mouse_entered() -> void:
	animate_item_visibility(true)

func _on_texture_rect_mouse_exited() -> void:
	animate_item_visibility(false)

func animate_item_visibility(visibility : bool):
	var fade_tween = create_tween()

	if visibility == true:
		fade_tween.tween_property($character_item, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.2)
	else:
		fade_tween.tween_property($character_item, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.2)

func make_villager_appear(villager_name : String):
	if villager_name == character_name:
		self.visible = true
