extends SceneTree

const SCENE_PATH: String = "res://scenes/ship_interior.tscn"
const CELL_SIZE: int = 24
const FLOOR_PATTERN_SIZE: int = 4
const FLOOR_PATTERN_ORIGINS: Array[Vector2i] = [Vector2i(0, 6), Vector2i(8, 6)]
const WALL_TOP_TILE: Vector2i = Vector2i(6, 12)
const WALL_BOTTOM_TILE: Vector2i = Vector2i(5, 12)
const WALL_LEFT_TILE: Vector2i = Vector2i(7, 13)
const WALL_RIGHT_TILE: Vector2i = Vector2i(4, 14)
const WALL_TOP_LEFT_CORNER_TILE: Vector2i = Vector2i(7, 11)
const WALL_TOP_RIGHT_CORNER_TILE: Vector2i = Vector2i(6, 11)
const WALL_BOTTOM_LEFT_CORNER_TILE: Vector2i = Vector2i(7, 10)
const WALL_BOTTOM_RIGHT_CORNER_TILE: Vector2i = Vector2i(6, 10)
const A4_WALL_DETAILS: Array[Vector2i] = [
	Vector2i(12, 0), Vector2i(16, 0), Vector2i(20, 0), Vector2i(24, 0), Vector2i(28, 0),
]
const FLOOR_LEFT: int = -16
const FLOOR_RIGHT: int = 15
const FLOOR_TOP: int = -8
const FLOOR_BOTTOM: int = 7
const WALL_LEFT: int = FLOOR_LEFT - 1
const WALL_TOP: int = FLOOR_TOP - 1
const WALL_RIGHT: int = FLOOR_RIGHT + 1
const WALL_BOTTOM: int = FLOOR_BOTTOM + 1

func _initialize() -> void:
	var source_scene: PackedScene = load(SCENE_PATH) as PackedScene
	if source_scene == null:
		push_error("Could not load ShipInterior scene")
		quit(1)
		return

	var interior: Node2D = source_scene.instantiate() as Node2D
	var floor_layer: TileMapLayer = interior.get_node("Floor") as TileMapLayer
	var walls_layer: TileMapLayer = interior.get_node("Walls") as TileMapLayer
	var decorations_layer: TileMapLayer = _get_or_create_layer(interior, "Decorations", floor_layer.tile_set, -8)
	var floor_details_layer: TileMapLayer = _get_or_create_layer(interior, "FloorDetails", floor_layer.tile_set, -9)
	walls_layer.position = Vector2.ZERO
	decorations_layer.position = Vector2(12, 12)
	floor_details_layer.position = Vector2(12, 12)
	_set_local_position(interior, "Furniture/RadioStation", Vector2(-285, -94))
	_set_local_position(interior, "Furniture/NetworkStation", Vector2(-125, -105))
	_set_local_position(interior, "Furniture/ServicesStation", Vector2(45, -130))
	_set_local_position(interior, "Furniture/TerminalStation", Vector2(240, -124))
	_set_local_position(interior, "FurnitureCollisions/RadioStationBlocker", Vector2(-285, -72))
	_set_local_position(interior, "FurnitureCollisions/NetworkStationBlocker", Vector2(-125, -72))
	_set_local_position(interior, "FurnitureCollisions/ServicesStationBlocker", Vector2(45, -72))
	_set_local_position(interior, "FurnitureCollisions/TerminalStationBlocker", Vector2(240, -72))
	_set_local_position(interior, "Interactables/RadioScreen", Vector2(-285, -40))
	_set_local_position(interior, "Interactables/NetworkScreen", Vector2(-125, -40))
	_set_local_position(interior, "Interactables/ServicesScreen", Vector2(45, -40))
	_set_local_position(interior, "Interactables/MaintenanceTerminal", Vector2(240, -40))
	(interior.get_node("Camera2D") as Camera2D).zoom = Vector2(1.25, 1.25)
	_configure_room_bounds(interior)
	floor_layer.clear()
	floor_details_layer.clear()
	walls_layer.clear()
	decorations_layer.clear()
	for y: int in range(FLOOR_TOP, FLOOR_BOTTOM + 1):
		for x: int in range(FLOOR_LEFT, FLOOR_RIGHT + 1):
			var block_x: int = (x - FLOOR_LEFT) / FLOOR_PATTERN_SIZE
			var block_y: int = (y - FLOOR_TOP) / FLOOR_PATTERN_SIZE
			var pattern_origin: Vector2i = FLOOR_PATTERN_ORIGINS[0]
			if block_y == 1 and block_x in [3, 4]:
				pattern_origin = FLOOR_PATTERN_ORIGINS[1]
			var pattern_offset: Vector2i = Vector2i(
				posmod(x - FLOOR_LEFT, FLOOR_PATTERN_SIZE),
				posmod(y - FLOOR_TOP, FLOOR_PATTERN_SIZE)
			)
			floor_layer.set_cell(Vector2i(x, y), 0, pattern_origin + pattern_offset)

	walls_layer.set_cell(Vector2i(WALL_LEFT, WALL_TOP), 2, WALL_TOP_LEFT_CORNER_TILE)
	walls_layer.set_cell(Vector2i(WALL_RIGHT, WALL_TOP), 2, WALL_TOP_RIGHT_CORNER_TILE)
	walls_layer.set_cell(Vector2i(WALL_LEFT, WALL_BOTTOM), 2, WALL_BOTTOM_LEFT_CORNER_TILE)
	walls_layer.set_cell(Vector2i(WALL_RIGHT, WALL_BOTTOM), 2, WALL_BOTTOM_RIGHT_CORNER_TILE)
	for x: int in range(FLOOR_LEFT, FLOOR_RIGHT + 1):
		walls_layer.set_cell(Vector2i(x, WALL_TOP), 2, WALL_TOP_TILE)
		walls_layer.set_cell(Vector2i(x, WALL_BOTTOM), 2, WALL_BOTTOM_TILE)
	for y: int in range(FLOOR_TOP, FLOOR_BOTTOM + 1):
		walls_layer.set_cell(Vector2i(WALL_LEFT, y), 2, WALL_LEFT_TILE)
		walls_layer.set_cell(Vector2i(WALL_RIGHT, y), 2, WALL_RIGHT_TILE)

	for index: int in A4_WALL_DETAILS.size():
		var wall_detail_position: Vector2i = Vector2i(-14 + index * 6, -10)
		decorations_layer.set_cell(wall_detail_position, 2, A4_WALL_DETAILS[index])

	floor_layer.update_internals()
	walls_layer.update_internals()
	decorations_layer.update_internals()
	var output_scene: PackedScene = PackedScene.new()
	var pack_error: Error = output_scene.pack(interior)
	if pack_error != OK:
		push_error("Could not pack ShipInterior: %s" % error_string(pack_error))
		quit(1)
		return

	var save_error: Error = ResourceSaver.save(output_scene, SCENE_PATH)
	if save_error != OK:
		push_error("Could not save ShipInterior layout: %s" % error_string(save_error))
		quit(1)
		return

	interior.free()
	print("Saved ShipInterior: aligned 24 px A4 wall tiles and A4 wall details")
	quit(0)

func _get_or_create_layer(root_node: Node2D, layer_name: String, tile_set: TileSet, layer_z_index: int) -> TileMapLayer:
	var layer: TileMapLayer = root_node.get_node_or_null(layer_name) as TileMapLayer
	if layer == null:
		layer = TileMapLayer.new()
		layer.name = layer_name
		root_node.add_child(layer)
		layer.owner = root_node
	layer.tile_set = tile_set
	layer.collision_enabled = false
	layer.z_index = layer_z_index
	return layer

func _configure_room_bounds(interior: Node2D) -> void:
	var top: CollisionShape2D = interior.get_node("RoomBounds/Top") as CollisionShape2D
	var bottom: CollisionShape2D = interior.get_node("RoomBounds/Bottom") as CollisionShape2D
	var left: CollisionShape2D = interior.get_node("RoomBounds/Left") as CollisionShape2D
	var right: CollisionShape2D = interior.get_node("RoomBounds/Right") as CollisionShape2D
	(top.shape as RectangleShape2D).size = Vector2(816, 24)
	(bottom.shape as RectangleShape2D).size = Vector2(816, 24)
	left.shape = RectangleShape2D.new()
	(left.shape as RectangleShape2D).size = Vector2(24, 432)
	right.shape = RectangleShape2D.new()
	(right.shape as RectangleShape2D).size = Vector2(24, 432)
	top.position = Vector2(0, -192)
	bottom.position = Vector2(0, 192)
	left.position = Vector2(-384, 0)
	right.position = Vector2(384, 0)

func _set_local_position(root_node: Node, node_path: NodePath, new_position: Vector2) -> void:
	var positioned_node: Node2D = root_node.get_node(node_path) as Node2D
	positioned_node.position = new_position