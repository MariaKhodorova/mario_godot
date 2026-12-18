extends StaticBody2D
## Кирпич и ?-блок. Бьётся головой снизу. Вид задаётся в сцене.

const TEX_BRICK := preload("res://assets/sprites/Brick.png")
const TEX_MYSTERY := preload("res://assets/sprites/MysteryBlock.png")
const TEX_EMPTY := preload("res://assets/sprites/EmptyBlock.png")

@export var kind := "brick"

var used := false
var main = null

@onready var sprite := $Sprite2D


func _ready() -> void:
	main = get_tree().get_first_node_in_group("main")
	sprite.texture = TEX_MYSTERY if kind == "mystery" else TEX_BRICK


func hit() -> void:
	if used:
		return
	used = true
	_bump()
	if kind == "mystery":
		sprite.texture = TEX_EMPTY
		if main != null:
			main.hit_mystery(global_position)
	else:
		if main != null:
			main.break_block(global_position)
		await get_tree().create_timer(0.10).timeout
		queue_free()


func _bump() -> void:
	var t := create_tween()
	t.tween_property(sprite, "position:y", -5.0, 0.06)
	t.tween_property(sprite, "position:y", 0.0, 0.06)
