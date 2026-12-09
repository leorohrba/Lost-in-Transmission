extends SceneTree

var failures: int = 0

func _initialize() -> void:
	await process_frame
	var main_menu: Control = load("res://scenes/main_menu.tscn").instantiate() as Control
	root.add_child(main_menu)
	await process_frame
	_check(main_menu.find_child("StartButton", true, false) is Button, "Main menu has a start action")
	_check(main_menu.find_child("QuitButton", true, false) is Button, "Main menu has a quit action")
	_check((main_menu.find_child("StartButton", true, false) as Button).has_focus(), "Main menu focuses its start action")

	var pause_menu: Control = load("res://scenes/pause_menu.tscn").instantiate() as Control
	root.add_child(pause_menu)
	await process_frame
	_check(pause_menu.find_child("RestartButton", true, false) is Button, "Pause menu has a restart action")
	_check(pause_menu.find_child("TitleButton", true, false) is Button, "Pause menu has a return-to-title action")
	_check((pause_menu.find_child("ResumeButton", true, false) as Button).has_focus(), "Pause menu focuses its resume action")

	main_menu.queue_free()
	pause_menu.queue_free()
	await process_frame
	var wide_viewport: SubViewport = SubViewport.new()
	wide_viewport.size = Vector2i(2560, 1080)
	root.add_child(wide_viewport)
	var wide_menu: Control = load("res://scenes/main_menu.tscn").instantiate() as Control
	wide_viewport.add_child(wide_menu)
	await process_frame
	var wide_menu_frame: Control = wide_menu.find_child("TitleFrame", true, false) as Control
	_check(Rect2(Vector2.ZERO, Vector2(wide_viewport.size)).encloses(wide_menu_frame.get_global_rect()), "Title menu remains inside a 2560x1080 viewport")
	wide_menu.queue_free()
	wide_viewport.queue_free()
	await process_frame

	var ship: Node2D = load("res://scenes/ship_interior.tscn").instantiate() as Node2D
	root.add_child(ship)
	await process_frame
	var console: Node = ship.get_node("UI/TechnicalInterface")
	var mission: Node = root.get_node("MissionManager")
	var network_state: Node = root.get_node("NetworkState")
	var player: CharacterBody2D = ship.get_node("Player") as CharacterBody2D
	_check(console.get("terminal_font") is SystemFont, "Terminal keeps its monospace system font")
	_check((console.get("command_input") as LineEdit).get_theme_font("font") == console.get("terminal_font"), "Terminal command input does not inherit the Kenney UI font")
	_check(ship.find_child("MissionObjective", true, false) is PanelContainer, "Ship HUD displays the guided mission objective")
	_check(ship.find_child("InteractKeyIcon", true, false) is TextureRect, "Interaction prompt uses a keyboard key sprite")
	var radio_topology_state: Label = console.find_child("TopologyRadio", true, false).find_child("State", true, false) as Label
	var gateway_topology_state: Label = console.find_child("TopologyGateway", true, false).find_child("State", true, false) as Label
	_check(radio_topology_state.text == network_state.call("get_radio_state"), "Network topology shows the current radio state")
	_check(gateway_topology_state.text == "SEM ROTA", "Network topology labels the unreachable gateway")
	network_state.call("set_frequency", 0)
	_check(radio_topology_state.text == "OPERACIONAL", "Network topology updates after a radio configuration changes")
	network_state.call("reset_mission")
	_check(mission.get("objective_id") == &"terminal", "New run begins by directing the player to the terminal")
	ship.set("nearby_screen_id", &"terminal")
	ship.call("_try_open_nearby_equipment")
	_check(console.get("active_equipment_screen_id") == &"terminal", "Interacting opens the nearby maintenance terminal")
	_check(mission.get("objective_id") == &"radio", "Using the terminal advances the mission objective")
	_check(not player.movement_enabled, "Movement is disabled while interacting with a device")
	var escape_event: InputEventKey = InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	escape_event.physical_keycode = KEY_ESCAPE
	escape_event.pressed = true
	console.call("_input", escape_event)
	_check(not console.visible, "Escape closes the open equipment screen first")
	_check(player.movement_enabled, "Closing an equipment screen restores movement")
	ship.call("_unhandled_key_input", escape_event)
	_check(paused, "Pause menu pauses the ship simulation")
	_check((ship.get("pause_menu") as Control).find_child("ResumeButton", true, false).has_focus(), "Pause menu focuses resume")
	(ship.get("pause_menu") as Control).call("_unhandled_key_input", escape_event)
	_check(not paused, "Resuming unpauses the game")
	await process_frame

	for screen_id: StringName in [&"radio", &"network", &"services", &"terminal"]:
		console.call("open_equipment_screen", screen_id)
		_check(console.get("active_equipment_screen_id") == screen_id, "%s hotspot selects its screen" % screen_id)
		_check((console.get("terminal_panel") as Control).visible == (screen_id == &"terminal"), "%s screen shows only the terminal panel when appropriate" % screen_id)
		if screen_id == &"network":
			var apply_button: Button = console.get("apply_network_button") as Button
			apply_button.pressed.emit()
			_check(apply_button.has_focus(), "Applying network settings keeps keyboard focus on the network screen")
		elif screen_id == &"services":
			var https_button: Button = console.get("enable_https_button") as Button
			https_button.pressed.emit()
			_check(https_button.has_focus(), "Activating HTTPS keeps keyboard focus on the services screen")
		console.call("close_equipment_screen")
	ship.queue_free()
	await process_frame

	print("UI flow failures: %d" % failures)
	quit(1 if failures > 0 else 0)

func _check(condition: bool, label: String) -> void:
	if condition:
		return
	failures += 1
	push_error("FAIL: %s" % label)