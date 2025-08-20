extends Control

@onready var volume_slider = $Panel/VolumeHSlider
@onready var mute_button = $Panel/MuteButton  
@onready var brightness_slider = $Panel/BrightnessHSlider
@onready var brightness_overlay = $BrightnessOverlay
@onready var back_button = $Panel/Back

var is_muted = false

func _ready():
	# Helligkeits-Overlay für Vorschau einrichten
	brightness_overlay.color = Color.BLACK
	brightness_overlay.color.a = 0.0
	brightness_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	update_mute_button()
	
	 # Signal-Verbindungen
	volume_slider.value_changed.connect(_on_volume_changed)
	brightness_slider.value_changed.connect(_on_brightness_changed)
	mute_button.pressed.connect(_on_mute_pressed)

func _on_volume_changed(value: float):
	if not is_muted:
		MusicManager.set_volume(value)

func _on_mute_pressed():
	is_muted = !is_muted
	update_mute_button()
	
	if is_muted:
		MusicManager.stop_music()
	else:
		MusicManager.play_music()
		MusicManager.set_volume(volume_slider.value)

func update_mute_button():
	if is_muted:
		mute_button.text = "OFF"
	else:
		mute_button.text = "ON"

func _on_brightness_changed(value: float):
	# Lokale Vorschau im Options-Menü
	brightness_overlay.color.a = 1.0 - value
	
	# Globale Helligkeit setzen
	BrightnessManager.set_brightness(value)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scene/MainMenu.tscn")
