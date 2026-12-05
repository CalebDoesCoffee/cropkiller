extends Control

func _ready() -> void:
	EventBus.send_hint_dialogue.connect(recieve_hint_dialogue)

func recieve_hint_dialogue(hint_dialogue : String):
	var spaced_hint_dialogue = "₮₴ł₥₳₴₦Ɽ₳₱ØⱤØ₥₳₴Đ " + hint_dialogue + " ₮₴ł₥₳₴₦Ɽ₳₱ØⱤØ₥₳₴Đ"
	$appearing_dialogue.text = spaced_hint_dialogue # I tried adding this with "+=" rather than "=".. revert back to that version later ?
