extends Area2D
## Монета: висит, качается, собирается.

var main = null
var time := 0.0

@onready var sprite := $Sprite2D


func _ready() -> void:
	main = get_tree().get_first_node_in_group("main")
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	time += delta
	sprite.position.y = sin(time * 5.0) * 2.0


func _on_body_entered(body) -> void:
	if body.is_in_group("player"):
		if main != null:
			main.add_coin(1)
		queue_free()
