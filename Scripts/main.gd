extends Node

var current_scene: Node

func _ready() -> void:
	EventBus.change_scene.connect(change_scene)
	current_scene = $"Title Screen"

func change_scene(scene : String, save : bool = true):
	if not current_scene == null:
		for child in self.get_children():
			#print("child.get ",child.scene_file_path)
			var child_file_path = child.scene_file_path
			
			current_scene.visible = false
			
			if child_file_path == scene:
				#print("this scene already exists")
				
				child.visible = true
				current_scene = child
				return
		#if delete: if I decide to make a boolean for queuing free to a scene
			#current_scene.queue_free()
		if save:
			current_scene.visible = false
		else:
			print("else")
			#current_scene.remove_child(current_scene.get_child(0))
		var new_scene = load(scene).instantiate()
		add_child(new_scene)
		current_scene = new_scene
