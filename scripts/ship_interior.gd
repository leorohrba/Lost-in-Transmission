extends Node2D

const PAUSE_MENU_SCENE: PackedScene = preload("res://scenes/pause_menu.tscn")
const MAIN_MENU_SCENE: String = "res://scenes/main_menu.tscn"
const SHIP_SCENE: String = "res://scenes/ship_interior.tscn"
const INTERACT_KEY_TEXTURE: Texture2D = preload("res://assets/ui/kenney_input-prompts-pixel/Tiles/tile_0087.png")
const ROOM_SIZE: Vector2 = Vector2(816.0, 432.0)
const CAMERA_FILL_RATIO: float = 0.94

@onready var player: CharacterBody2D = $Player
@onready var technical_console: Node = $UI/TechnicalInterface
@onready var interaction_prompt: PanelContainer = $UI/InteractionPrompt
@onready var interaction_label: Label = $UI/InteractionPrompt/Label

var nearby_screen_id: StringName = &""
var objective_title_label: Label
var objective_description_label: Label
var pause_menu: Control

func _ready() -> void:
	player.add_to_group("player")
	get_viewport().size_changed.connect(_fit_camera_to_room)
	_fit_camera_to_room()
	technical_console.hide()
	technical_console.connect(&"close_requested", _on_console_closed)
	_build_objective_hud()
	_build_interaction_prompt()
	MissionManager.objective_changed.connect(_on_objective_changed)
	_on_objective_changed(MissionManager.objective_id, MissionManager.objective_title, MissionManager.objective_description)
	for interactable: Node in $Interactables.get_children():
		interactable.connect(&"player_entered", _on_equipment_entered)
		interactable.connect(&"player_exited", _on_equipment_exited)

func _fit_camera_to_room() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var fit_zoom: float = minf(viewport_size.x / ROOM_SIZE.x, viewport_size.y / ROOM_SIZE.y) * CAMERA_FILL_RATIO
	$Camera2D.zoom = Vector2.ONE * fit_zoom

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		_open_pause_menu()
		get_viewport().set_input_as_handled()
		return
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
	MissionManager.record_interaction(nearby_screen_id)
	technical_console.call("open_equipment_screen", nearby_screen_id)

func _on_equipment_entered(screen_id: StringName, equipment_title: String) -> void:
	nearby_screen_id = screen_id
	interaction_label.text = "INTERAGIR: %s" % equipment_title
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

func _build_objective_hud() -> void:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "MissionObjective"
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	panel.offset_left = 24.0
	panel.offset_top = -176.0
	panel.offset_right = 354.0
	panel.offset_bottom = -20.0
	panel.custom_minimum_size = Vector2(330, 156)
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color("#151f29")
	panel_style.border_color = Color("#ffc900")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(3)
	panel.add_theme_stylebox_override("panel", panel_style)
	$UI.add_child(panel)
	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	panel.add_child(content)
	var heading: Label = Label.new()
	heading.text = "OBJETIVO DA MISSÃO"
	heading.add_theme_font_size_override("font_size", 13)
	heading.add_theme_color_override("font_color", Color("#ffc900"))
	content.add_child(heading)
	objective_title_label = Label.new()
	objective_title_label.add_theme_font_size_override("font_size", 16)
	objective_title_label.add_theme_color_override("font_color", Color("#f1f3f5"))
	objective_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(objective_title_label)
	objective_description_label = Label.new()
	objective_description_label.add_theme_font_size_override("font_size", 13)
	objective_description_label.add_theme_color_override("font_color", Color("#c4cbd2"))
	objective_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(objective_description_label)

func _build_interaction_prompt() -> void:
	var prompt_style: StyleBoxFlat = StyleBoxFlat.new()
	prompt_style.bg_color = Color("#ffc900")
	prompt_style.border_color = Color("#f1f3f5")
	prompt_style.set_border_width_all(2)
	prompt_style.set_corner_radius_all(3)
	interaction_prompt.add_theme_stylebox_override("panel", prompt_style)
	var prompt_row: HBoxContainer = HBoxContainer.new()
	prompt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_row.add_theme_constant_override("separation", 10)
	interaction_prompt.remove_child(interaction_label)
	interaction_prompt.add_child(prompt_row)
	var key_icon: TextureRect = TextureRect.new()
	key_icon.name = "InteractKeyIcon"
	key_icon.texture = INTERACT_KEY_TEXTURE
	key_icon.custom_minimum_size = Vector2(42, 42)
	key_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	key_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	key_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prompt_row.add_child(key_icon)
	interaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	interaction_label.add_theme_color_override("font_color", Color("#202833"))
	prompt_row.add_child(interaction_label)
	interaction_prompt.offset_left = -230.0
	interaction_prompt.offset_top = -88.0
	interaction_prompt.offset_right = 230.0
	interaction_prompt.offset_bottom = -18.0

func _on_objective_changed(_objective_id: StringName, title: String, description: String) -> void:
	if not is_instance_valid(objective_title_label):
		return
	objective_title_label.text = title
	objective_description_label.text = description

func _open_pause_menu() -> void:
	if is_instance_valid(pause_menu) or technical_console.visible:
		return
	pause_menu = PAUSE_MENU_SCENE.instantiate() as Control
	$UI.add_child(pause_menu)
	pause_menu.resume_requested.connect(_resume_from_pause)
	pause_menu.restart_requested.connect(_restart_mission)
	pause_menu.main_menu_requested.connect(_return_to_title)
	pause_menu.quit_requested.connect(get_tree().quit)
	get_tree().paused = true

func _resume_from_pause() -> void:
	get_tree().paused = false
	if is_instance_valid(pause_menu):
		pause_menu.queue_free()

func _restart_mission() -> void:
	get_tree().paused = false
	MissionManager.reset_mission()
	get_tree().change_scene_to_file(SHIP_SCENE)

func _return_to_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)