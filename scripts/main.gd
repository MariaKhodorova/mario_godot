extends Node2D
## Уровень 1-1. Сцена собрана в редакторе (scenes/main.tscn), тут только логика.

const TILE := 16
const COLS := 220
const LEVEL_W := COLS * TILE
const FLAG_X := 190 * TILE

const MushroomScene := preload("res://scenes/mushroom.tscn")

@onready var world := $World
@onready var clouds := $Clouds
@onready var bushes := $Bushes
@onready var player = $World/Player
@onready var camera := $Camera2D
@onready var score_label := $HUD/Score
@onready var coin_label := $HUD/Coins
@onready var lives_label := $HUD/Lives
@onready var win_label := $HUD/Win

var won := false


func _enter_tree() -> void:
	add_to_group("main")


func _ready() -> void:
	camera.make_current()


func _process(delta: float) -> void:
	if player == null:
		return
	if not won:
		var target_x: float = clampf(player.position.x, 160.0, LEVEL_W - 160.0)
		camera.position.x = lerpf(camera.position.x, target_x, minf(1.0, delta * 8.0))
		camera.position.y = 90.0

	clouds.position.x = camera.position.x * 0.80
	bushes.position.x = camera.position.x * 0.55

	_update_hud()

	if not won and player.position.x > FLAG_X:
		_win()


func _update_hud() -> void:
	score_label.text = "счёт %06d" % GameState.score
	coin_label.text = "монеты x%02d" % GameState.coins
	lives_label.text = "жизни %d" % GameState.lives


# --- события -----------------------------------------------------------

func add_score(n: int) -> void:
	GameState.score += n


func add_coin(n: int) -> void:
	GameState.coins += n
	GameState.score += 200 * n


func break_block(_pos: Vector2) -> void:
	add_score(50)


func hit_mystery(pos: Vector2) -> void:
	if player != null and not player.big:
		var m = MushroomScene.instantiate()
		m.main = self
		m.position = pos
		world.add_child(m)
	else:
		add_coin(1)


func player_died() -> void:
	GameState.lives -= 1
	if GameState.lives > 0:
		get_tree().reload_current_scene()
	else:
		GameState.reset()
		get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _win() -> void:
	won = true
	GameState.score += 1000
	player.set_physics_process(false)
	win_label.visible = true
	await get_tree().create_timer(2.5).timeout
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
