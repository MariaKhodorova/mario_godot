extends CharacterBody2D
## Гумба и купа. Ходят, умирают от прыжка сверху. Вид врага задаётся в сцене.

const GRAVITY := 900.0

const GOOMBA := [
	preload("res://assets/sprites/Goomba_Walk1.png"),
	preload("res://assets/sprites/Goomba_Walk2.png"),
]
const GOOMBA_FLAT := preload("res://assets/sprites/Goomba_Flat.png")
const KOOPA := [
	preload("res://assets/sprites/Koopa_Walk1.png"),
	preload("res://assets/sprites/Koopa_Walk2.png"),
]
const KOOPA_SHELL := preload("res://assets/sprites/Koopa_Shell.png")

@export var kind := "goomba"

var dir := -1
var speed := 28.0
var dead := false
var shell := false
var vanish := 0.0
var timer := 0.0
var main = null

@onready var sprite := $Sprite2D
@onready var shape := $CollisionShape2D
@onready var hurt := $Hurt


func _ready() -> void:
	main = get_tree().get_first_node_in_group("main")
	hurt.body_entered.connect(_on_touch)
	sprite.scale = Vector2(0.25, 0.25)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_apply_pose()


func _apply_pose() -> void:
	var rect := RectangleShape2D.new()
	if kind == "koopa":
		rect.size = Vector2(12, 22)
		shape.position = Vector2(0, -11)
		sprite.offset = Vector2(0, -48)
		sprite.texture = KOOPA_SHELL if shell else KOOPA[0]
	else:
		rect.size = Vector2(14, 16)
		shape.position = Vector2(0, -8)
		sprite.offset = Vector2(0, -32)
		sprite.texture = GOOMBA[0]
	shape.shape = rect


func _physics_process(delta: float) -> void:
	if dead:
		vanish -= delta
		if vanish <= 0.0:
			queue_free()
		return

	velocity.y = min(velocity.y + GRAVITY * delta, 400.0)
	velocity.x = 0.0 if shell else dir * speed
	move_and_slide()

	if is_on_wall():
		dir = -dir
	if position.y > 300.0:
		queue_free()
		return

	timer += delta
	if not shell and kind == "goomba":
		sprite.texture = GOOMBA[int(timer / 0.18) % 2]
	elif not shell and kind == "koopa":
		sprite.texture = KOOPA[int(timer / 0.18) % 2]
		sprite.flip_h = dir > 0


func _on_touch(body) -> void:
	if dead or not body.is_in_group("player"):
		return
	var from_above: bool = body.velocity.y > 20.0 and body.position.y < position.y - 4.0
	if from_above:
		_stomp(body)
	else:
		body.call_deferred("hurt")


func _stomp(body) -> void:
	body.call_deferred("bounce")
	if kind == "goomba":
		dead = true
		vanish = 0.4
		sprite.texture = GOOMBA_FLAT
		if main != null:
			main.add_score(100)
	elif shell:
		dead = true
		vanish = 0.2
		if main != null:
			main.add_score(200)
	else:
		shell = true
		sprite.texture = KOOPA_SHELL
		sprite.offset = Vector2(0, -48)
		var rect := RectangleShape2D.new()
		rect.size = Vector2(14, 16)
		shape.set_deferred("shape", rect)
		shape.set_deferred("position", Vector2(0, -8))
		if main != null:
			main.add_score(100)
