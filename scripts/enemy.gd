extends CharacterBody2D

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
var offsets := {}

@onready var sprite := $Sprite2D
@onready var shape := $CollisionShape2D
@onready var hurt := $Hurt


func _ready() -> void:
	main = get_tree().get_first_node_in_group("main")
	hurt.body_entered.connect(_on_touch)
	sprite.scale = Vector2(0.25, 0.25)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for tex in [GOOMBA[0], GOOMBA[1], GOOMBA_FLAT, KOOPA[0], KOOPA[1], KOOPA_SHELL]:
		offsets[tex] = _calc_bottom_offset(tex)
	_apply_pose()


func _calc_bottom_offset(tex: Texture2D) -> float:
	var img := tex.get_image()
	var h := img.get_height()
	var w := img.get_width()
	var bottom := h - 1
	for y in range(h - 1, -1, -1):
		var found := false
		for x in range(w):
			if img.get_pixel(x, y).a > 0.05:
				bottom = y
				found = true
				break
		if found:
			break
	return h * 0.5 - (bottom + 1)


func _set_tex(tex: Texture2D) -> void:
	sprite.texture = tex
	sprite.offset = Vector2(0, offsets.get(tex, -tex.get_height() * 0.5))


func _apply_pose() -> void:
	var rect := RectangleShape2D.new()
	if kind == "koopa":
		rect.size = Vector2(12, 22)
		shape.position = Vector2(0, -11)
		_set_tex(KOOPA_SHELL if shell else KOOPA[0])
	else:
		rect.size = Vector2(14, 16)
		shape.position = Vector2(0, -8)
		_set_tex(GOOMBA[0])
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
		_set_tex(GOOMBA[int(timer / 0.18) % 2])
	elif not shell and kind == "koopa":
		_set_tex(KOOPA[int(timer / 0.18) % 2])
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
		_set_tex(GOOMBA_FLAT)
		if main != null:
			main.add_score(100)
	elif shell:
		dead = true
		vanish = 0.2
		if main != null:
			main.add_score(200)
	else:
		shell = true
		_set_tex(KOOPA_SHELL)
		var rect := RectangleShape2D.new()
		rect.size = Vector2(14, 16)
		shape.set_deferred("shape", rect)
		shape.set_deferred("position", Vector2(0, -8))
		if main != null:
			main.add_score(100)
