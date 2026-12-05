extends Control

func _ready() -> void:
	EventBus.refresh_item_vars.connect(refresh_item_vars)

@export var item : String
@export var texture : Texture2D
@export var held_amount : int
@export var is_tool : bool = false

var color_when_selected_hovering : Color = Color(0.031, 0.163, 0.22, 0.671)
var color_when_selected_normal : Color = Color(0.226, 0.461, 0.559, 1.0)

func refresh_item_vars():
	$item_texture.texture = texture
	$item_name_label.text = item
	
	if item == "seeds":
		$amount_label.text = str(Inventory.current_items_and_amounts["seeds"])
		return
	
	if held_amount <= 1:
		$amount_label.text = ""
	else:
		print("ELSE DONE")
		$amount_label.text = str(held_amount)

func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if is_tool:
			if Global.currently_held_tool == item:
				Global.currently_held_tool = ""
				print("You unequipped your tool.")
				$item_texture.modulate = Color(1,1,1,1)
				return
			if not Global.currently_held_tool == item:
				Global.currently_held_tool = item
				print("'currently_held_tool' was set to ",item,".")
				for children in $"..".get_children():
					children.get_child(0).modulate = Color(1,1,1,1)
				$item_texture.modulate = color_when_selected_hovering
				
		else:
			Global.currently_held_tool = ""
			print("You unequipped your tool.")
			$item_texture.modulate = Color(1,1,1,1)


func _on_item_texture_mouse_entered() -> void:
	if Global.currently_held_tool == item:
		$item_texture.modulate = color_when_selected_hovering
		return
	$item_texture.modulate = Color(1.0, 1.0, 1.0, 0.294)

func _on_item_texture_mouse_exited() -> void:
	if Global.currently_held_tool == item:
		$item_texture.modulate = color_when_selected_normal
		return
	$item_texture.modulate = Color(1,1,1,1)
