extends CharacterBody2D

const WALK_SHEET_PATH: String = "res://assets/astronaut_v1.2/idle_walk(64,64).png"
const IDLE_SHEET_PATH: String = "res://assets/astronaut_v1.2/idle_breath(64,64).png"
const FRAME_SIZE: int = 64

@export var speed: float = 120.0
@export var movement_enabled: bool = true

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_register_movement_actions()
	animated_sprite.sprite_frames = _make_sprite_frames()
	animated_sprite.play("idle")

func _physics_process(_delta: float) -> void:
	if not movement_enabled:
		velocity = Vector2.ZERO
		animated_sprite.play("idle")
		move_and_slide()
		return

	var direction: Vector2 = _get_movement_direction()
	velocity = direction * speed
	if direction.x != 0.0:
		animated_sprite.flip_h = direction.x < 0.0
	move_and_slide()
	animated_sprite.play("walk" if direction != Vector2.ZERO else "idle")

func set_movement_enabled(enabled: bool) -> void:
	movement_enabled = enabled
	if not enabled:
		velocity = Vector2.ZERO

func _get_movement_direction() -> Vector2:
	if Input.is_action_pressed("move_up"):
		return Vector2.UP
	if Input.is_action_pressed("move_down"):
		return Vector2.DOWN
	if Input.is_action_pressed("move_left"):
		return Vector2.LEFT
	if Input.is_action_pressed("move_right"):
		return Vector2.RIGHT
	return Vector2.ZERO

func _register_movement_actions() -> void:
	_register_action("move_up", [KEY_W, KEY_UP])
	_register_action("move_down", [KEY_S, KEY_DOWN])
	_register_action("move_left", [KEY_A, KEY_LEFT])
	_register_action("move_right", [KEY_D, KEY_RIGHT])
	_register_action("interact", [KEY_E])

func _register_action(action_name: StringName, keys: Array[int]) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key_code: int in keys:
		var key_event: InputEventKey = InputEventKey.new()
		key_event.physical_keycode = key_code
		if not InputMap.action_has_event(action_name, key_event):
			InputMap.action_add_event(action_name, key_event)

func _make_sprite_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 5.0)
	frames.set_animation_loop("idle", true)
	frames.add_animation("walk")
	frames.set_animation_speed("walk", 8.0)
	frames.set_animation_loop("walk", true)

	var walk_sheet: Texture2D = load(WALK_SHEET_PATH) as Texture2D
	var idle_sheet: Texture2D = load(IDLE_SHEET_PATH) as Texture2D
	for column: int in 4:
		frames.add_frame("walk", _frame_texture(walk_sheet, column, 0))
		frames.add_frame("idle", _frame_texture(idle_sheet, column, 0))
	return frames

func _frame_texture(sheet: Texture2D, column: int, row: int) -> AtlasTexture:
	var frame: AtlasTexture = AtlasTexture.new()
	frame.atlas = sheet
	frame.region = Rect2(column * FRAME_SIZE, row * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
	return frame