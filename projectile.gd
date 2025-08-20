extends RigidBody3D

var speed = 500.0
var damage = 25
var shooter = null
var can_detect = false
var explosion_scene = preload("res://IMG/Explosion.glb")

func _ready():
	gravity_scale = 0
	linear_velocity = transform.basis.z * speed
	
	# Kurze Verzögerung vor Kollisionserkennung
	var delay_timer = get_tree().create_timer(0.1)
	delay_timer.timeout.connect(_enable_detection)
	
	var area = $Area3D
	area.body_entered.connect(_on_hit)
	
	# Auto-Zerstörung nach 3 Sekunden
	var timer = get_tree().create_timer(3.0)
	timer.timeout.connect(queue_free)

func _enable_detection():
	can_detect = true

func _on_hit(body):
	if not can_detect:
		return
	if body == shooter:
		return
	
	# Freundliches Feuer verhindern
	if body.is_in_group("enemies") and shooter.is_in_group("enemies"):
		return
		
	# Explosion erstellen
	var new_explosion = explosion_scene.instantiate()
	get_tree().current_scene.add_child(new_explosion)
	new_explosion.global_position = global_position
	new_explosion.scale = Vector3(1, 1, 1)
	
	# Explosion automatisch entfernen
	var new_explosion_timer = get_tree().create_timer(1.0)
	new_explosion_timer.timeout.connect(new_explosion.queue_free)
	
	 # Schaden zufügen
	if body.has_method("take_damage"):
		body.call_deferred("take_damage", damage)
	
	global_position = Vector3(1000, 1000, 1000)
	linear_velocity = Vector3.ZERO
	queue_free()
	
