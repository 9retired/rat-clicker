extends Control

@onready var rat_button : Button = $Rat/Rat/RatButton
@onready var rat : TextureRect = $Rat/Rat
@onready var rat_anchor : Control = $Rat

@onready var monitor_static : ColorRect = $Monitor/MonitorScreen/Static
@onready var static_sfx : AudioStreamPlayer = $Monitor/MonitorScreen/Static/Static
@onready var voice_sfx : AudioStreamPlayer = $Monitor/MonitorScreen/Static/Voice
@onready var game_background : GameBackground = $Background

var rat_desired_offset_position : Vector2 = Vector2.ZERO
var rat_desired_rotation : float = 0.0
var rat_rotation_lerp_mod : float = 1.0
var rat_lerp_mod : float = 1.0
var rat_sign : int = 1

var vignette : float = 0.0

func _ready() -> void:
	rat_button.connect("pressed", _on_rat_click)
	GameLogic.code_king_start.connect(_underking_event)
	
	MusicSingleton.play_track(MusicSingleton.Tracks.BASE)

func _physics_process(delta: float) -> void:
	lerp_rat_offsets(delta)
	RenderingServer.global_shader_parameter_set("vignette_power",vignette)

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


func _underking_event():
	monitor_static.visible = true
	MusicSingleton.play_track(MusicSingleton.Tracks.KING,5.0, 12.0)
	static_sfx.play()
	rat_run_away()
	
	await get_tree().create_timer(4.0).timeout
	lerp_vignette()
	voice_sfx.play()
	
	await get_tree().create_timer(8.0).timeout
	
	game_background.spawn_rat_king()
	
	await game_background.tween.finished
	
	await get_tree().create_timer(25.0).timeout
	
	MusicSingleton.play_track(MusicSingleton.Tracks.BASE)
	static_sfx.stop()
	voice_sfx.stop()
	monitor_static.visible = false
	game_background.despawn_rat_king()
	vignette = 0.0
	rat_anchor.position.x = 0.0

func rat_run_away():
	var tween := get_tree().create_tween()
	tween.tween_property(rat_anchor,"position", Vector2(-750.0,rat_anchor.position.y),0.75)

func lerp_vignette():
	var tween := get_tree().create_tween()
	tween.tween_property(self,"vignette",1.0,12.0)
