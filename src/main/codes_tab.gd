extends Control

@onready var v_box_container: VBoxContainer = $Label/ColorRect/ScrollContainer/VBoxContainer

func _ready() -> void:
	GameLogic.buy_code.connect(_on_code_added)

func _on_code_added(code : StringName):
	var l = Label.new()
	l.text = code
	#l.add_theme_font_size_override("Label", 48)
	v_box_container.add_child(l)
