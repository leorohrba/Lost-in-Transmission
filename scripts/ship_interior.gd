extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var technical_console: Node = $UI/TechnicalInterface
@onready var interaction_prompt: PanelContainer = $UI/InteractionPrompt
@onready var interaction_label: Label = $UI/InteractionPrompt/Label

var nearby_screen_id: StringName = &""

func _ready() -> void:
	player.add_to_group("player")
	technical_console.hide()
	technical_console.connect(&"close_requested", _on_console_closed)
	for interactable: Node in $Interactables.get_children():
		interactable.connect(&"player_entered", _on_equipment_entered)
		interactable.connect(&"player_exited", _on_equipment_exited)

func _unhandled_key_input(event: InputEvent) -> void:
	if technical_console.visible or not event.is_action_pressed("interact"):
		return
	if event is InputEventKey and event.echo:
		return
	_try_open_nearby_equipment()
	get_viewport().set_input_as_handled()

func _try_open_nearby_equipment() -> void:
	if nearby_screen_id == &"" or technical_console.visible:
		return
	player.set_movement_enabled(false)
	interaction_prompt.hide()
	technical_console.call("open_equipment_screen", nearby_screen_id)

func _on_equipment_entered(screen_id: StringName, equipment_title: String) -> void:
	nearby_screen_id = screen_id
	interaction_label.text = "E  INTERAGIR: %s" % equipment_title
	if not technical_console.visible:
		interaction_prompt.show()

func _on_equipment_exited(screen_id: StringName) -> void:
	if nearby_screen_id != screen_id:
		return
	nearby_screen_id = &""
	interaction_prompt.hide()

func _on_console_closed() -> void:
	player.set_movement_enabled(true)
	if nearby_screen_id != &"":
		interaction_prompt.show()