extends SceneTree

const TILESET_PATH: String = "res://assets/tilesets/Inside/ship_interior_tileset.tres"
const A2_TEXTURE_PATH: String = "res://assets/tilesets/Inside/A2_SciFi_Inside_Rasak.png"
const A3_TEXTURE_PATH: String = "res://assets/tilesets/Inside/A3_SciFi_Inside_Rasak.png"
const A4_TEXTURE_PATH: String = "res://assets/tilesets/Inside/A4_SciFi_Inside_Rasak.png"
const PROPS_TEXTURE_PATH: String = "res://assets/tilesets/Inside/Tileset_SciFi_Arpartment_2_Rasak.png"
const CELL_SIZE: int = 24
const A3_TILE_SIZE: Vector2i = Vector2i(4, 4)
const A4_TILE_SIZE: Vector2i = Vector2i(2, 2)
const PROPS_CELL_SIZE: int = 16

func _initialize() -> void:
	var a2_texture: Texture2D = load(A2_TEXTURE_PATH) as Texture2D
	var a3_texture: Texture2D = load(A3_TEXTURE_PATH) as Texture2D
	var a4_texture: Texture2D = load(A4_TEXTURE_PATH) as Texture2D
	if a2_texture == null or a3_texture == null or a4_texture == null:
		push_error("Could not load one or more interior atlas textures")
		quit(1)
		return

	var tileset: TileSet = TileSet.new()
	tileset.tile_size = Vector2i(CELL_SIZE, CELL_SIZE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 1)

	var atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas.texture = a2_texture
	atlas.texture_region_size = Vector2i(CELL_SIZE, CELL_SIZE)
	tileset.add_source(atlas, 0)

	var columns: int = a2_texture.get_width() / CELL_SIZE
	var rows: int = a2_texture.get_height() / CELL_SIZE
	for y: int in rows:
		for x: int in columns:
			var coordinates: Vector2i = Vector2i(x, y)
			atlas.create_tile(coordinates)
			_add_full_tile_collision(atlas, coordinates, Vector2i.ONE)

	var a3_atlas: TileSetAtlasSource = _create_large_tile_atlas(
		tileset,
		a3_texture,
		"Inside A3 96px Panels",
		A3_TILE_SIZE,
		1
	)
	var a4_atlas: TileSetAtlasSource = _create_large_tile_atlas(
		tileset,
		a4_texture,
		"Inside A4 48px Details",
		A4_TILE_SIZE,
		2
	)

	var props_texture: Texture2D = load(PROPS_TEXTURE_PATH) as Texture2D
	if props_texture == null:
		push_error("Could not load the apartment props texture")
		quit(1)
		return

	var props_atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	props_atlas.resource_name = "Apartment 2 Equipment"
	props_atlas.texture = props_texture
	props_atlas.texture_region_size = Vector2i(PROPS_CELL_SIZE, PROPS_CELL_SIZE)
	tileset.add_source(props_atlas, 3)
	props_atlas.create_tile(Vector2i(6, 0), Vector2i(3, 6))
	props_atlas.create_tile(Vector2i(9, 0), Vector2i(3, 5))
	props_atlas.create_tile(Vector2i(12, 0), Vector2i(6, 5))

	var save_error: Error = ResourceSaver.save(tileset, TILESET_PATH)
	if save_error != OK:
		push_error("Could not save interior TileSet: %s" % error_string(save_error))
		quit(1)
		return

	print("Saved interior TileSet: A2 %d x %d cells, A3 %d px panels, A4 %d px details, base cell %d px" % [
		columns,
		rows,
		CELL_SIZE * A3_TILE_SIZE.x,
		CELL_SIZE * A4_TILE_SIZE.x,
		CELL_SIZE,
	])
	quit(0)

func _create_large_tile_atlas(
	tileset: TileSet,
	texture: Texture2D,
	resource_name: String,
	tile_size_in_atlas: Vector2i,
	source_id: int
) -> TileSetAtlasSource:
	var tile_atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	tile_atlas.resource_name = resource_name
	tile_atlas.texture = texture
	tile_atlas.texture_region_size = Vector2i(CELL_SIZE, CELL_SIZE)
	tileset.add_source(tile_atlas, source_id)

	var columns: int = texture.get_width() / CELL_SIZE
	var rows: int = texture.get_height() / CELL_SIZE
	for y: int in range(0, rows, tile_size_in_atlas.y):
		for x: int in range(0, columns, tile_size_in_atlas.x):
			var coordinates: Vector2i = Vector2i(x, y)
			tile_atlas.create_tile(coordinates, tile_size_in_atlas)
			_add_full_tile_collision(tile_atlas, coordinates, tile_size_in_atlas)
	return tile_atlas

func _add_full_tile_collision(
	atlas: TileSetAtlasSource,
	coordinates: Vector2i,
	tile_size_in_atlas: Vector2i
) -> void:
	var tile_data: TileData = atlas.get_tile_data(coordinates, 0)
	var half_width: float = float(tile_size_in_atlas.x * CELL_SIZE) / 2.0
	var half_height: float = float(tile_size_in_atlas.y * CELL_SIZE) / 2.0
	tile_data.add_collision_polygon(0)
	tile_data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-half_width, -half_height),
		Vector2(half_width, -half_height),
		Vector2(half_width, half_height),
		Vector2(-half_width, half_height),
	]))