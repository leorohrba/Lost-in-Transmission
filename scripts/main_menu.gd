extends Control

const SHIP_SCENE: String = "res://scenes/ship_interior.tscn"
const SIGNAL_ICON: Texture2D = preload("res://assets/ui/kenney_game-icons/PNG/Black/1x/signal3.png")
const DISPLAY_FONT: FontFile = preload("res://assets/ui/kenney_ui-pack-space-expansion/Font/Kenney Future Narrow.ttf")

var start_button: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_menu()
	start_button.grab_focus()

func _build_menu() -> void:
	var background: ColorRect = ColorRect.new()
	background.color = Color("#111a22")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame: PanelContainer = PanelContainer.new()
	frame.name = "TitleFrame"
	frame.custom_minimum_size = Vector2(560, 450)
	center.add_child(frame)

	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 20)
	frame.add_child(content)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(header)
	var icon: TextureRect = TextureRect.new()
	icon.texture = SIGNAL_ICON
	icon.custom_minimum_size = Vector2(44, 44)
	icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(icon)
	var title: Label = _label("LOST IN TRANSMISSION", 34, Color("#202833"))
	title.add_theme_font_override("font", DISPLAY_FONT)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(title)

	var subtitle: Label = _label("ESTAÇÃO ORBITAL  /  RESTAURAÇÃO DE COMUNICAÇÃO", 15, Color("#53616d"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)
	content.add_child(_separator())

	start_button = _make_button("INICIAR MISSÃO", "StartButton")
	start_button.pressed.connect(_start_mission)
	content.add_child(start_button)
	var quit_button: Button = _make_button("SAIR DO JOGO", "QuitButton")
	quit_button.pressed.connect(get_tree().quit)
	content.add_child(quit_button)

	var controls: Label = _label("MOVIMENTO  WASD / SETAS     INTERAGIR  E     PAUSA  ESC", 12, Color("#53616d"))
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_spacer(false)
	content.add_child(controls)

func _start_mission() -> void:
	MissionManager.reset_mission()
	get_tree().change_scene_to_file(SHIP_SCENE)

func _make_button(text: String, node_name: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size.y = 56
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_override("font", DISPLAY_FONT)
	return button

func _label(text: String, size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label

func _separator() -> HSeparator:
	var separator: HSeparator = HSeparator.new()
	separator.add_theme_color_override("font_color", Color("#b7bec7"))
	return separator