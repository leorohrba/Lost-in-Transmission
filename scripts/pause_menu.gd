extends Control

const DISPLAY_FONT: FontFile = preload("res://assets/ui/kenney_ui-pack-space-expansion/Font/Kenney Future Narrow.ttf")

signal resume_requested
signal restart_requested
signal main_menu_requested
signal quit_requested

var resume_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_menu()
	resume_button.grab_focus()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		resume_requested.emit()
		get_viewport().set_input_as_handled()

func _build_menu() -> void:
	var dimmer: ColorRect = ColorRect.new()
	dimmer.color = Color(0.015, 0.025, 0.04, 0.82)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dimmer)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame: PanelContainer = PanelContainer.new()
	frame.name = "PauseFrame"
	frame.custom_minimum_size = Vector2(500, 430)
	center.add_child(frame)
	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	frame.add_child(content)

	var title: Label = Label.new()
	title.text = "PAUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_font_override("font", DISPLAY_FONT)
	title.add_theme_color_override("font_color", Color("#202833"))
	content.add_child(title)

	resume_button = _make_button("RETOMAR", "ResumeButton")
	resume_button.pressed.connect(func() -> void: resume_requested.emit())
	content.add_child(resume_button)
	var restart_button: Button = _make_button("REINICIAR MISSÃO", "RestartButton")
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	content.add_child(restart_button)
	var title_button: Button = _make_button("MENU INICIAL", "TitleButton")
	title_button.pressed.connect(func() -> void: main_menu_requested.emit())
	content.add_child(title_button)
	var quit_button: Button = _make_button("SAIR DO JOGO", "QuitButton")
	quit_button.pressed.connect(func() -> void: quit_requested.emit())
	content.add_child(quit_button)

func _make_button(text: String, node_name: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size.y = 54
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", DISPLAY_FONT)
	return button