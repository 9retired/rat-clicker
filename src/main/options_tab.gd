extends Control

@onready var volume : HSlider = $HSlider
@onready var quit : Button = $QuitButton
@onready var fullscreen : Button = $Fullscreen

func _ready() -> void:
	visible = false
	volume.value_changed.connect(_on_changed)
	volume.value = AudioServer.get_bus_volume_linear(0)
	quit.pressed.connect(_on_quit_button_pressed)
	fullscreen.pressed.connect(_on_toggle_fullscreen_pressed)

func _on_toggle_fullscreen_pressed():
	if DisplayServer.window_get_mode() == DisplayServer.WindowMode.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _on_quit_button_pressed():
	get_tree().quit()

func _on_changed(value : float):
	AudioServer.set_bus_volume_linear(0,value)
