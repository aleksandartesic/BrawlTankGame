extends Node

var current_brightness: float = 1.0

func _ready():
	load_brightness()

func set_brightness(value: float):
	current_brightness = value
	apply_brightness_globally()
	save_brightness()

func apply_brightness_globally():
	# 3D-Umgebungsbeleuchtung anpassen
	var environment = get_viewport().get_world_3d().environment
	if environment:
		environment.adjustment_brightness = current_brightness
	
	# Helligkeits-Overlay über gesamten Bildschirm erstellen
	update_brightness_overlay()

func update_brightness_overlay():
	# Vorhandenes Overlay entfernen
	var existing_overlay = get_tree().get_first_node_in_group("brightness_overlay")
	if existing_overlay:
		existing_overlay.queue_free()
	
	# Neues Overlay erstellen
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100  # Hohe Ebene für Überlagerung
	
	var color_rect = ColorRect.new()
	color_rect.add_to_group("brightness_overlay")
	color_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	 # Dunkles Overlay für reduzierte Helligkeit
	var alpha = 1.0 - current_brightness
	color_rect.color = Color(0, 0, 0, alpha)
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	canvas_layer.add_child(color_rect)
	get_tree().root.add_child(canvas_layer)

func save_brightness():
	var config = ConfigFile.new()
	config.set_value("graphics", "brightness", current_brightness)
	config.save("user://settings.cfg")

func load_brightness():
	var config = ConfigFile.new()
	if config.load("user://settings.cfg") == OK:
		current_brightness = config.get_value("graphics", "brightness", 1.0)
		apply_brightness_globally()
