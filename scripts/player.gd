extends CharacterBody2D

const WALK := 70.0
const RUN := 115.0
const ACCEL := 800.0
const GRAVITY := 900.0
const MAX_FALL := 420.0
const JUMP := -350.0

const S_IDLE := preload("res://assets/sprites/Mario_Small_Idle.png")
const S_RUN1 := preload("res://assets/sprites/Mario_Small_Run1.png")
const S_RUN2 := preload("res://assets/sprites/Mario_Small_Run2.png")
const S_RUN3 := preload("res://assets/sprites/Mario_Small_Run3.png")
const S_JUMP := preload("res://assets/sprites/Mario_Small_Jump.png")
const S_DEATH := preload("res://assets/sprites/Mario_Small_Death.png")

const B_IDLE := preload("res://assets/sprites/Mario_Big_Idle.png")
const B_RUN1 := preload("res://assets/sprites/Mario_Big_Run1.png")
const B_RUN2 := preload("res://assets/sprites/Mario_Big_Run2.png")
const B_RUN3 := preload("res://assets/sprites/Mario_Big_Run3.png")
const B_JUMP := preload("res://assets/sprites/Mario_Big_Jump.png")

var big := false
var facing := 1
var invincible := 0.0
var dead := false
var death_timer := 0.0
var anim_timer := 0.0
var anim_frame := 0
var jump_was := false
var main = null
var offsets := {}

@onready var sprite := $Sprite2D
@onready var shape := $CollisionShape2D


func _ready() -> void:
	add_to_group("player")
	main = get_tree().get_first_node_in_group("main")
	for tex in [S_IDLE, S_RUN1, S_RUN2, S_RUN3, S_JUMP, S_DEATH, B_IDLE, B_RUN1, B_RUN2, B_RUN3, B_JUMP]:
		offsets[tex] = _calc_bottom_offset(tex)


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


func _apply_size() -> void:
	var rect := RectangleShape2D.new()
	if big:
		rect.size = Vector2(10, 30)
		shape.position = Vector2(0, -15)
	else:
		rect.size = Vector2(10, 16)
		shape.position = Vector2(0, -8)
	shape.shape = rect


func _physics_process(delta: float) -> void:
	if dead:
		velocity.y = min(velocity.y + GRAVITY * delta, MAX_FALL)
		position += velocity * delta
		death_timer -= delta
		if death_timer <= 0.0 and main != null:
			main.player_died()
			dead = false
		return

	if invincible > 0.0:
		invincible -= delta
		sprite.visible = int(invincible * 12.0) % 2 == 0
	else:
		sprite.visible = true

	var dir := 0.0
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		dir -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		dir += 1.0
	if dir != 0.0:
		facing = int(sign(dir))

	var running := Input.is_key_pressed(KEY_SHIFT)
	var speed := RUN if running else WALK
	velocity.x = move_toward(velocity.x, dir * speed, ACCEL * delta)

	if not is_on_floor():
		velocity.y = min(velocity.y + GRAVITY * delta, MAX_FALL)

	var jump_now := (
		Input.is_action_pressed("ui_accept")
		or Input.is_key_pressed(KEY_SPACE)
		or Input.is_key_pressed(KEY_Z)
	)
	if jump_now and not jump_was and is_on_floor():
		velocity.y = JUMP
	if velocity.y < 0.0 and not jump_now:
		velocity.y += GRAVITY * 1.6 * delta
	jump_was = jump_now

	move_and_slide()
	_hit_ceiling()
	_animate(delta)

	if position.y > 260.0:
		die()


func _hit_ceiling() -> void:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_normal().y > 0.5:
			var other := c.get_collider()
			if other != null and other.has_method("hit"):
				other.call("hit")


func _animate(delta: float) -> void:
	var tex: Texture2D
	if not is_on_floor():
		tex = B_JUMP if big else S_JUMP
	elif absf(velocity.x) > 10.0:
		anim_timer += delta
		if anim_timer >= 0.10:
			anim_timer = 0.0
			anim_frame = (anim_frame + 1) % 3
		if big:
			tex = [B_RUN1, B_RUN2, B_RUN3][anim_frame]
		else:
			tex = [S_RUN1, S_RUN2, S_RUN3][anim_frame]
	else:
		tex = B_IDLE if big else S_IDLE
	sprite.texture = tex
	sprite.offset.y = offsets.get(tex, -tex.get_height() * 0.5)
	sprite.flip_h = facing < 0


func grow() -> void:
	if big:
		return
	big = true
	_apply_size()


func hurt() -> void:
	if dead or invincible > 0.0:
		return
	if big:
		big = false
		_apply_size()
		invincible = 1.6
	else:
		die()


func die() -> void:
	if dead:
		return
	dead = true
	death_timer = 1.6
	velocity = Vector2(0, -260)
	collision_mask = 0
	z_index = 5
	sprite.texture = S_DEATH
	sprite.offset.y = offsets.get(S_DEATH, -S_DEATH.get_height() * 0.5)
	sprite.flip_h = false


func bounce() -> void:
	velocity.y = -200.0
