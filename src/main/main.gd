extends Control

@onready var rat_button : Button = $Container/Rat/RatButton
@onready var rat : TextureRect = $Container/Rat

var rat_desired_offset_position : Vector2 = Vector2.ZERO
var rat_desired_rotation : float = 0.0
var rat_rotation_lerp_mod : float = 1.0
var rat_lerp_mod : float = 1.0
var rat_sign : int = 1

func _ready() -> void:
	rat_button.connect("pressed", _on_rat_click)

func _physics_process(delta: float) -> void:
	lerp_rat_offsets(delta)


func lerp_rat_offsets(delta : float):
	rat.offset_transform_position_ratio = (
		rat.offset_transform_position_ratio.move_toward(rat_desired_offset_position, delta * rat_lerp_mod)
		)
	rat.offset_transform_rotation = move_toward(
		rat.offset_transform_rotation, rat_desired_rotation, delta * rat_rotation_lerp_mod
		)
	if rat.offset_transform_position_ratio == rat_desired_offset_position:
		rat_desired_offset_position = Vector2.ZERO
		rat_lerp_mod = 1.5
	if snapped(rat.offset_transform_rotation,0.00000001) == snapped(rat_desired_rotation,0.00000001):
		rat_desired_rotation = 0.0
		rat_rotation_lerp_mod = 2.5

func _on_rat_click():
	#region Animation
	rat_desired_offset_position = Vector2(0.06 * rat_sign,-0.17)
	rat_desired_rotation = deg_to_rad(12.8 * rat_sign)
	if rat.offset_transform_rotation != 0.0:
		rat_lerp_mod = 5.0
		rat.offset_transform_rotation = rat_desired_rotation*0.3
	else:
		rat_lerp_mod = 2.5
	rat_rotation_lerp_mod = 1.56
	rat_sign *= -1
	#endregion
	
	GameLogic.increment_clicks()
