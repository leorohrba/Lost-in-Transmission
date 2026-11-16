extends SceneTree

func _initialize() -> void:
	var state: Node = get_root().get_node("NetworkState")
	if state.call("is_mission_complete"):
		push_error("Mission should start incomplete")
		quit(1)
		return

	state.call("set_frequency", 0)
	state.call("set_modulation", 0)
	if not state.call("is_radio_operational"):
		push_error("Radio should be operational after a valid frequency and modulation")
		quit(1)
		return

	state.call("configure_network", "10.0.0.20", "255.255.255.0", "10.0.0.1")
	if not state.call("is_network_operational"):
		push_error("Network should be operational after valid configuration")
		quit(1)
		return

	state.call("enable_https_service")
	state.call("validate_certificate", "ground-control.local")
	if not String(state.call("get_curl_result", "https://ground-control.local")).contains("200 OK"):
		push_error("Final HTTPS request should succeed")
		quit(1)
		return
	if not state.call("is_mission_complete"):
		push_error("Mission should be complete after all incidents are resolved")
		quit(1)
		return

	print("Mission progression passed")
	quit(0)