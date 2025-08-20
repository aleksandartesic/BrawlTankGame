extends Node3D

# Hindernis-Szenen vorladen
var obstacle_scenes = [
	preload("res://obstacles/Rock.tscn"),
	preload("res://obstacles/Oldcar.tscn"),
	preload("res://obstacles/Tree.tscn"),
	preload("res://obstacles/Wall.tscn"),
	preload("res://obstacles/OldHous1.tscn"),
	preload("res://obstacles/OldHous2.tscn")
]

# Arena-Parameter
var arena_size = 240  # Spawn-Zone für Objekte
var spawn_margin = 8
var player_safe_zone = 12

# Gesamtanzahl der Hindernisse
var total_obstacles = 30

# Verteilung der Hindernisse in Prozent
var obstacle_percentages = {
	"Rock": 40,        # 8 Stein
	"Tree": 23,        # 6 Bäume
	"Auto": 13,        # 2 Wagen
	"Wall": 13,        # 2 Mauern
	"House1": 7,       # 1 Haus Typ 1
	"House2": 4        # 1 Haus Typ 2
}

func _ready():
	generate_obstacles()

func generate_obstacles():
	# Anzahl basierend auf Prozentsätzen berechnen
	var rock_count = int(total_obstacles * obstacle_percentages["Rock"] / 100.0)
	var tree_count = int(total_obstacles * obstacle_percentages["Tree"] / 100.0)
	var auto_count = int(total_obstacles * obstacle_percentages["Auto"] / 100.0)
	var wall_count = int(total_obstacles * obstacle_percentages["Wall"] / 100.0)
	var house1_count = int(total_obstacles * obstacle_percentages["House1"] / 100.0)
	var house2_count = int(total_obstacles * obstacle_percentages["House2"] / 100.0)
	
	# Jeden Hindernis-Typ spawnen
	spawn_obstacle_type(0, rock_count)    
	spawn_obstacle_type(1, auto_count)    
	spawn_obstacle_type(2, tree_count)    
	spawn_obstacle_type(3, wall_count)    
	spawn_obstacle_type(4, house1_count)  
	spawn_obstacle_type(5, house2_count)  

func spawn_obstacle_type(scene_index: int, count: int):
	for i in count:
		spawn_specific_obstacle(scene_index)

func spawn_specific_obstacle(scene_index: int):
	var max_attempts = 50
	var attempts = 0
	
	while attempts < max_attempts:
		# Zufällige Position generieren
		var x = randf_range(-arena_size/2 + spawn_margin, arena_size/2 - spawn_margin)
		var z = randf_range(-arena_size/2 + spawn_margin, arena_size/2 - spawn_margin)
		var pos = Vector3(x, 0, z)
		
		if is_position_valid(pos):
			var obstacle_scene = obstacle_scenes[scene_index]
			var obstacle = obstacle_scene.instantiate()
			
			obstacle.position = pos
			obstacle.rotation.y = randf() * PI * 2
			
			add_child(obstacle)
			return
		
		attempts += 1
	
func is_position_valid(pos: Vector3) -> bool:
	# Abstand zum Spieler-Spawn prüfen
	if pos.distance_to(Vector3.ZERO) < player_safe_zone:
		return false
	
	# Abstand zu Gegner-Spawns prüfen
	var enemy_spawns = get_node("../SpawnPoints/EnemySpawns")
	for spawn in enemy_spawns.get_children():
		if pos.distance_to(spawn.position) < 8:
			return false
	
	return true
