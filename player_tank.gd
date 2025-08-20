extends CharacterBody3D

const SPEED = 25.0
const ROTATION_SPEED = 1.0
var health = 100
var projectile_scene = preload("res://Scene/Projectile.tscn")
var can_shoot = true
var shoot_cooldown = 0.5

func _ready():
	add_to_group("player")
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	var area = $Area3D
	if area:
		area.body_entered.connect(_on_hit)

func _physics_process(delta: float) -> void:
	# Stoppe alle Aktionen wenn Spiel beendet
	var arena_manager = get_tree().get_first_node_in_group("arena_manager")
	if arena_manager and not arena_manager.is_game_active:
		return  
	
	# Pause-Steuerung
	if Input.is_action_just_pressed("ui_cancel") or Input.is_action_just_pressed("pause"):
		toggle_pause()
	
	# Panzer-Steuerung (Tastatur + Joystick)
	var turn = Input.get_axis("ui_left", "ui_right")      # Tastatur Pfeiltaste links / Pfeiltaste rechts
	turn += Input.get_axis("move_left", "move_right")     # + Joystick
	
	var drive = Input.get_axis("ui_down", "ui_up")        # Tastatur Pfeiltaste Vorwärts / Pfeiltaste Rückwärts 
	drive += Input.get_axis("move_down", "move_up")       # + Joystick
	
	rotation.y -= turn * ROTATION_SPEED * delta
	velocity = transform.basis.z * drive * SPEED
	move_and_slide()
	
	handle_shooting(delta)

func toggle_pause():
	var pause_overlay = get_tree().get_first_node_in_group("pause_ui")
	
	if get_tree().paused:
		get_tree().paused = false
		if pause_overlay:
			pause_overlay.visible = false
	else:
		get_tree().paused = true
		if pause_overlay:
			pause_overlay.visible = true

func handle_shooting(delta):
	# Keine Schüsse wenn Spiel beendet
	var arena_manager = get_tree().get_first_node_in_group("arena_manager")
	if arena_manager and not arena_manager.is_game_active:
		return
	
	if not can_shoot:
		shoot_cooldown -= delta
		if shoot_cooldown <= 0:
			can_shoot = true
			shoot_cooldown = 0.5
	
	# Schießen (Tastatur oder Joystick)
	if (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("shoot")) and can_shoot:
		shoot()

func shoot():
	can_shoot = false
	
	var projectile = projectile_scene.instantiate()
	var cannon_point = $CannonPoint
	projectile.position = cannon_point.global_position
	projectile.rotation = global_rotation
	projectile.shooter = self
	
	get_tree().current_scene.add_child(projectile)
	projectile.add_to_group("player_projectiles")

func _on_hit(body):
	if body.is_in_group("enemy_projectiles"):
		take_damage(25)
		body.call_deferred("queue_free")

func take_damage(amount):
	health -= amount
	# Gesundheitsleiste aktualisieren
	var health_bar = get_tree().get_first_node_in_group("health_ui")
	if health_bar:
		health_bar.value = health
	
	# Position korrigieren falls unter Terrain
	if global_position.y < 0:
		global_position.y = 1.0
	
	if health <= 0:
		die()

func die():
	var arena_manager = get_tree().get_first_node_in_group("arena_manager")
	if arena_manager:
		arena_manager.game_over()
