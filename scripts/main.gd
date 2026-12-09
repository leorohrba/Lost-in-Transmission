extends Control

signal close_requested

const BG_COLOR: Color = Color("#111a22")
const PANEL_BORDER: Color = Color("#8b929c")
const TEXT_COLOR: Color = Color("#202833")
const MUTED_COLOR: Color = Color("#53616d")
const ACCENT_COLOR: Color = Color("#765600")
const WARNING_COLOR: Color = Color("#895a00")
const ERROR_COLOR: Color = Color("#a32323")
const TERMINAL_BG: Color = Color("#050b10")
const TERMINAL_TEXT: Color = Color("#d9f4ed")
const TERMINAL_MUTED: Color = Color("#6d8d91")

var mission_status_label: Label
var monitor_status_label: Label
var equipment_label: Label
var radio_metrics_label: Label
var terminal_output: RichTextLabel
var command_input: LineEdit
var terminal_font: SystemFont
var frequency_option: OptionButton
var modulation_option: OptionButton
var ip_input: LineEdit
var mask_input: LineEdit
var gateway_input: LineEdit
var network_feedback_label: Label
var service_status_label: Label
var certificate_status_label: Label
var enable_https_button: Button
var apply_network_button: Button
var validate_certificate_button: Button
var mission_complete_reported: bool = false
var tutorial_panel: PanelContainer
var tutorial_title_label: Label
var tutorial_body_label: Label
var tutorial_feedback_label: Label
var tutorial_hint_button: Button
var tutorial_toggle_button: Button
var incident_status_label: Label
var mission_time_label: Label
var topology_status_labels: Dictionary = {}
var tutorial_hidden: bool = true
var tutorial_hint_level: int = 0
var previous_tutorial_stage: int = -1
var mission_started_at: int = 0
var equipment_tabs: TabContainer
var close_button: Button
var screen_title_label: Label
var equipment_row: HBoxContainer
var monitor_panel: PanelContainer
var equipment_panel: PanelContainer
var terminal_panel: PanelContainer
var active_equipment_screen_id: StringName = &""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	terminal_font = SystemFont.new()
	terminal_font.font_names = PackedStringArray(["DejaVu Sans Mono", "Liberation Mono", "monospace"])
	_build_interface()
	mission_started_at = Time.get_ticks_msec()
	NetworkState.changed.connect(_refresh_interface)
	_refresh_interface()
	command_input.call_deferred("grab_focus")

func _process(_delta: float) -> void:
	if is_instance_valid(mission_time_label):
		var elapsed_seconds: int = int((Time.get_ticks_msec() - mission_started_at) / 1000)
		mission_time_label.text = "TEMPO  %02d:%02d" % [elapsed_seconds / 60, elapsed_seconds % 60]

func _build_interface() -> void:
	var background: ColorRect = ColorRect.new()
	background.color = BG_COLOR
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)

	var header: PanelContainer = _panel()
	header.custom_minimum_size.y = 64
	content.add_child(header)
	var header_row: HBoxContainer = HBoxContainer.new()
	header.add_child(header_row)
	screen_title_label = _label("Lost in Transmission  //  CONSOLE DE OPERAÇÕES", 22, ACCENT_COLOR)
	header_row.add_child(screen_title_label)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(spacer)
	tutorial_toggle_button = Button.new()
	tutorial_toggle_button.text = "MOSTRAR TUTORIAL" if tutorial_hidden else "TUTORIAL"
	tutorial_toggle_button.tooltip_text = "Mostrar ou ocultar as orientações da missão"
	tutorial_toggle_button.pressed.connect(_toggle_tutorial)
	header_row.add_child(tutorial_toggle_button)
	mission_status_label = _label("INICIALIZANDO MISSÃO", 13, TEXT_COLOR)
	mission_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header_row.add_child(mission_status_label)
	mission_time_label = _label("TEMPO  00:00", 13, MUTED_COLOR)
	header_row.add_child(mission_time_label)
	close_button = Button.new()
	close_button.name = "CloseConsoleButton"
	close_button.text = "VOLTAR À NAVE"
	close_button.tooltip_text = "Fechar o console e retornar à nave"
	close_button.visible = false
	close_button.pressed.connect(close_equipment_screen)
	header_row.add_child(close_button)

	tutorial_panel = _panel()
	tutorial_panel.visible = not tutorial_hidden
	content.add_child(tutorial_panel)
	var tutorial_box: VBoxContainer = _section_box(tutorial_panel, "BRIEFING DA MISSÃO  //  RESTABELECER COMUNICAÇÃO")
	tutorial_title_label = _label("", 15, TEXT_COLOR)
	tutorial_box.add_child(tutorial_title_label)
	tutorial_body_label = _label("", 13, MUTED_COLOR)
	tutorial_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_box.add_child(tutorial_body_label)
	tutorial_feedback_label = _label("", 12, ACCENT_COLOR)
	tutorial_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_box.add_child(tutorial_feedback_label)
	var tutorial_actions: HBoxContainer = HBoxContainer.new()
	tutorial_box.add_child(tutorial_actions)
	tutorial_hint_button = Button.new()
	tutorial_hint_button.text = "PEDIR DICA"
	tutorial_hint_button.tooltip_text = "Revelar orientações progressivamente"
	tutorial_hint_button.pressed.connect(_request_tutorial_hint)
	tutorial_actions.add_child(tutorial_hint_button)
	var tutorial_minimize_button: Button = Button.new()
	tutorial_minimize_button.text = "MINIMIZAR"
	tutorial_minimize_button.pressed.connect(_toggle_tutorial)
	tutorial_actions.add_child(tutorial_minimize_button)

	var workspace_scroll: ScrollContainer = ScrollContainer.new()
	workspace_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	workspace_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(workspace_scroll)
	var workspace: VBoxContainer = VBoxContainer.new()
	workspace.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	workspace.add_theme_constant_override("separation", 14)
	workspace_scroll.add_child(workspace)

	equipment_row = HBoxContainer.new()
	equipment_row.custom_minimum_size.y = 370
	equipment_row.add_theme_constant_override("separation", 14)
	workspace.add_child(equipment_row)

	monitor_panel = _panel()
	monitor_panel.custom_minimum_size.x = 280
	equipment_row.add_child(monitor_panel)
	var monitor_box: VBoxContainer = _section_box(monitor_panel, "MONITOR DE REDE")
	monitor_status_label = _label("", 14, TEXT_COLOR)
	monitor_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	monitor_box.add_child(monitor_status_label)
	monitor_box.add_child(_label("TOPOLOGIA DO ENLACE", 12, MUTED_COLOR))
	var topology: VBoxContainer = VBoxContainer.new()
	topology.name = "NetworkTopology"
	topology.add_theme_constant_override("separation", 0)
	monitor_box.add_child(topology)
	topology_status_labels[&"station"] = _add_topology_node(topology, "Station", "ESTAÇÃO ORBITAL")
	_add_topology_connector(topology)
	topology_status_labels[&"radio"] = _add_topology_node(topology, "Radio", "TRANSCEPTOR DE RÁDIO")
	_add_topology_connector(topology)
	topology_status_labels[&"gateway"] = _add_topology_node(topology, "Gateway", "GATEWAY TERRESTRE")
	_add_topology_connector(topology)
	topology_status_labels[&"server"] = _add_topology_node(topology, "Server", "SERVIDOR TERRESTRE")
	monitor_box.add_spacer(false)
	incident_status_label = _label("", 12, MUTED_COLOR)
	incident_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	monitor_box.add_child(incident_status_label)

	equipment_panel = _panel()
	equipment_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equipment_row.add_child(equipment_panel)
	var equipment_box: VBoxContainer = _section_box(equipment_panel, "CONSOLE DE EQUIPAMENTOS")
	equipment_box.add_child(_label("ESTADO E CONTROLES DO APARELHO", 12, MUTED_COLOR))
	equipment_tabs = TabContainer.new()
	equipment_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	equipment_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equipment_tabs.tabs_visible = false
	var equipment_page_style: StyleBoxFlat = StyleBoxFlat.new()
	equipment_page_style.bg_color = Color("#f0f1f5")
	equipment_page_style.content_margin_left = 10
	equipment_page_style.content_margin_top = 10
	equipment_page_style.content_margin_right = 10
	equipment_page_style.content_margin_bottom = 10
	equipment_tabs.add_theme_stylebox_override("panel", equipment_page_style)
	equipment_box.add_child(equipment_tabs)

	var radio_page: VBoxContainer = VBoxContainer.new()
	radio_page.name = "RÁDIO"
	radio_page.add_theme_constant_override("separation", 10)
	equipment_tabs.add_child(radio_page)
	equipment_label = _label("", 14, TEXT_COLOR)
	equipment_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	radio_page.add_child(equipment_label)
	radio_page.add_child(_label("CONFIGURAÇÃO DO RÁDIO", 12, MUTED_COLOR))
	var radio_controls: HBoxContainer = HBoxContainer.new()
	radio_controls.add_theme_constant_override("separation", 8)
	radio_page.add_child(radio_controls)
	radio_controls.add_child(_label("Frequência:", 13, TEXT_COLOR))
	frequency_option = OptionButton.new()
	frequency_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frequency_option.tooltip_text = "Selecionar uma frequência de rádio"
	for frequency: String in NetworkState.FREQUENCIES:
		frequency_option.add_item(frequency)
	frequency_option.select(NetworkState.frequency_index)
	frequency_option.item_selected.connect(_on_frequency_selected)
	radio_controls.add_child(frequency_option)
	radio_controls.add_child(_label("Modulação:", 13, TEXT_COLOR))
	modulation_option = OptionButton.new()
	modulation_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modulation_option.tooltip_text = "Selecionar uma modulação digital"
	for modulation: String in NetworkState.MODULATIONS:
		modulation_option.add_item(modulation)
	modulation_option.select(NetworkState.modulation_index)
	modulation_option.item_selected.connect(_on_modulation_selected)
	radio_controls.add_child(modulation_option)
	radio_metrics_label = _label("", 13, TEXT_COLOR)
	radio_metrics_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	radio_page.add_child(radio_metrics_label)
	radio_page.add_spacer(false)
	radio_page.add_child(_label("Use o terminal para verificar o enlace após alterar uma configuração.\nTente: ping 10.0.0.1", 13, MUTED_COLOR))

	var network_page: VBoxContainer = VBoxContainer.new()
	network_page.name = "REDE"
	network_page.add_theme_constant_override("separation", 10)
	equipment_tabs.add_child(network_page)
	network_page.add_child(_label("CONFIGURAÇÃO DE REDE", 17, TEXT_COLOR))
	network_page.add_child(_label("Configure o endereço da estação antes de testar o gateway terrestre.", 13, MUTED_COLOR))
	network_page.add_child(_label("PISTA DA TOPOLOGIA\nA rede terrestre é 10.0.0.0/24. O gateway aparece no monitor como 10.0.0.1.\nO endereço reservado para esta estação é 10.0.0.20.", 12, ACCENT_COLOR))
	network_page.add_child(_label("Endereço IPv4 da estação", 13, TEXT_COLOR))
	ip_input = _network_input("Endereço IPv4", NetworkState.ip_address)
	network_page.add_child(ip_input)
	network_page.add_child(_label("Máscara de sub-rede", 13, TEXT_COLOR))
	mask_input = _network_input("Máscara de sub-rede", NetworkState.subnet_mask)
	network_page.add_child(mask_input)
	network_page.add_child(_label("Gateway padrão", 13, TEXT_COLOR))
	gateway_input = _network_input("Gateway padrão", NetworkState.gateway)
	network_page.add_child(gateway_input)
	apply_network_button = Button.new()
	apply_network_button.text = "APLICAR CONFIGURAÇÃO DE REDE"
	apply_network_button.tooltip_text = "Validar e aplicar as configurações simuladas de rede"
	apply_network_button.pressed.connect(_on_apply_network)
	network_page.add_child(apply_network_button)
	network_feedback_label = _label("", 13, MUTED_COLOR)
	network_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	network_page.add_child(network_feedback_label)
	network_page.add_spacer(false)

	var services_page: VBoxContainer = VBoxContainer.new()
	services_page.name = "SERVIÇOS"
	services_page.add_theme_constant_override("separation", 10)
	equipment_tabs.add_child(services_page)
	services_page.add_child(_label("SERVIÇOS TERRESTRES", 17, TEXT_COLOR))
	service_status_label = _label("", 14, TEXT_COLOR)
	services_page.add_child(service_status_label)
	enable_https_button = Button.new()
	enable_https_button.text = "ATIVAR SERVIÇO HTTPS"
	enable_https_button.pressed.connect(_on_enable_https)
	services_page.add_child(enable_https_button)
	certificate_status_label = _label("", 14, TEXT_COLOR)
	services_page.add_child(certificate_status_label)
	validate_certificate_button = Button.new()
	validate_certificate_button.text = "VALIDAR CERTIFICADO DE ground-control.local"
	validate_certificate_button.pressed.connect(_on_validate_certificate)
	services_page.add_child(validate_certificate_button)
	services_page.add_spacer(false)
	services_page.add_child(_label("Verifique o serviço final com:\ncurl https://ground-control.local", 13, MUTED_COLOR))
	equipment_box.add_child(_label("O estado e os controles deste aparelho são atualizados em tempo real.", 12, MUTED_COLOR))

	terminal_panel = _panel()
	terminal_panel.custom_minimum_size.y = 430
	terminal_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	terminal_panel.visible = false
	workspace.add_child(terminal_panel)
	terminal_panel.gui_input.connect(_on_terminal_gui_input)
	var terminal_box: VBoxContainer = _section_box(terminal_panel, "TERMINAL DE MANUTENÇÃO")
	terminal_box.add_theme_constant_override("separation", 8)
	terminal_output = RichTextLabel.new()
	terminal_output.bbcode_enabled = false
	terminal_output.fit_content = false
	terminal_output.scroll_active = true
	terminal_output.focus_mode = Control.FOCUS_NONE
	terminal_output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	terminal_output.add_theme_font_size_override("normal_font_size", 14)
	terminal_output.add_theme_font_override("normal_font", terminal_font)
	terminal_output.add_theme_color_override("default_color", TERMINAL_TEXT)
	terminal_output.add_theme_color_override("font_selected_color", TERMINAL_TEXT)
	terminal_box.add_child(terminal_output)
	var command_row: HBoxContainer = HBoxContainer.new()
	command_row.add_theme_constant_override("separation", 8)
	terminal_box.add_child(command_row)
	var prompt: Label = _label("operator@station:~$", 14, ACCENT_COLOR)
	prompt.add_theme_font_override("font", terminal_font)
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	command_row.add_child(prompt)
	command_input = LineEdit.new()
	command_input.placeholder_text = "digite um comando"
	command_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	command_input.custom_minimum_size.y = 34
	command_input.focus_mode = Control.FOCUS_ALL
	command_input.keep_editing_on_text_submit = true
	command_input.caret_blink = true
	command_input.caret_blink_interval = 0.55
	command_input.caret_force_displayed = true
	command_input.add_theme_font_override("font", terminal_font)
	command_input.add_theme_font_size_override("font_size", 14)
	command_input.add_theme_color_override("font_color", TERMINAL_TEXT)
	command_input.add_theme_color_override("font_placeholder_color", TERMINAL_MUTED)
	command_input.add_theme_color_override("caret_color", ACCENT_COLOR)
	command_input.add_theme_color_override("selection_color", Color("#1b635f"))
	command_input.add_theme_stylebox_override("normal", _terminal_input_style(PANEL_BORDER))
	command_input.add_theme_stylebox_override("focus", _terminal_input_style(ACCENT_COLOR))
	command_input.text_submitted.connect(_on_command_submitted)
	command_input.focus_exited.connect(_on_command_focus_exited)
	command_row.add_child(command_input)
	_append_terminal("Lost in Transmission maintenance shell v0.1\nLINK: /dev/comm-console  |  MODE: SIMULATED\nType 'help' to list available commands.\n\n")

func open_equipment_screen(screen_id: StringName) -> void:
	active_equipment_screen_id = screen_id
	close_button.visible = true
	visible = true
	var screen_title: String = "EQUIPAMENTO"
	match screen_id:
		&"network":
			equipment_tabs.current_tab = 1
			screen_title = "CONFIGURAÇÃO DE REDE"
			ip_input.text = NetworkState.ip_address
			mask_input.text = NetworkState.subnet_mask
			gateway_input.text = NetworkState.gateway
		&"services":
			equipment_tabs.current_tab = 2
			screen_title = "SERVIÇOS E CERTIFICADO TLS"
		&"terminal":
			screen_title = "TERMINAL DE MANUTENÇÃO"
		_:
			equipment_tabs.current_tab = 0
			screen_title = "PAINEL DE RÁDIO"
	equipment_row.visible = screen_id != &"terminal"
	terminal_panel.visible = screen_id == &"terminal"
	screen_title_label.text = "Lost in Transmission  //  %s" % screen_title
	if screen_id == &"terminal":
		command_input.call_deferred("grab_focus")
	elif screen_id == &"network":
		ip_input.call_deferred("grab_focus")
	elif screen_id == &"services":
		enable_https_button.call_deferred("grab_focus")
	else:
		frequency_option.call_deferred("grab_focus")

func close_equipment_screen() -> void:
	if not close_button.visible:
		return
	close_button.visible = false
	visible = false
	active_equipment_screen_id = &""
	close_requested.emit()

func _input(event: InputEvent) -> void:
	if close_button.visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		close_equipment_screen()
		get_viewport().set_input_as_handled()

func _panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#d9dce6")
	style.border_color = Color("#ffc900")
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.content_margin_left = 18
	style.content_margin_top = 14
	style.content_margin_right = 18
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _add_topology_node(parent: VBoxContainer, node_name: String, title: String) -> Dictionary:
	var node_panel: PanelContainer = PanelContainer.new()
	node_panel.name = "Topology%s" % node_name
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color("#f0f1f5")
	panel_style.border_color = PANEL_BORDER
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(2)
	panel_style.content_margin_left = 7
	panel_style.content_margin_top = 5
	panel_style.content_margin_right = 7
	panel_style.content_margin_bottom = 5
	node_panel.add_theme_stylebox_override("panel", panel_style)
	parent.add_child(node_panel)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	node_panel.add_child(row)
	var marker: ColorRect = ColorRect.new()
	marker.custom_minimum_size = Vector2(8, 8)
	marker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(marker)
	var labels: VBoxContainer = VBoxContainer.new()
	labels.add_theme_constant_override("separation", 1)
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(labels)
	var title_label: Label = _label(title, 12, TEXT_COLOR)
	labels.add_child(title_label)
	var state_label: Label = _label("PENDENTE", 11, MUTED_COLOR)
	state_label.name = "State"
	state_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	labels.add_child(state_label)
	return {"label": state_label, "marker": marker}

func _add_topology_connector(parent: VBoxContainer) -> void:
	var connector: CenterContainer = CenterContainer.new()
	connector.custom_minimum_size.y = 8
	connector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(connector)
	var line: ColorRect = ColorRect.new()
	line.custom_minimum_size = Vector2(2, 8)
	line.color = PANEL_BORDER
	connector.add_child(line)

func _set_topology_state(device: StringName, text: String, color: Color) -> void:
	var state: Dictionary = topology_status_labels.get(device, {})
	var state_label: Label = state.get("label") as Label
	var marker: ColorRect = state.get("marker") as ColorRect
	if not is_instance_valid(state_label) or not is_instance_valid(marker):
		return
	state_label.text = text
	state_label.add_theme_color_override("font_color", color)
	marker.color = color

func _section_box(parent: Container, heading: String) -> VBoxContainer:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	parent.add_child(box)
	box.add_child(_label(heading, 13, ACCENT_COLOR))
	return box

func _terminal_input_style(border: Color) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = TERMINAL_BG
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func _label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _on_command_submitted(raw_command: String) -> void:
	var command: String = raw_command.strip_edges()
	command_input.clear()
	if command.is_empty():
		return
	_append_terminal("\n$ " + command + "\n")
	match command.to_lower():
		"help":
			_append_terminal("Comandos disponíveis:\n  help             Listar comandos\n  status           Mostrar estado da rede\n  ip addr          Mostrar configuração IPv4\n  ip route         Mostrar tabela de rotas\n  ping             Testar conectividade com o gateway\n  traceroute       Rastrear a rota terrestre\n  curl             Testar o serviço HTTPS\n")
		"status":
			_append_terminal(NetworkState.get_terminal_status_text() + "\n")
		"ip addr":
			_append_terminal(NetworkState.get_ip_addr_text() + "\n")
		"ip route":
			_append_terminal(NetworkState.get_ip_route_text() + "\n")
		"ping", "ping 10.0.0.1":
			_append_terminal(NetworkState.get_ping_result() + "\n")
		"traceroute", "traceroute 10.0.0.10":
			_append_terminal(NetworkState.get_traceroute_text() + "\n")
		"curl", "curl https://ground-control.local", "curl http://ground-control.local":
			_append_terminal(NetworkState.get_curl_result("https://ground-control.local" if command == "curl" else command.trim_prefix("curl ")) + "\n")
			_refresh_interface()
		_:
			_append_terminal("comando não encontrado: %s\nEste terminal é simulado. Digite 'help'.\n" % command)
	command_input.call_deferred("grab_focus")

func _on_frequency_selected(index: int) -> void:
	NetworkState.set_frequency(index)

func _on_modulation_selected(index: int) -> void:
	NetworkState.set_modulation(index)

func _on_apply_network() -> void:
	var applied: bool = NetworkState.configure_network(ip_input.text.strip_edges(), mask_input.text.strip_edges(), gateway_input.text.strip_edges())
	if applied:
		network_feedback_label.text = "CONFIGURAÇÃO APLICADA\nExecute 'ip addr' ou 'ping 10.0.0.1' no terminal."
		network_feedback_label.add_theme_color_override("font_color", ACCENT_COLOR)
	else:
		network_feedback_label.text = "VALOR IPv4 INVÁLIDO\nUse quatro octetos numéricos entre 0 e 255."
		network_feedback_label.add_theme_color_override("font_color", ERROR_COLOR)
	apply_network_button.grab_focus()

func _on_enable_https() -> void:
	NetworkState.enable_https_service()
	enable_https_button.grab_focus()

func _on_validate_certificate() -> void:
	NetworkState.validate_certificate("ground-control.local")
	validate_certificate_button.grab_focus()

func _network_input(label_text: String, initial_value: String) -> LineEdit:
	var input: LineEdit = LineEdit.new()
	input.placeholder_text = label_text
	input.text = initial_value
	input.custom_minimum_size.y = 32
	input.tooltip_text = label_text
	return input

func _on_terminal_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		command_input.call_deferred("grab_focus")

func _on_command_focus_exited() -> void:
	await get_tree().process_frame
	var focus_owner: Control = get_viewport().gui_get_focus_owner()
	if focus_owner == null or focus_owner == terminal_output:
		command_input.grab_focus()

func _toggle_tutorial() -> void:
	tutorial_hidden = not tutorial_hidden
	tutorial_panel.visible = not tutorial_hidden
	tutorial_toggle_button.text = "MOSTRAR TUTORIAL" if tutorial_hidden else "TUTORIAL"

func _request_tutorial_hint() -> void:
	tutorial_hint_level = mini(tutorial_hint_level + 1, 3)
	_refresh_tutorial(_get_tutorial_stage())

func _get_tutorial_stage() -> int:
	if not NetworkState.is_radio_operational():
		return 0
	if not NetworkState.is_network_operational():
		return 1
	if not NetworkState.is_mission_complete():
		return 2
	return 3

func _refresh_tutorial(stage: int) -> void:
	var title: String = ""
	var body: String = ""
	var hint: String = ""
	match stage:
		0:
			title = "INCIDENTE 1 / INTERFERÊNCIA DE RÁDIO"
			body = "Observe o rádio antes de alterá-lo. SNR mede a qualidade do sinal em relação ao ruído; BER estima os bits danificados. Compare esses indicadores enquanto experimenta frequência e modulação."
			if tutorial_hint_level >= 1:
				hint = "Dica 1: Um BER alto significa que o enlace não transporta dados confiáveis."
			if tutorial_hint_level >= 2:
				hint += "\nDica 2: Modulações mais complexas transportam mais bits, mas precisam de mais SNR."
			if tutorial_hint_level >= 3:
				hint += "\nDica 3: Compare as frequências disponíveis e escolha uma modulação robusta que mantenha o SNR acima do limite operacional."
		1:
			title = "INCIDENTE 2 / CONFIGURAÇÃO DE REDE INCORRETA"
			body = "O rádio está estável, mas a conectividade IP não está. Use ip addr para consultar o endereço e a máscara da estação, depois ip route para consultar o gateway. Ping testa o alcance via ICMP; traceroute mostra onde a rota falha."
			if tutorial_hint_level >= 1:
				hint = "Dica 1: Um endereço aparentemente válido ainda pode pertencer à sub-rede errada."
			if tutorial_hint_level >= 2:
				hint += "\nDica 2: Compare os prefixos de rede da estação e do gateway."
			if tutorial_hint_level >= 3:
				hint += "\nDica 3: Aplique um endereço e gateway na rede terrestre 10.0.0.0/24 e repita ping e traceroute."
		2:
			title = "INCIDENTE 3 / FALHA NA CONEXÃO SEGURA"
			body = "Um ping bem-sucedido prova apenas o alcance via ICMP. TCP usa um handshake SYN, SYN-ACK e ACK em uma porta; UDP não possui handshake nem garantia de entrega. Use curl para distinguir serviço recusado de falha no certificado e consulte os controles de serviço."
			if tutorial_hint_level >= 1:
				hint = "Dica 1: Teste a camada de aplicação com curl https://ground-control.local."
			if tutorial_hint_level >= 2:
				hint += "\nDica 2: TCP/443 precisa estar disponível antes da validação TLS funcionar."
			if tutorial_hint_level >= 3:
				hint += "\nDica 3: Ative o serviço HTTPS, valide o certificado do hostname e execute curl novamente."
		3:
			title = "MISSÃO CONCLUÍDA / COMUNICAÇÃO RESTAURADA"
			body = "As três camadas estão operacionais. O rádio transporta dados confiáveis, a rota IP alcança a rede terrestre e o HTTPS autentica o servidor com TLS."
			hint = "Revisão: diagnostique os sintomas, altere uma camada por vez e verifique o resultado com a ferramenta adequada."
	tutorial_title_label.text = title
	tutorial_body_label.text = body
	tutorial_feedback_label.text = hint
	tutorial_hint_button.disabled = stage == 3
	if previous_tutorial_stage != -1 and stage > previous_tutorial_stage:
		_append_incident_review(previous_tutorial_stage)
	previous_tutorial_stage = stage

func _append_incident_review(stage: int) -> void:
	match stage:
		0:
			_append_terminal("\n[INCIDENTE 1 RESOLVIDO]\nO enlace de rádio está confiável porque a frequência escolhida reduziu a interferência e a modulação agora é compatível com o SNR disponível.\n")
		1:
			_append_terminal("\n[INCIDENTE 2 RESOLVIDO]\nA estação e o gateway agora compartilham a sub-rede terrestre, permitindo que a rota alcance o servidor remoto.\n")
		2:
			_append_terminal("\n[INCIDENTE 3 RESOLVIDO]\nPing provou o alcance; curl provou que TCP, HTTPS e a validação TLS também funcionam.\n")

func _append_terminal(text: String) -> void:
	terminal_output.append_text(text)
	terminal_output.scroll_to_line(terminal_output.get_line_count())

func _refresh_interface() -> void:
	if not is_instance_valid(monitor_status_label):
		return
	monitor_status_label.text = "RÁDIO: %s\nSNR %+.1f dB   BER %s" % [
		NetworkState.get_radio_state(),
		NetworkState.get_snr(),
		NetworkState.get_ber(),
	]
	var radio_color: Color = ACCENT_COLOR if NetworkState.is_radio_operational() else WARNING_COLOR
	var network_color: Color = ACCENT_COLOR if NetworkState.is_network_operational() else ERROR_COLOR
	var service_state: String = NetworkState.get_service_state()
	var service_color: Color = ACCENT_COLOR if NetworkState.is_mission_complete() else (WARNING_COLOR if NetworkState.is_network_operational() else ERROR_COLOR)
	_set_topology_state(&"station", "OPERACIONAL", ACCENT_COLOR)
	_set_topology_state(&"radio", NetworkState.get_radio_state(), radio_color)
	_set_topology_state(&"gateway", "ALCANÇÁVEL" if NetworkState.is_network_operational() else "SEM ROTA", network_color)
	_set_topology_state(&"server", service_state, service_color)
	equipment_label.text = NetworkState.get_equipment_text()
	radio_metrics_label.text = "SNR  %+.1f dB     BER  %s" % [NetworkState.get_snr(), NetworkState.get_ber()]
	if is_instance_valid(service_status_label):
		service_status_label.text = "TCP / 443       %s\nEndpoint HTTPS  ground-control.local" % NetworkState.get_service_state()
		service_status_label.add_theme_color_override("font_color", ACCENT_COLOR if NetworkState.https_service_enabled else WARNING_COLOR)
		certificate_status_label.text = "Certificado TLS  %s" % ("VÁLIDO" if NetworkState.certificate_valid else "INVÁLIDO / PENDENTE")
		certificate_status_label.add_theme_color_override("font_color", ACCENT_COLOR if NetworkState.certificate_valid else ERROR_COLOR)
	if is_instance_valid(network_feedback_label):
		network_feedback_label.text = "REDE %s" % NetworkState.get_ip_state()
		network_feedback_label.add_theme_color_override("font_color", ACCENT_COLOR if NetworkState.is_network_operational() else WARNING_COLOR)
	var tutorial_stage: int = _get_tutorial_stage()
	incident_status_label.text = "PROGRESSO DOS INCIDENTES\n[1] Interferência de rádio     %s\n[2] Configuração de rede       %s\n[3] Conexão segura             %s" % [
		"RESOLVIDO" if tutorial_stage > 0 else "ATIVO",
		"RESOLVIDO" if tutorial_stage > 1 else ("ATIVO" if tutorial_stage == 1 else "PENDENTE"),
		"RESOLVIDO" if tutorial_stage > 2 else ("ATIVO" if tutorial_stage == 2 else "PENDENTE"),
	]
	_refresh_tutorial(tutorial_stage)
	var radio_state: String = NetworkState.get_radio_state()
	if NetworkState.is_mission_complete():
		mission_status_label.text = "COMUNICAÇÃO RESTAURADA  //  MISSÃO CONCLUÍDA"
		mission_status_label.add_theme_color_override("font_color", ACCENT_COLOR)
		if not mission_complete_reported:
			_append_terminal("\n*** COMUNICAÇÃO RESTAURADA ***\n" + NetworkState.get_mission_summary() + "\n")
			mission_complete_reported = true
	else:
		mission_status_label.text = "MISSÃO ATIVA  //  RÁDIO %s" % radio_state
		mission_status_label.add_theme_color_override("font_color", ACCENT_COLOR if radio_state == "OPERATIONAL" else WARNING_COLOR)