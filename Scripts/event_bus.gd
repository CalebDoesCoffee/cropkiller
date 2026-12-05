extends Node

signal refresh_UI_variables(day : bool, weather : bool, inventory : bool)

signal change_scene(scene_path : String, save : bool)

signal progress_day(to_night : bool, just_updating : bool)

signal show_quick_travel_button(visible : bool)

signal advance_crop_grow_stage(count : int)

signal refresh_item_vars()

signal consume_item(item_name : String, amount : int)

signal obtain_item(texture : Texture2D, amount : int, item_name : String, is_tool : bool)

signal get_amount_of_item_by_name(item_name : String)

signal check_if_player_can_trade(item_name_to_give : String)

signal send_hint_dialogue(hint : String)

signal attempt_to_grow_crop()

signal lessen_panic_percentage(value : float)

signal remove_stickman()

signal end_the_run()

signal change_sky_appearance(appearance : Color)

signal main_farm_texture_change(to_night : bool)

signal make_villager_appear(villager_name : String)
