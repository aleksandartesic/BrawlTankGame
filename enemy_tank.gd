extends CharacterBody3D

const SPEED = 15.0
const ROTATION_SPEED = 0.8
var target = null
var shoot_timer = 0.0
var shoot_cooldown = 5.0
var ai_aggression = 1.0
var health = 100
var projectile_scene = preload("res://Scene/Projectile.tscn")
var game_start_delay = 5.0  # Schonfrist zu Spielbeginn

func _ready():
	setup_difficulty()
	find_player()
	setup_damage_detection()
	add_to_group("enemies")

func setup_difficulty():
	# Schwierigkeitsgrad-basierte Einstellungen
	match GameManager.current_difficulty:
		GameManager.Difficulty.EASY:
			shoot_cooldown = 6.0
			ai_aggression = 0.3
			health = 25
		GameManager.Difficulty.MEDIUM:
			shoot_cooldown = 4.0
			ai_aggression = 0.4
			health = 50
		GameManager.Difficulty.HARD:
			shoot_cooldown = 2.0
			ai_aggression = 0.8
			health = 75

func find_player():
	target = get_tree().get_first_node_in_group("player")

func setup_damage_detection():
	var area = $Area3D
	if area:
		area.body_entered.connect(_on_projectile_hit)

func _physics_process(delta):
	# Stoppe alle Aktionen wenn Spiel beendet
	var arena_manager = get_tree().get_first_node_in_group("arena_manager")
	if arena_manager and not arena_manager.is_game_active:
		return  
	
	if target:
		simple_ai(delta)

func simple_ai(delta):
	# Einfache KI-Bewegung zum Spieler
	var direction_to_player = (target.global_position - global_position).normalized()
	var target_angle = atan2(direction_to_player.x, direction_to_player.z)
	rotation.y = lerp_angle(rotation.y, target_angle, ROTATION_SPEED * delta)
	
	if not is_on_wall():
		velocity = direction_to_player * SPEED * ai_aggression
	else:
		velocity = Vector3.ZERO
	
	move_and_slide()
	handle_shooting(delta)

func handle_shooting(delta):
	# Schonfrist - keine Schüsse in ersten 5 Sekunden
	if game_start_delay > 0:
		game_start_delay -= delta
		return
	
	shoot_timer -= delta
	if shoot_timer <= 0:
		enemy_shoot()
		shoot_timer = shoot_cooldown

func enemy_shoot():
	var direction_to_target = (target.global_position - global_position).normalized()
	var target_angle = atan2(direction_to_target.x, direction_to_target.z)
	
	var projectile = projectile_scene.instantiate()
	var cannon_point = $CannonPoint
	projectile.position = cannon_point.global_position
	projectile.rotation.y = target_angle
	projectile.shooter = self
	
	get_tree().current_scene.add_child(projectile)
	projectile.add_to_group("enemy_projectiles")

func _on_projectile_hit(body):
	if body.is_in_group("player_projectiles") and body.has_method("explode"):
		take_damage(25)
		body.explode()

func take_damage(amount):
	health -= amount
	
	# Position stabilisieren
	velocity = Vector3.ZERO
	
	if global_position.y < 0.5 or global_position.y > 2.0:
		global_position.y = 1.0
	
	rotation.x = 0
	rotation.z = 0
	
	if health <= 0:
		die()

func die():
	queue_free()
