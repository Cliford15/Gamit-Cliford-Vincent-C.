extends Node

@export var mob_scene: PackedScene

var score = 0
var high_score = 0
var is_game_running = false

const SAVE_PATH = "user://highscore.cfg"

func _ready():
	
	$Player.hit.connect(game_over)
	$HUD.start_game.connect(start_game_flow)
	
	load_high_score()
	reset_to_start_state()

func load_high_score():
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		high_score = config.get_value("game", "high_score", 0)
	else:
		high_score = 0
	$HUD.display_high_score(high_score)

func save_high_score():
	var config = ConfigFile.new()
	config.set_value("game", "high_score", high_score)
	config.save(SAVE_PATH)


func update_high_score(new_score):
	if new_score > high_score:
		high_score = new_score
		save_high_score()
		$HUD.display_high_score(high_score)
		$HUD.show_message("New High Score!")



func start_game_flow():
	if is_game_running:
		return

	is_game_running = true
	$Music.play()

	$Player.start($StartPosition.position)
	score = 0
	$HUD.update_score(score)
	$HUD.display_high_score(high_score)   
	$HUD.show_message("Get Ready!")

	$ScoreTimer.start()
	$MobTimer.start()

func game_over():
	is_game_running = false

	$ScoreTimer.stop()
	$MobTimer.stop()
	$StartTimer.stop()

	$Player.disable()
	get_tree().call_group("mobs", "queue_free")

	
	update_high_score(score)   

	$HUD.show_game_over()
	$Music.stop()
	$DeathSound.play()

func reset_to_start_state():
	is_game_running = false

	$ScoreTimer.stop()
	$MobTimer.stop()
	$StartTimer.stop()

	$Player.disable()
	get_tree().call_group("mobs", "queue_free")

	$HUD.start_button.show()
	$HUD.show_message("Dodge the Creeps!")
	# high score is already displayed from load_high_score()

# --- Timer callbacks (unchanged) ---
func _on_score_timer_timeout():
	if not is_game_running:
		return
	score += 1
	$HUD.update_score(score)

func _on_mob_timer_timeout():
	if not is_game_running:
		return

	var mob = mob_scene.instantiate()
	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	var direction = mob_spawn_location.rotation + PI / 2
	mob.position = mob_spawn_location.position
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction

	var velocity = Vector2(randf_range(150.0, 250.0), 0.0)
	mob.linear_velocity = velocity.rotated(direction)

	add_child(mob)
