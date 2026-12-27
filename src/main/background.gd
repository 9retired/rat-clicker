extends Control
class_name GameBackground

@onready var king : TextureRect = $King

var col : Color = Color(1.0, 1.0, 1.0, 1.0)
var transparent : Color = Color(1.0, 1.0, 1.0, 0.0)

var tween : Tween

func _ready() -> void:
	king.self_modulate = transparent



func spawn_rat_king():
	tween = get_tree().create_tween()
	tween.tween_property(king,"self_modulate",col,5.0)

func despawn_rat_king():
	tween = get_tree().create_tween()
	tween.tween_property(king,"self_modulate",transparent,0.0)
