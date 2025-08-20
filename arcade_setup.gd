extends Node

func _ready():
   var screen_size = DisplayServer.screen_get_size()
   
   # Vollbild-Modus aktivieren
   DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
   DisplayServer.window_set_size(screen_size)
   
   # Beenden deaktivieren und Mauszeiger verstecken
   get_tree().set_auto_accept_quit(false)
   Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func show_mouse():
   Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
   
func hide_mouse():
   Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
