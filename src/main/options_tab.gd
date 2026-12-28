extends Control

@onready var volume : HSlider = $HSlider


func _ready() -> void:
	volume.value_changed.connect(_on_changed)
	volume.value = AudioServer.get_bus_volume_linear(0)


func _on_changed(value : float):
	AudioServer.set_bus_volume_linear(0,value)
