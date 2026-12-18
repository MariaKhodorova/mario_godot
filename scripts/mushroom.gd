extends CharacterBody2D
## Гриб: вылезает из ?-блока и бегает. Даёт большого Марио.

const GRAVITY := 900.0
const SPEED := 40.0

var dir := 1
var emerging := true
var picked := false
var main = null

@onready var sprite := $Sprite2D
@onready var touch := $Hurt


func _ready() -> void:
	main = get_tree().get_first_node_in_group("main")
	touch.body_entered.connect(_on_touch)

	set_physics_process(false)
	var t := create_tween()
	t.tween_property(self, "position:y", position.y - 16.0, 0.3)
	t.finished.connect(_on_emerge_done)


func _on_emerge_done() -> void:
	emerging = false
	set_physics_process(true)
	# если игрок уже стоит на грибе — подобрать сразу
	for body in touch.get_overlapping_bodies():
		_on_touch(body)


func _physics_process(delta: float) -> void:
	velocity.y = min(velocity.y + GRAVITY * delta, 400.0)
	velocity.x = dir * SPEED
	move_and_slide()
	if is_on_wall():
		dir = -dir
	if position.y > 300.0:
		queue_free()


func _on_touch(body) -> void:
	if picked or emerging or not body.is_in_group("player"):
		return
	picked = true
	body.call_deferred("grow")
	if main != null:
		main.add_score(1000)
	queue_free()
