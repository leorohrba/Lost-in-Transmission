extends SceneTree

var failures: int = 0

func _initialize() -> void:
	await _run_tests()
	print("Player test failures: %d" % failures)
	quit(1 if failures > 0 else 0)

func _run_tests() -> void:
	var player_scene: PackedScene = load("res://scenes/player.tscn") as PackedScene
	if player_scene == null:
		_fail("Player scene could not be loaded")
		return

	var player: CharacterBody2D = player_scene.instantiate() as CharacterBody2D
	root.add_child(player)
	await process_frame
	await physics_frame

	var sprite: AnimatedSprite2D = player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_check(sprite.sprite_frames.has_animation("idle"), "Idle animation exists")
	_check(sprite.sprite_frames.has_animation("walk"), "Walk animation exists")
	_check(sprite.sprite_frames.get_frame_count("idle") == 4, "Idle uses four existing frames")
	_check(sprite.sprite_frames.get_frame_count("walk") == 4, "Walk uses four existing frames")
	_check(_has_key_binding("move_up", KEY_W), "W is bound to up")
	_check(_has_key_binding("move_up", KEY_UP), "Up arrow is bound to up")
	_check(_has_key_binding("move_down", KEY_S), "S is bound to down")
	_check(_has_key_binding("move_down", KEY_DOWN), "Down arrow is bound to down")
	_check(_has_key_binding("move_left", KEY_A), "A is bound to left")
	_check(_has_key_binding("move_left", KEY_LEFT), "Left arrow is bound to left")
	_check(_has_key_binding("move_right", KEY_D), "D is bound to right")
	_check(_has_key_binding("move_right", KEY_RIGHT), "Right arrow is bound to right")

	var directions: Array[Dictionary] = [
		{"action": "move_up", "expected": Vector2.UP},
		{"action": "move_down", "expected": Vector2.DOWN},
		{"action": "move_left", "expected": Vector2.LEFT},
		{"action": "move_right", "expected": Vector2.RIGHT},
	]
	for direction: Dictionary in directions:
		var expected_direction: Vector2 = direction["expected"]
		var previous_flip_h: bool = sprite.flip_h
		var start: Vector2 = player.global_position
		Input.action_press(direction["action"])
		await physics_frame
		Input.action_release(direction["action"])
		var movement: Vector2 = player.global_position - start
		_check(movement.dot(expected_direction) > 0.0, "%s movement works" % direction["action"])
		_check(movement.x == 0.0 or movement.y == 0.0, "%s movement has no diagonal component" % direction["action"])
		if expected_direction.x != 0.0:
			_check(sprite.flip_h == (expected_direction.x < 0.0), "%s faces its movement direction" % direction["action"])
		else:
			_check(sprite.flip_h == previous_flip_h, "%s preserves the last horizontal facing" % direction["action"])

	var start: Vector2 = player.global_position
	var flip_before_priority: bool = sprite.flip_h
	Input.action_press("move_up")
	Input.action_press("move_right")
	await physics_frame
	Input.action_release("move_up")
	Input.action_release("move_right")
	var priority_movement: Vector2 = player.global_position - start
	_check(priority_movement.x == 0.0 and priority_movement.y < 0.0, "Simultaneous input resolves to one direction")
	_check(sprite.flip_h == flip_before_priority, "Vertical priority preserves horizontal facing")

	player.set_movement_enabled(false)
	var flip_before_disable: bool = sprite.flip_h
	start = player.global_position
	Input.action_press("move_down")
	await physics_frame
	Input.action_release("move_down")
	_check(player.global_position == start, "Disabled movement remains stationary")
	_check(sprite.flip_h == flip_before_disable, "Disabled movement preserves horizontal facing")
	player.queue_free()
	await process_frame

func _check(condition: bool, label: String) -> void:
	if condition:
		return
	failures += 1
	push_error("FAIL: %s" % label)

func _fail(message: String) -> void:
	failures += 1
	push_error(message)

func _has_key_binding(action_name: StringName, key_code: int) -> bool:
	for event: InputEvent in InputMap.action_get_events(action_name):
		if event is InputEventKey and event.physical_keycode == key_code:
			return true
	return false