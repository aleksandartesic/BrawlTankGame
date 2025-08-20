extends Node

# Spielzustand-Variablen
var game_time = 300.0  # 5 Minuten Spielzeit
var is_game_active = false
var player_tank = null
var enemy_tanks = []
var timer_label = null

func _ready():
	timer_label = get_node("../../CanvasLayer/UI/TimerLabel")
	add_to_group("arena_manager")
	process_mode = Node.PROCESS_MODE_ALWAYS  # Input auch während Pause verarbeiten
	
	start_game()

func _process(delta):
	# Timer läuft nur wenn Spiel aktiv und nicht pausiert
	if is_game_active and not get_tree().paused:
		game_time -= delta
		update_timer_display()
		if game_time <= 0:
			game_won()
		maintain_enemy_count()

func _input(event):
	if not is_game_active:
		if Input.is_action_just_pressed("ui_cancel"):
			return_to_menu()
		

func update_timer_display():
	var current_timer_label = get_tree().get_first_node_in_group("timer_ui")
	if not current_timer_label:
		current_timer_label = get_node("../../CanvasLayer/UI/TimerLabel")
	if current_timer_label:
		var minutes = int(game_time) / 60
		var seconds = int(game_time) % 60
		var time_text = "%02d:%02d" % [minutes, seconds]
		current_timer_label.text = time_text

func start_game():
	is_game_active = true
	spawn_player()
	spawn_enemies()

func spawn_player():
	var player_scene = preload("res://Scene/player_tank.tscn")
	player_tank = player_scene.instantiate()
	var player_spawn = get_node("../SpawnPoints/PlayerSpawn")
	player_tank.position = player_spawn.position
	add_child(player_tank)

func spawn_enemies():
	var enemy_count = GameManager.get_enemy_count()
	var enemy_scene = preload("res://Scene/enemy_tank.tscn")
	var enemy_spawns = get_node("../SpawnPoints/EnemySpawns")
	for i in enemy_count:
		if i < enemy_spawns.get_child_count():
			var enemy = enemy_scene.instantiate()
			var spawn_point = enemy_spawns.get_child(i)
			enemy.position = spawn_point.position
			enemy.rotation.y = randf() * PI * 2
			add_child(enemy)
			enemy_tanks.append(enemy)

func maintain_enemy_count():
	# Ungültige Panzer aus Array entfernen
	enemy_tanks = enemy_tanks.filter(func(tank): return is_instance_valid(tank))
	var current_enemies = enemy_tanks.size()
	var target_enemies = GameManager.get_enemy_count()
	if current_enemies < target_enemies:
		spawn_single_enemy()

func spawn_single_enemy():
	var enemy_scene = preload("res://Scene/enemy_tank.tscn")
	var enemy_spawns = get_node("../SpawnPoints/EnemySpawns")
	var random_spawn = enemy_spawns.get_child(randi() % enemy_spawns.get_child_count())
	var enemy = enemy_scene.instantiate()
	enemy.position = random_spawn.position
	enemy.rotation.y = randf() * PI * 2
	add_child(enemy)
	enemy_tanks.append(enemy)

func game_won():
	is_game_active = false
	show_win_screen()

func game_over():
	is_game_active = false
	show_lose_screen()

func show_win_screen():
	var win_overlay = get_tree().get_first_node_in_group("win_ui")
	if win_overlay:
		win_overlay.visible = true

func show_lose_screen():
	var lose_overlay = get_tree().get_first_node_in_group("lose_ui")
	if lose_overlay:
		lose_overlay.visible = true

func return_to_menu():
	get_tree().paused = false
	var result = get_tree().change_scene_to_file("res://Scene/MainMenu.tscn")
