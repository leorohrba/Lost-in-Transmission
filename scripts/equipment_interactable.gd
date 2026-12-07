extends Area2D

signal player_entered(screen_id: StringName, equipment_title: String)
signal player_exited(screen_id: StringName)

@export var screen_id: StringName = &"radio"
@export var equipment_title: String = "EQUIPAMENTO"

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_entered.emit(screen_id, equipment_title)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_exited.emit(screen_id)