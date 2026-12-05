extends Control

var is_daytime : bool # daytime / nighttime

var current_day : int = 1

var current_scene_location : String

var currently_held_tool : String

var chance_to_live_range : float = 60.0 # this is the chance for a plant to survive another day; "morale"

var player_can_trade : bool = false

var produced_farm_items = {1:{"relic": false}, 2:{"precious_metals": false}, 3:{"carpenters_axe": false}}
