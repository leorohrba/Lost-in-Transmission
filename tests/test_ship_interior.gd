extends SceneTree

var failures: int = 0
const FLOOR_PATTERN_ORIGINS: Array[Vector2i] = [
	Vector2i(0, 6), Vector2i(8, 6),
]

func _initialize() -> void:
	await _run_tests()
	print("ShipInterior test failures: %d" % failures)
	quit(1 if failures > 0 else 0)

func _run_tests() -> void:
	var interior_scene: PackedScene = load("res://scenes/ship_interior.tscn") as PackedScene
	if interior_scene == null:
		_fail("ShipInterior scene could not be loaded")
		return

	var interior: Node2D = interior_scene.instantiate() as Node2D
	root.add_child(interior)
	await process_frame
	await physics_frame

	var player: CharacterBody2D = interior.get_node("Player") as CharacterBody2D
	var camera: Camera2D = interior.get_node("Camera2D") as Camera2D
	var viewport_size: Vector2 = root.get_visible_rect().size
	var expected_camera_zoom: float = minf(viewport_size.x / 816.0, viewport_size.y / 432.0) * 0.94
	var technical_console: Node = interior.get_node("UI/TechnicalInterface")
	var network_state: Node = root.get_node("NetworkState")
	var network_status_before: String = network_state.call("get_status_text")
	var network_state_instance_id: int = network_state.get_instance_id()
	var tileset: TileSet = (interior.get_node("Walls") as TileMapLayer).tile_set
	var atlas: TileSetAtlasSource = tileset.get_source(0) as TileSetAtlasSource
	var a3_atlas: TileSetAtlasSource = tileset.get_source(1) as TileSetAtlasSource
	var a4_atlas: TileSetAtlasSource = tileset.get_source(2) as TileSetAtlasSource
	var props_atlas: TileSetAtlasSource = tileset.get_source(3) as TileSetAtlasSource
	var floor_layer: TileMapLayer = interior.get_node("Floor") as TileMapLayer
	var walls_layer: TileMapLayer = interior.get_node("Walls") as TileMapLayer
	var floor_details_layer: TileMapLayer = interior.get_node("FloorDetails") as TileMapLayer
	var decorations_layer: TileMapLayer = interior.get_node("Decorations") as TileMapLayer
	_check(player != null, "Player instance exists")
	_check(camera.enabled, "Fixed camera is enabled")
	_check(is_equal_approx(camera.zoom.x, expected_camera_zoom) and is_equal_approx(camera.zoom.y, expected_camera_zoom), "Camera fits the 24 px room to the available viewport")
	_check(tileset.tile_size == Vector2i(24, 24), "TileSet uses the source sheets' 24 px base cell")
	_check(atlas.get_atlas_grid_size() == Vector2i(32, 24), "A2 atlas covers the 768 x 576 source")
	_check(a3_atlas.get_atlas_grid_size() == Vector2i(16, 8), "A3 atlas covers the 768 x 384 source with 48 px cells")
	_check(a4_atlas.get_atlas_grid_size() == Vector2i(32, 30), "A4 atlas covers the 768 x 720 source")
	_check(atlas.has_tile(Vector2i(0, 0)), "Atlas cells are paintable")
	_check(atlas.get_tile_data(Vector2i(0, 0), 0).get_collision_polygons_count(0) > 0, "A2 cells have full-cell collision data")
	_check(a4_atlas.has_tile(Vector2i(7, 13)), "A4 wall tiles are individually separated in the atlas")
	_check(a4_atlas.get_tile_size_in_atlas(Vector2i(7, 13)) == Vector2i.ONE, "A4 wall tile uses one 24 px cell")
	_check(walls_layer.position == Vector2.ZERO, "Walls share the floor layer origin")
	_check(walls_layer.get_cell_source_id(Vector2i(-16, -9)) == 2, "Top wall uses the A4 source")
	_check(walls_layer.get_cell_atlas_coords(Vector2i(-16, -9)) == Vector2i(6, 12), "Top wall uses A4 tile (6, 12)")
	_check(walls_layer.get_cell_atlas_coords(Vector2i(-17, -8)) == Vector2i(7, 13), "Left wall uses A4 tile (7, 13)")
	_check(walls_layer.get_cell_atlas_coords(Vector2i(16, -8)) == Vector2i(4, 14), "Right wall uses A4 tile (4, 14)")
	_check(walls_layer.get_cell_atlas_coords(Vector2i(-16, 8)) == Vector2i(5, 12), "Bottom wall uses A4 tile (5, 12)")
	_check(walls_layer.get_cell_atlas_coords(Vector2i(-17, -9)) == Vector2i(7, 11), "Top-left corner uses A4 tile (7, 11)")
	_check(walls_layer.get_cell_atlas_coords(Vector2i(16, -9)) == Vector2i(6, 11), "Top-right corner uses A4 tile (6, 11)")
	_check(walls_layer.get_cell_atlas_coords(Vector2i(-17, 8)) == Vector2i(7, 10), "Bottom-left corner uses A4 tile (7, 10)")
	_check(walls_layer.get_cell_atlas_coords(Vector2i(16, 8)) == Vector2i(6, 10), "Bottom-right corner uses A4 tile (6, 10)")
	_check(props_atlas.get_tile_size_in_atlas(Vector2i(9, 0)) == Vector2i(3, 5), "Workstation prop uses its multi-cell atlas region")
	_check(floor_layer.get_used_cells().size() == 512, "Floor covers the 32 x 16 interior")
	var observed_floor_patterns: Array[Vector2i] = []
	for block_y: int in 4:
		for block_x: int in 8:
			var block_origin_cell: Vector2i = Vector2i(-16 + block_x * 4, -8 + block_y * 4)
			var pattern_origin: Vector2i = floor_layer.get_cell_atlas_coords(block_origin_cell)
			_check(FLOOR_PATTERN_ORIGINS.has(pattern_origin), "Floor block starts at a declared 4 x 4 A2 pattern")
			if not observed_floor_patterns.has(pattern_origin):
				observed_floor_patterns.append(pattern_origin)
			for offset_y: int in 4:
				for offset_x: int in 4:
					var cell: Vector2i = block_origin_cell + Vector2i(offset_x, offset_y)
					_check(floor_layer.get_cell_atlas_coords(cell) == pattern_origin + Vector2i(offset_x, offset_y), "Floor block preserves all 16 cells of its A2 pattern")
	_check(observed_floor_patterns.size() == 2, "Both graphite and blue floor patterns appear in the room")
	_check(walls_layer.get_used_cells().size() == 100, "Wall ring fills the 32 x 16 floor perimeter")
	_check(floor_details_layer.get_used_cells().is_empty(), "No leftover A4 tiles overlay the new floor")
	_check(decorations_layer.get_used_cells().size() == 5, "A4 indicator panels decorate the north wall")
	_check(not floor_layer.collision_enabled, "Floor layer does not block movement")
	_check(walls_layer.collision_enabled, "Walls layer blocks movement")
	_check((interior.get_node("RoomBounds/Top").shape as RectangleShape2D).size == Vector2(816, 24), "Room bounds align with the wall perimeter")
	var radio_station: Sprite2D = interior.get_node("Furniture/RadioStation") as Sprite2D
	_check(radio_station.texture.resource_path == "res://assets/tilesets/Inside/radio_sprite.png", "Radio screen has its dedicated radio sprite")
	var network_station: Sprite2D = interior.get_node("Furniture/NetworkStation") as Sprite2D
	_check(network_station.texture.resource_path == "res://assets/tilesets/Inside/sprite_pc_1.png", "Network settings have their dedicated computer sprite")
	var services_station: Sprite2D = interior.get_node("Furniture/ServicesStation") as Sprite2D
	_check(services_station.texture.resource_path == "res://assets/tilesets/Inside/pc_sprite_2.png", "Services and certificates have their dedicated computer sprite")
	var terminal_station: Sprite2D = interior.get_node("Furniture/TerminalStation") as Sprite2D
	_check(terminal_station.texture.resource_path == "res://assets/tilesets/Inside/pc_sprite_3.png", "Command terminal has its dedicated computer sprite")
	_check(interior.get_node("Interactables") is Node2D, "Interactables container is ready")
	_check(interior.get_node("UI") is CanvasLayer, "UI canvas layer is ready")
	_check(not technical_console.visible, "Technical console starts hidden in the ship interior")
	_check(player.movement_enabled, "Player can move before opening equipment screens")
	_check(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/main_menu.tscn", "Game starts in the main menu")

	var equipment_access_points: Array[Dictionary] = [
		{"screen_id": &"radio", "position": Vector2(-285, -40)},
		{"screen_id": &"network", "position": Vector2(-125, -40)},
		{"screen_id": &"services", "position": Vector2(45, -40)},
		{"screen_id": &"terminal", "position": Vector2(240, -40)},
	]
	for access_index: int in equipment_access_points.size():
		var access_point: Dictionary = equipment_access_points[access_index]
		if access_index == 0:
			player.global_position = access_point["position"]
		else:
			var horizontal_distance: float = access_point["position"].x - player.global_position.x
			var movement_action: StringName = &"move_right" if horizontal_distance > 0.0 else &"move_left"
			Input.action_press(movement_action)
			var travel_frames: int = ceili(absf(horizontal_distance) / player.speed * Engine.physics_ticks_per_second) + 2
			for _frame: int in travel_frames:
				await physics_frame
			Input.action_release(movement_action)
		await physics_frame
		await physics_frame
		_check(interior.get("nearby_screen_id") == access_point["screen_id"], "%s equipment becomes available in range" % access_point["screen_id"])
		var interact_event: InputEventKey = InputEventKey.new()
		interact_event.physical_keycode = KEY_E
		interact_event.pressed = true
		interior.call("_unhandled_key_input", interact_event)
		_check(technical_console.visible, "%s equipment opens the technical console" % access_point["screen_id"])
		_check(technical_console.get("active_equipment_screen_id") == access_point["screen_id"], "%s equipment opens its matching screen" % access_point["screen_id"])
		_check(not player.movement_enabled, "Player movement pauses while the console is open")
		if access_index == 0:
			var escape_event: InputEventKey = InputEventKey.new()
			escape_event.keycode = KEY_ESCAPE
			escape_event.physical_keycode = KEY_ESCAPE
			escape_event.pressed = true
			technical_console.call("_input", escape_event)
		elif access_index == 1:
			var close_button: Button = technical_console.find_child("CloseConsoleButton", true, false) as Button
			close_button.pressed.emit()
		else:
			technical_console.call("close_equipment_screen")
		await process_frame
		_check(not technical_console.visible, "Closing the console returns to the room")
		_check(player.movement_enabled, "Closing the console restores movement")
	_check(network_state.get_instance_id() == network_state_instance_id, "Equipment screens preserve the existing NetworkState instance")
	_check(network_state.call("get_status_text") == network_status_before, "Opening and closing screens does not alter network state")

	player.global_position = Vector2.ZERO
	await physics_frame

	player.global_position = Vector2(160, 0)
	Input.action_press("move_right")
	for _frame: int in 120:
		await physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x >= 360.0 and player.global_position.x < 384.0, "Player stops at the room's right wall (x=%s)" % player.global_position.x)
	_check(camera.global_position == Vector2.ZERO, "Camera remains fixed as the player moves")

	var walls: TileMapLayer = interior.get_node("Walls") as TileMapLayer
	walls.set_cell(Vector2i(3, 0), 0, Vector2i(0, 0))
	walls.update_internals()
	player.global_position = Vector2(24, 8)
	Input.action_press("move_right")
	for _frame: int in 60:
		await physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x >= 48.0 and player.global_position.x < 72.0, "Walls atlas tile blocks the player")
	walls.erase_cell(Vector2i(3, 0))
	walls.update_internals()
	player.global_position = Vector2(45, 0)
	Input.action_press("move_up")
	for _frame: int in 60:
		await physics_frame
	Input.action_release("move_up")
	_check(player.global_position.y > -60.0 and player.global_position.y < -30.0, "Services station blocks the player")

	interior.queue_free()
	await process_frame

func _check(condition: bool, label: String) -> void:
	if condition:
		return
	failures += 1
	push_error("FAIL: %s" % label)

func _fail(message: String) -> void:
	failures += 1
	push_error(message)