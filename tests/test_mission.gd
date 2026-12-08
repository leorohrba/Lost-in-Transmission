extends SceneTree

func _initialize() -> void:
	var state: Node = get_root().get_node("NetworkState")
	var mission: Node = get_root().get_node("MissionManager")
	await process_frame
	if state.call("is_mission_complete"):
		push_error("Mission should start incomplete")
		quit(1)
		return
	if mission.get("objective_id") != &"terminal":
		push_error("Opening objective should direct the player to the maintenance terminal")
		quit(1)
		return

	mission.call("record_interaction", &"terminal")
	if mission.get("objective_id") != &"radio":
		push_error("Visiting the maintenance terminal should advance the objective to radio")
		quit(1)
		return

	state.call("set_frequency", 0)
	state.call("set_modulation", 0)
	if not state.call("is_radio_operational"):
		push_error("Radio should be operational after a valid frequency and modulation")
		quit(1)
		return
	if mission.get("objective_id") != &"network":
		push_error("An operational radio should advance the objective to network configuration")
		quit(1)
		return

	state.call("configure_network", "10.0.0.20", "255.255.255.0", "10.0.0.1")
	if not state.call("is_network_operational"):
		push_error("Network should be operational after valid configuration")
		quit(1)
		return
	if mission.get("objective_id") != &"services":
		push_error("An operational network should advance the objective to HTTPS services")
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
	if mission.get("objective_id") != &"complete":
		push_error("A successful HTTPS request should complete the guided mission")
		quit(1)
		return

	mission.call("reset_mission")
	if mission.get("objective_id") != &"terminal" or state.call("is_mission_complete"):
		push_error("Starting a new mission should reset both objective and network state")
		quit(1)
		return

	print("Mission progression passed")
	quit(0)